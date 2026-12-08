if status is-interactive
end

fish_add_path $HOME/.local/bin
fish_add_path $HOME/.config/Scripts
fish_add_path $HOME/.cargo/bin
fish_add_path /usr/local/go/bin
test -d $HOME/.spicetify && fish_add_path $HOME/.spicetify
test -d /usr/lib/ccache/bin && fish_add_path /usr/lib/ccache/bin
if status is-interactive
    set -gx EDITOR nvim
    set -gx VISUAL nvim
    zoxide init fish | source
    alias cd="z"
    export LFS=/mnt/lfs
    export TERM=xterm-256color
    export GOPATH=$HOME/go

    # custom aliases
    alias jc="journalctl"
    umask 0022
    alias l="eza --icons --all --long --git --no-user"
    alias tree="eza --tree --icons --level=2"
    alias pc="pyroclear"
    alias cat="bat --theme='Catppuccin Mocha'"
    alias rm="rm -i"
    alias cp="cp -i"
    alias venv="source ./venv/bin/activate.fish"

    alias gf="git fetch"
    alias gcl="git clone"
    alias gp="git push origin"
    alias gpu="git push -u origin"
    alias gpl="git pull origin"
    alias ga="git add ."
    alias gs="git status"
    alias gsh="git show"
    alias gc="git commit -m"
    alias gcb="git checkout -b"
    alias gch="git checkout"
    alias gcr="git commit -m \"update readme\""
    alias gcg="git commit -m \"update gitignore\""

    alias rd="ga && gcr && gp"
    alias gi="ga && gcg && gp"

    alias gt="git tag -a"
    alias gd="git difftool"
    alias gl="git log"
    alias glo="git log --oneline"
    alias glor="git log --oneline --reverse"
    alias gr="git restore"
    alias gm="git merge"
    alias gmv="git mv"
    alias grm="git rm"
    alias gpmas="git push origin master"
    alias lg="lazygit"

    alias n="nvim"
    alias sn="sudo -E nvim"
    alias sy="sudo -E yazi"
    alias nr="nvim README.md"
    alias ng="nvim .gitignore"

    alias y="yazi"

    alias nfc="nvim ~/.config/fish/config.fish"
    alias sfc="source ~/.config/fish/config.fish"

    alias s="sudo"
    alias se="sudo -E"

    alias cbr="cargo build --release"
    alias cr="cargo run --"

    alias mirrors="sudo reflector --country 'India','Singapore' --latest 10 --protocol https --sort rate --save /etc/pacman.d/mirrorlist"
    alias h="haj"
    alias a="agy"
    alias ad="agy --dangerously-skip-permissions"
    alias au="antigravity-usage"
    alias ap="ansible-playbook"

    alias pocha="clear"
    alias sojaao="shutdown now"
    alias dikhaao="eza --icons --all"
    alias naagin="python"
    alias hataao="rm -rf"
    alias daalo="haj install"
    alias dhundo="haj search"
    alias nikaalo="haj rms"
    alias fetch="fastfetch --config ascii-art"
    alias laadle="haj jump"
    alias aawaaz="bluetoothctl connect 41:42:84:84:84:84"
    alias rajma="bluetoothctl connect 10:E4:C2:5F:84:6E"

    # ROS 2 Lyrical (Ubuntu 26.04 distrobox)
    if not set -q CONTAINER_ID
        function ros --description "Enter ros2-lyrical container or run a ROS 2 command"
            if test (count $argv) -eq 0
                distrobox enter ros2-lyrical
            else
                distrobox enter ros2-lyrical -- bash -c 'export QT_QPA_PLATFORM=xcb; source /opt/ros/lyrical/setup.bash; [ -f "$HOME/Projects/ros2/install/setup.bash" ] && source "$HOME/Projects/ros2/install/setup.bash"; [ -f install/setup.bash ] && source install/setup.bash; exec "$@"' _ $argv
            end
        end
        alias ros-stop="distrobox stop ros2-lyrical --yes"
        function ros2 --wraps=ros2 --description "Run ros2 in ros2-lyrical container"
            ros ros2 $argv
        end
        function rviz --description "Launch rviz2 in ros2-lyrical container"
            ros rviz2 $argv
        end
        function rqt --description "Launch rqt in ros2-lyrical container"
            ros rqt $argv
        end
        function colcon --wraps=colcon --description "Run colcon in ros2-lyrical container"
            ros colcon $argv
        end
        function xacro --wraps=xacro --description "Run xacro in ros2-lyrical container"
            ros xacro $argv
        end
        alias view-urdf="ros-urdf view"
        alias check-urdf="ros-urdf check"

        # NVIDIA SDK Manager (Ubuntu 18.04 distrobox for Jetson Nano P3450)
        function jetson-sdk --description "Enter jetson-sdk container or run command inside it"
            if test (count $argv) -eq 0
                distrobox enter jetson-sdk
            else
                distrobox enter jetson-sdk -- $argv
            end
        end
        function sdkmanager --description "Run NVIDIA SDK Manager in jetson-sdk container"
            if test (count $argv) -eq 0
                distrobox enter jetson-sdk -- sdkmanager --archived-versions
            else
                distrobox enter jetson-sdk -- sdkmanager $argv
            end
        end
        alias jetson-stop="distrobox stop jetson-sdk --yes"
    end

    set -gx fish_color_command b4befe

    set -gx fish_color_param f5e0dc

    set -gx fish_color_error f38ba8

    set -gx fish_color_comment 6c7086

    set -gx fish_color_quote a6e3a1

    set -gx fish_color_selection --background=b4befe

    set -gx fish_color_autosuggestion 585b70

    set -gx fish_color_user b4befe
    set -gx fish_color_host b4befe
end

starship init fish | source

function fish_user_key_bindings
    fish_vi_key_bindings

    bind -M default B beginning-of-line
    bind -M default W end-of-line

    bind -M visual B beginning-of-line
    bind -M visual W end-of-line
end

set -g fish_key_bindings fish_vi_key_bindings

set fish_cursor_default block
set fish_cursor_insert line
set fish_cursor_replace_one underscore
set fish_cursor_visual block

function nvim
    # Remove margin
    kitty @ set-spacing margin=0

    # Run normal Neovim and pass any arguments (like file names) to it
    command nvim $argv

    # Restore margin when Neovim closes
    kitty @ set-spacing margin=12
end


# Added by Antigravity CLI installer
set -gx PATH "$HOME/.local/bin" $PATH
