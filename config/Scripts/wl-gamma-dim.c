#define _GNU_SOURCE
#include <errno.h>
#include <fcntl.h>
#include <math.h>
#include <poll.h>
#include <signal.h>
#include <stdbool.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/file.h>
#include <sys/mman.h>
#include <sys/socket.h>
#include <sys/un.h>
#include <unistd.h>
#include <wayland-client.h>

/* Embedded wlr-gamma-control-unstable-v1 interface (avoids extra generated headers). */
struct zwlr_gamma_control_manager_v1;
struct zwlr_gamma_control_v1;

struct zwlr_gamma_control_v1_listener {
    void (*gamma_size)(void *data, struct zwlr_gamma_control_v1 *ctrl, uint32_t size);
    void (*failed)(void *data, struct zwlr_gamma_control_v1 *ctrl);
};

static const struct wl_interface zwlr_gamma_control_v1_interface;

static const struct wl_interface *gamma_types[] = {
    NULL,
    &zwlr_gamma_control_v1_interface,
    &wl_output_interface,
};

static const struct wl_message mgr_reqs[] = {
    { "get_gamma_control", "no", gamma_types + 1 },
    { "destroy", "", gamma_types + 0 },
};

static const struct wl_interface zwlr_gamma_control_manager_v1_interface = {
    "zwlr_gamma_control_manager_v1", 1, 2, mgr_reqs, 0, NULL,
};

static const struct wl_message ctrl_reqs[] = {
    { "set_gamma", "h", gamma_types + 0 },
    { "destroy", "", gamma_types + 0 },
};

static const struct wl_message ctrl_evts[] = {
    { "gamma_size", "u", gamma_types + 0 },
    { "failed", "", gamma_types + 0 },
};

static const struct wl_interface zwlr_gamma_control_v1_interface = {
    "zwlr_gamma_control_v1", 1, 2, ctrl_reqs, 2, ctrl_evts,
};

static struct zwlr_gamma_control_v1 *mgr_get_gamma(struct zwlr_gamma_control_manager_v1 *mgr, struct wl_output *out) {
    return (struct zwlr_gamma_control_v1 *)wl_proxy_marshal_flags(
        (struct wl_proxy *)mgr, 0, &zwlr_gamma_control_v1_interface,
        wl_proxy_get_version((struct wl_proxy *)mgr), 0, NULL, out);
}

static void ctrl_set_gamma(struct zwlr_gamma_control_v1 *ctrl, int32_t fd) {
    wl_proxy_marshal_flags((struct wl_proxy *)ctrl, 0, NULL, wl_proxy_get_version((struct wl_proxy *)ctrl), 0, fd);
}

static void ctrl_destroy(struct zwlr_gamma_control_v1 *ctrl) {
    wl_proxy_marshal_flags((struct wl_proxy *)ctrl, 1, NULL, wl_proxy_get_version((struct wl_proxy *)ctrl), WL_MARSHAL_FLAG_DESTROY);
}

#define MAX_OUTS 16

struct out_state {
    uint32_t reg_id;
    char name[64];
    int pct;
    struct wl_output *out;
    struct zwlr_gamma_control_v1 *ctrl;
    uint32_t gamma_size;
    bool failed;
};

static struct wl_display *g_dpy = NULL;
static struct zwlr_gamma_control_manager_v1 *g_mgr = NULL;
static struct out_state g_outs[MAX_OUTS];
static char g_sock_path[256];

static struct out_state *find_or_alloc_by_name(const char *name) {
    for (int i = 0; i < MAX_OUTS; i++) {
        if (g_outs[i].name[0] && strcmp(g_outs[i].name, name) == 0) return &g_outs[i];
    }
    for (int i = 0; i < MAX_OUTS; i++) {
        if (!g_outs[i].name[0] && !g_outs[i].out) {
            snprintf(g_outs[i].name, sizeof(g_outs[i].name), "%s", name);
            g_outs[i].pct = 100;
            return &g_outs[i];
        }
    }
    return NULL;
}

static void send_lut(struct out_state *st) {
    if (!st->ctrl || st->gamma_size < 2 || st->failed) return;
    size_t sz = (size_t)st->gamma_size * 3 * sizeof(uint16_t);
    int fd = memfd_create("wl-gamma-dim", 0);
    if (fd < 0) return;
    if (ftruncate(fd, (off_t)sz) == 0) {
        uint16_t *t = mmap(NULL, sz, PROT_READ | PROT_WRITE, MAP_SHARED, fd, 0);
        if (t != MAP_FAILED) {
            double scale = st->pct / 100.0;
            uint32_t n = st->gamma_size;
            for (uint32_t k = 0; k < n; k++) {
                double lin = (double)k / (double)(n - 1) * scale;
                long v = llround(lin * 65535.0);
                if (v < 0) v = 0;
                if (v > 65535) v = 65535;
                uint16_t u = (uint16_t)v;
                t[k] = t[k + n] = t[k + 2 * n] = u;
            }
            munmap(t, sz);
            ctrl_set_gamma(st->ctrl, fd);
        }
    }
    close(fd);
}

static void g_size(void *d, struct zwlr_gamma_control_v1 *c, uint32_t size) {
    (void)c;
    struct out_state *st = d;
    st->gamma_size = size;
    if (st->pct < 100) send_lut(st);
}

static void g_fail(void *d, struct zwlr_gamma_control_v1 *c) {
    (void)c;
    struct out_state *st = d;
    st->failed = true;
}

static const struct zwlr_gamma_control_v1_listener g_listener = { g_size, g_fail };

static void apply_output(struct out_state *st, int pct) {
    if (pct < 10) pct = 10;
    if (pct > 100) pct = 100;
    st->pct = pct;
    if (pct >= 100) {
        if (st->ctrl) {
            ctrl_destroy(st->ctrl);
            st->ctrl = NULL;
        }
        st->gamma_size = 0;
        st->failed = false;
        wl_display_roundtrip(g_dpy);
        return;
    }
    if (!g_mgr || !st->out) return;
    if (!st->ctrl) {
        st->failed = false;
        st->gamma_size = 0;
        st->ctrl = mgr_get_gamma(g_mgr, st->out);
        wl_proxy_add_listener((struct wl_proxy *)st->ctrl, (void (**)(void))&g_listener, st);
        wl_display_roundtrip(g_dpy);
    } else {
        send_lut(st);
        wl_display_roundtrip(g_dpy);
    }
}

static void out_name(void *d, struct wl_output *o, const char *n) {
    struct out_state *bound = d;
    struct out_state *existing = find_or_alloc_by_name(n);
    if (existing && existing != bound) {
        existing->out = o;
        existing->reg_id = bound->reg_id;
        wl_output_set_user_data(o, existing);
        memset(bound, 0, sizeof(*bound));
    } else {
        snprintf(bound->name, sizeof(bound->name), "%s", n);
        if (bound->pct == 0) bound->pct = 100;
    }
}
static void out_geom(void *d, struct wl_output *o, int32_t x, int32_t y, int32_t pw, int32_t ph, int32_t sp, const char *mk, const char *md, int32_t tr) {
    (void)d;(void)o;(void)x;(void)y;(void)pw;(void)ph;(void)sp;(void)mk;(void)md;(void)tr;
}
static void out_mode(void *d, struct wl_output *o, uint32_t f, int32_t w, int32_t h, int32_t r) {
    (void)d;(void)o;(void)f;(void)w;(void)h;(void)r;
}
static void out_done(void *d, struct wl_output *o) {
    (void)o;
    struct out_state *st = d;
    if (st->pct > 0 && st->pct < 100 && !st->ctrl && g_mgr && st->out) {
        st->failed = false;
        st->gamma_size = 0;
        st->ctrl = mgr_get_gamma(g_mgr, st->out);
        wl_proxy_add_listener((struct wl_proxy *)st->ctrl, (void (**)(void))&g_listener, st);
    }
}
static void out_scale(void *d, struct wl_output *o, int32_t s) { (void)d;(void)o;(void)s; }
static void out_desc(void *d, struct wl_output *o, const char *desc) { (void)d;(void)o;(void)desc; }

static const struct wl_output_listener out_listener = {
    out_geom, out_mode, out_done, out_scale, out_name, out_desc,
};

static void reg_global(void *d, struct wl_registry *r, uint32_t id, const char *iface, uint32_t ver) {
    (void)d;
    if (strcmp(iface, zwlr_gamma_control_manager_v1_interface.name) == 0) {
        g_mgr = wl_registry_bind(r, id, &zwlr_gamma_control_manager_v1_interface, 1);
    } else if (strcmp(iface, wl_output_interface.name) == 0) {
        for (int i = 0; i < MAX_OUTS; i++) {
            if (!g_outs[i].out && !g_outs[i].name[0]) {
                g_outs[i].reg_id = id;
                g_outs[i].pct = 100;
                g_outs[i].out = wl_registry_bind(r, id, &wl_output_interface, ver >= 4 ? 4 : ver);
                wl_output_add_listener(g_outs[i].out, &out_listener, &g_outs[i]);
                break;
            }
        }
    }
}

static void reg_rem(void *d, struct wl_registry *r, uint32_t id) {
    (void)d; (void)r;
    for (int i = 0; i < MAX_OUTS; i++) {
        if (g_outs[i].out && g_outs[i].reg_id == id) {
            if (g_outs[i].ctrl) { ctrl_destroy(g_outs[i].ctrl); g_outs[i].ctrl = NULL; }
            wl_output_destroy(g_outs[i].out);
            g_outs[i].out = NULL;
            g_outs[i].reg_id = 0;
            g_outs[i].gamma_size = 0;
            g_outs[i].failed = false;
        }
    }
}

static const struct wl_registry_listener reg_listener = { reg_global, reg_rem };

static void make_sock_path(void) {
    const char *rt = getenv("XDG_RUNTIME_DIR");
    snprintf(g_sock_path, sizeof(g_sock_path), "%s/wl-gamma-dim.sock", rt && rt[0] ? rt : "/tmp");
}

static int connect_sock(void) {
    int fd = socket(AF_UNIX, SOCK_STREAM, 0);
    if (fd < 0) return -1;
    struct sockaddr_un addr = { .sun_family = AF_UNIX };
    snprintf(addr.sun_path, sizeof(addr.sun_path), "%s", g_sock_path);
    if (connect(fd, (struct sockaddr *)&addr, sizeof(addr)) < 0) {
        close(fd);
        return -1;
    }
    return fd;
}

static volatile sig_atomic_t g_stop = 0;
static void on_sig(int s) { (void)s; g_stop = 1; }

static int run_daemon(int listen_fd) {
    signal(SIGTERM, on_sig);
    signal(SIGINT, on_sig);
    signal(SIGPIPE, SIG_IGN);

    g_dpy = wl_display_connect(NULL);
    if (!g_dpy) return 1;
    struct wl_registry *reg = wl_display_get_registry(g_dpy);
    wl_registry_add_listener(reg, &reg_listener, NULL);
    wl_display_roundtrip(g_dpy);
    wl_display_roundtrip(g_dpy);

    struct pollfd fds[2] = {
        { .fd = wl_display_get_fd(g_dpy), .events = POLLIN },
        { .fd = listen_fd, .events = POLLIN },
    };

    while (!g_stop) {
        while (wl_display_prepare_read(g_dpy) != 0) {
            if (wl_display_dispatch_pending(g_dpy) < 0) { g_stop = 1; break; }
        }
        if (g_stop) { wl_display_cancel_read(g_dpy); break; }
        wl_display_flush(g_dpy);

        int pr = poll(fds, 2, -1);
        if (pr < 0) {
            wl_display_cancel_read(g_dpy);
            if (errno == EINTR) continue;
            break;
        }
        if (fds[0].revents & POLLIN) {
            if (wl_display_read_events(g_dpy) < 0 || wl_display_dispatch_pending(g_dpy) < 0) break;
        } else {
            wl_display_cancel_read(g_dpy);
        }
        if (fds[0].revents & (POLLERR | POLLHUP)) break;

        if (fds[1].revents & POLLIN) {
            int cfd = accept(listen_fd, NULL, NULL);
            if (cfd >= 0) {
                char buf[128] = {0};
                ssize_t n = read(cfd, buf, sizeof(buf) - 1);
                if (n > 0) {
                    char cmd[16] = {0}, out[64] = {0};
                    int val = 100;
                    int parsed = sscanf(buf, "%15s %63s %d", cmd, out, &val);
                    if (parsed >= 2 && strcmp(cmd, "get") == 0) {
                        struct out_state *st = find_or_alloc_by_name(out);
                        dprintf(cfd, "%d\n", st ? st->pct : 100);
                    } else if (parsed == 3 && strcmp(cmd, "set") == 0) {
                        struct out_state *st = find_or_alloc_by_name(out);
                        if (st) {
                            apply_output(st, val);
                            dprintf(cfd, "%d\n", st->pct);
                        } else {
                            dprintf(cfd, "100\n");
                        }
                    } else {
                        dprintf(cfd, "err\n");
                    }
                }
                close(cfd);
            }
        }
    }

    unlink(g_sock_path);
    close(listen_fd);
    wl_display_disconnect(g_dpy);
    return 0;
}

static int start_daemon_bg(void) {
    int fd = socket(AF_UNIX, SOCK_STREAM, 0);
    if (fd < 0) return -1;
    struct sockaddr_un addr = { .sun_family = AF_UNIX };
    snprintf(addr.sun_path, sizeof(addr.sun_path), "%s", g_sock_path);
    unlink(g_sock_path);
    if (bind(fd, (struct sockaddr *)&addr, sizeof(addr)) < 0 || listen(fd, 8) < 0) {
        close(fd);
        return -1;
    }
    pid_t pid = fork();
    if (pid < 0) { close(fd); return -1; }
    if (pid == 0) {
        setsid();
        int nullfd = open("/dev/null", O_RDWR);
        if (nullfd >= 0) {
            dup2(nullfd, STDIN_FILENO);
            dup2(nullfd, STDOUT_FILENO);
            dup2(nullfd, STDERR_FILENO);
            if (nullfd > 2) close(nullfd);
        }
        _exit(run_daemon(fd));
    }
    close(fd);
    return 0;
}

int main(int argc, char **argv) {
    if (argc < 3) {
        fprintf(stderr, "Usage: %s <get|set> <output> [percent]\n", argv[0]);
        return 1;
    }
    const char *cmd = argv[1];
    const char *out = argv[2];
    int pct = argc >= 4 ? atoi(argv[3]) : 100;
    if (pct < 10) pct = 10;
    if (pct > 100) pct = 100;

    make_sock_path();
    int cfd = connect_sock();
    if (cfd < 0) {
        if (strcmp(cmd, "get") == 0 || (strcmp(cmd, "set") == 0 && pct >= 100)) {
            printf("100\n");
            return 0;
        }
        char lock_path[272];
        snprintf(lock_path, sizeof(lock_path), "%s.lock", g_sock_path);
        int lfd = open(lock_path, O_CREAT | O_RDWR, 0600);
        if (lfd >= 0) flock(lfd, LOCK_EX);
        cfd = connect_sock();
        if (cfd < 0) {
            if (start_daemon_bg() == 0) {
                for (int i = 0; i < 60 && cfd < 0; i++) {
                    usleep(10000);
                    cfd = connect_sock();
                }
            }
        }
        if (lfd >= 0) close(lfd);
        if (cfd < 0) return 1;
    }

    if (strcmp(cmd, "get") == 0) {
        dprintf(cfd, "get %s\n", out);
    } else if (strcmp(cmd, "set") == 0) {
        dprintf(cfd, "set %s %d\n", out, pct);
    } else {
        close(cfd);
        return 1;
    }

    char reply[64] = {0};
    ssize_t n = read(cfd, reply, sizeof(reply) - 1);
    close(cfd);
    if (n > 0) printf("%s", reply);
    return 0;
}
