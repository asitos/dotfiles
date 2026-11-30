import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import "../../reusables"
import "../../"

Item {
    id: root

    property int requestedLayoutTemplate: 1
    property bool isActiveTab: typeof isCurrentTarget !== "undefined" ? isCurrentTarget : true
    property string nerdFont: ThemeBackend.iconFont
    property string safeActiveEdge: typeof activeEdge !== "undefined" ? activeEdge : "left"

    function s(val) {
        return typeof scaleFunc === "function" ? scaleFunc(val) : val;
    }

    property real baseW: s(360)
    property real baseL: s(380)

    property real preferredWidth: (root.safeActiveEdge === "bottom" || root.safeActiveEdge === "top") ? baseL + s(40) : baseW
    property real preferredExtraLength: (root.safeActiveEdge === "bottom" || root.safeActiveEdge === "top") ? baseW : baseL

    property real counterRotation: {
        if (root.safeActiveEdge === "right") return 180;
        if (root.safeActiveEdge === "bottom") return 90;
        if (root.safeActiveEdge === "top") return -90;
        return 0;
    }

    readonly property var sourceLanguages: [
        { code: "auto", name: "Auto Detect" },
        { code: "af", name: "Afrikaans" },
        { code: "ar", name: "Arabic" },
        { code: "bn", name: "Bengali" },
        { code: "zh-CN", name: "Chinese (Simplified)" },
        { code: "zh-TW", name: "Chinese (Traditional)" },
        { code: "cs", name: "Czech" },
        { code: "da", name: "Danish" },
        { code: "nl", name: "Dutch" },
        { code: "en", name: "English" },
        { code: "tl", name: "Filipino" },
        { code: "fi", name: "Finnish" },
        { code: "fr", name: "French" },
        { code: "de", name: "German" },
        { code: "el", name: "Greek" },
        { code: "gu", name: "Gujarati" },
        { code: "iw", name: "Hebrew" },
        { code: "hi", name: "Hindi" },
        { code: "hu", name: "Hungarian" },
        { code: "id", name: "Indonesian" },
        { code: "it", name: "Italian" },
        { code: "ja", name: "Japanese" },
        { code: "kn", name: "Kannada" },
        { code: "ko", name: "Korean" },
        { code: "ms", name: "Malay" },
        { code: "ml", name: "Malayalam" },
        { code: "mr", name: "Marathi" },
        { code: "ne", name: "Nepali" },
        { code: "no", name: "Norwegian" },
        { code: "fa", name: "Persian" },
        { code: "pl", name: "Polish" },
        { code: "pt", name: "Portuguese" },
        { code: "pa", name: "Punjabi" },
        { code: "ro", name: "Romanian" },
        { code: "ru", name: "Russian" },
        { code: "es", name: "Spanish" },
        { code: "sw", name: "Swahili" },
        { code: "sv", name: "Swedish" },
        { code: "ta", name: "Tamil" },
        { code: "te", name: "Telugu" },
        { code: "th", name: "Thai" },
        { code: "tr", name: "Turkish" },
        { code: "uk", name: "Ukrainian" },
        { code: "ur", name: "Urdu" },
        { code: "vi", name: "Vietnamese" }
    ]
    readonly property var targetLanguages: root.sourceLanguages.slice(1)
    readonly property var sourceLabels: {
        let lang = typeof I18n !== "undefined" ? I18n.currentLang : "en";
        let ready = typeof I18n !== "undefined" ? I18n.isReady : true;
        return root.sourceLanguages.map(l => l.code === "auto" ? I18n.t("quickactions.translate.auto_detect", "Auto Detect") : l.name);
    }
    readonly property var targetLabels: root.targetLanguages.map(l => l.name)

    property bool stateLoaded: false
    property string sourceLang: "auto"
    property string targetLang: (typeof I18n !== "undefined" && I18n.currentLang === "en") ? "es" : "en"
    property string detectedLang: ""
    property string translatedText: ""
    property string transliteration: ""
    property string statusState: "idle"
    property string errorMessage: ""
    property bool copiedFlash: false
    property int requestSerial: 0

    readonly property bool hasInputFocus: sourceInput.hasFocus || sourceDropdown.isEditing || targetDropdown.isEditing
    readonly property bool hasHoveredPopup: sourceDropdown.popupHovered || targetDropdown.popupHovered
    property var interceptedShortcuts: hasInputFocus ? ["Return", "Enter", "Left", "Right", "Up", "Down", "Tab", "Backtab"] : []

    readonly property bool containerOpen: typeof isExpandedState !== "undefined" ? isExpandedState : true
    readonly property bool popupAllowed: root.visible && root.isActiveTab && root.containerOpen
    onPopupAllowedChanged: {
        if (!root.popupAllowed) {
            root.unfocusInputs();
        }
    }

    function unfocusInputs() {
        sourceDropdown.stopEditing();
        sourceDropdown.closePopup();
        targetDropdown.stopEditing();
        targetDropdown.closePopup();
        sourceInput.releaseFocus();
    }

    Shortcut {
        enabled: root.popupAllowed && !root.hasInputFocus
        sequence: "Ctrl+V"
        onActivated: root.pasteClipboard()
    }

    Shortcut {
        enabled: root.popupAllowed && !root.hasInputFocus && root.translatedText.length > 0
        sequence: "Ctrl+C"
        onActivated: root.copyTranslation()
    }

    Shortcut {
        enabled: root.popupAllowed && sourceInput.hasFocus
        sequence: "Ctrl+Return"
        onActivated: root.scheduleTranslate(true)
    }

    function languageIndex(list, code) {
        let norm = (code || "").toLowerCase();
        if (norm === "he") norm = "iw";
        for (let i = 0; i < list.length; i++) {
            if (list[i].code.toLowerCase() === norm) return i;
        }
        return -1;
    }

    function languageName(code) {
        let idx = root.languageIndex(root.sourceLanguages, code);
        if (idx >= 0) return root.sourceLanguages[idx].name;
        return code ? code.toUpperCase() : "";
    }

    function getStorageDir() {
        return (typeof Caching !== "undefined" && Caching.stateDir ? Caching.stateDir : ((Quickshell.env("HOME") || "") + "/.local/state/quickshell")) + "/quickactions";
    }

    FileView {
        id: stateFile
        printErrors: false
        path: root.getStorageDir() + "/translate.json"
        onLoaded: root.restoreState(text())
        onLoadFailed: root.restoreState("")
    }

    function restoreState(rawText) {
        let txt = (rawText || "").trim();
        if (txt !== "") {
            try {
                let data = JSON.parse(txt);
                if (data.sourceLang && root.languageIndex(root.sourceLanguages, data.sourceLang) !== -1) {
                    root.sourceLang = data.sourceLang;
                }
                if (data.targetLang && root.languageIndex(root.targetLanguages, data.targetLang) !== -1) {
                    root.targetLang = data.targetLang;
                }
            } catch (e) {}
        }
        root.stateLoaded = true;
    }

    function saveState() {
        if (!root.stateLoaded) return;
        stateFile.setText(JSON.stringify({
            sourceLang: root.sourceLang,
            targetLang: root.targetLang
        }));
    }

    Process {
        id: pasteProc
        command: ["sh", "-c", "command -v wl-paste >/dev/null 2>&1 && wl-paste --no-newline 2>/dev/null"]
        stdout: StdioCollector {
            id: pasteOut
            onStreamFinished: {
                let pasted = pasteOut.text || "";
                if (pasted !== "") {
                    sourceInput.text = pasted;
                    root.scheduleTranslate(true);
                }
            }
        }
    }

    Timer {
        id: debounceTimer
        interval: 350
        onTriggered: root.translateNow()
    }

    Timer {
        id: copiedTimer
        interval: 1400
        onTriggered: root.copiedFlash = false
    }

    function copyTranslation() {
        if (!root.translatedText || root.translatedText.length === 0) return;
        Quickshell.execDetached(["wl-copy", "--", root.translatedText]);
        root.copiedFlash = true;
        copiedTimer.restart();
    }

    function pasteClipboard() {
        if (!pasteProc.running) pasteProc.running = true;
    }

    function clearAll() {
        debounceTimer.stop();
        root.requestSerial++;
        sourceInput.clear();
        root.translatedText = "";
        root.transliteration = "";
        root.detectedLang = "";
        root.statusState = "idle";
        root.errorMessage = "";
    }

    function swapLanguages() {
        let nextSource = root.targetLang;
        let nextTarget = root.sourceLang !== "auto" ? root.sourceLang : (root.detectedLang && root.detectedLang !== root.targetLang ? root.detectedLang : "");
        if (!nextTarget) return;

        root.sourceLang = nextSource;
        root.targetLang = nextTarget;
        root.detectedLang = "";
        root.saveState();

        if (root.translatedText.trim() !== "") {
            sourceInput.text = root.translatedText;
            root.scheduleTranslate(true);
        } else if (sourceInput.text.trim() !== "") {
            root.scheduleTranslate(true);
        }
    }

    function scheduleTranslate(immediate) {
        let text = sourceInput.text.trim();
        if (text === "") {
            debounceTimer.stop();
            root.requestSerial++;
            root.translatedText = "";
            root.transliteration = "";
            root.detectedLang = "";
            root.statusState = "idle";
            root.errorMessage = "";
            return;
        }
        if (immediate) {
            debounceTimer.stop();
            root.translateNow();
        } else {
            debounceTimer.restart();
        }
    }

    function translateNow() {
        let query = sourceInput.text;
        if (!query || query.trim() === "") {
            root.translatedText = "";
            root.transliteration = "";
            root.detectedLang = "";
            root.statusState = "idle";
            root.errorMessage = "";
            return;
        }

        let serial = ++root.requestSerial;
        root.statusState = "loading";
        root.errorMessage = "";

        let url = "https://translate.googleapis.com/translate_a/single?client=gtx"
            + "&sl=" + encodeURIComponent(root.sourceLang || "auto")
            + "&tl=" + encodeURIComponent(root.targetLang || "en")
            + "&dt=t&dt=rm";

        let xhr = new XMLHttpRequest();
        xhr.onreadystatechange = function() {
            if (xhr.readyState !== XMLHttpRequest.DONE) return;
            if (serial !== root.requestSerial) return;

            if (xhr.status === 200) {
                try {
                    let res = JSON.parse(xhr.responseText);
                    let segments = Array.isArray(res) && Array.isArray(res[0]) ? res[0] : [];
                    let out = "";
                    let roman = "";
                    for (let i = 0; i < segments.length; i++) {
                        let seg = segments[i];
                        if (!Array.isArray(seg)) continue;
                        if (typeof seg[0] === "string") {
                            out += seg[0];
                        } else if (seg[0] === null && seg[1] === null && typeof seg[2] === "string") {
                            roman = seg[2];
                        }
                    }
                    root.translatedText = out;
                    root.transliteration = (roman && roman.trim() !== out.trim()) ? roman : "";
                    root.detectedLang = (typeof res[2] === "string") ? res[2] : "";
                    root.statusState = "ready";
                    root.errorMessage = "";
                } catch (e) {
                    root.statusState = "error";
                    root.errorMessage = I18n.t("quickactions.translate.parse_error", "Invalid response");
                }
            } else {
                root.statusState = "error";
                root.errorMessage = xhr.status > 0
                    ? ("HTTP " + xhr.status)
                    : I18n.t("quickactions.translate.network_error", "Network unavailable");
            }
        };
        xhr.open("POST", url);
        xhr.setRequestHeader("Content-Type", "application/x-www-form-urlencoded;charset=UTF-8");
        xhr.send("q=" + encodeURIComponent(query));
    }

    Item {
        id: orientedRoot
        anchors.centerIn: parent
        width: (root.counterRotation % 180 !== 0) ? parent.height : parent.width
        height: (root.counterRotation % 180 !== 0) ? parent.width : parent.height
        rotation: root.counterRotation
        clip: true

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: root.s(12)
            spacing: root.s(8)

            // Header bar: Language selectors + Swap
            RowLayout {
                Layout.fillWidth: true
                Layout.preferredHeight: root.s(32)
                spacing: root.s(6)

                Dropdown {
                    id: sourceDropdown
                    boundsItem: orientedRoot
                    Layout.fillWidth: true
                    Layout.preferredHeight: root.s(32)
                    fuzzySearch: true
                    options: root.sourceLabels
                    accentColor: ThemeBackend.blue
                    baseColor: ThemeBackend.surface0
                    hoverColor: ThemeBackend.surface1
                    dropdownColor: ThemeBackend.base
                    borderColor: Qt.alpha(ThemeBackend.surface2, 0.6)
                    textColor: ThemeBackend.text
                    activeTextColor: ThemeBackend.mantle
                    cornerRadius: 0
                    horizontalPadding: root.s(8)
                    fontPixelSize: Math.round(root.s(11))
                    iconSize: Math.round(root.s(14))
                    onSelected: function(index, value) {
                        if (index >= 0 && index < root.sourceLanguages.length) {
                            root.sourceLang = root.sourceLanguages[index].code;
                            root.detectedLang = "";
                            root.saveState();
                            root.scheduleTranslate(true);
                        }
                    }
                    Binding {
                        target: sourceDropdown
                        property: "currentIndex"
                        value: Math.max(0, root.languageIndex(root.sourceLanguages, root.sourceLang))
                    }
                }

                IconButton {
                    id: swapBtn
                    size: root.s(32)
                    cornerRadius: 0
                    buttonIcon: "󰓡"
                    iconFontSize: root.s(15)
                    accentColor: ThemeBackend.surface0
                    textColor: ThemeBackend.text
                    bgOpacity: ThemeBackend.elementOpacity
                    enabled: root.sourceLang !== "auto" || (root.detectedLang !== "" && root.detectedLang !== root.targetLang)
                    onClicked: root.swapLanguages()
                }

                Dropdown {
                    id: targetDropdown
                    boundsItem: orientedRoot
                    Layout.fillWidth: true
                    Layout.preferredHeight: root.s(32)
                    fuzzySearch: true
                    options: root.targetLabels
                    accentColor: ThemeBackend.blue
                    baseColor: ThemeBackend.surface0
                    hoverColor: ThemeBackend.surface1
                    dropdownColor: ThemeBackend.base
                    borderColor: Qt.alpha(ThemeBackend.surface2, 0.6)
                    textColor: ThemeBackend.text
                    activeTextColor: ThemeBackend.mantle
                    cornerRadius: 0
                    horizontalPadding: root.s(8)
                    fontPixelSize: Math.round(root.s(11))
                    iconSize: Math.round(root.s(14))
                    onSelected: function(index, value) {
                        if (index >= 0 && index < root.targetLanguages.length) {
                            root.targetLang = root.targetLanguages[index].code;
                            root.saveState();
                            root.scheduleTranslate(true);
                        }
                    }
                    Binding {
                        target: targetDropdown
                        property: "currentIndex"
                        value: Math.max(0, root.languageIndex(root.targetLanguages, root.targetLang))
                    }
                }
            }

            // Source text box + toolbar
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.preferredHeight: 1
                radius: 0
                clip: true
                color: srcGlass.active ? "transparent" : Qt.alpha(ThemeBackend.surface0, ThemeBackend.elementOpacity)
                border.width: 1
                border.color: sourceInput.hasFocus ? ThemeBackend.blue : Qt.alpha(ThemeBackend.surface2, 0.5)

                GlassFill {
                    id: srcGlass
                    anchors.fill: parent
                    radius: 0
                    tintColor: ThemeBackend.surface0
                    tintAmount: 0.3
                }

                ColumnLayout {
                    anchors.fill: parent
                    spacing: 0

                    RowLayout {
                        Layout.fillWidth: true
                        Layout.preferredHeight: root.s(26)
                        Layout.leftMargin: root.s(8)
                        Layout.rightMargin: root.s(4)
                        spacing: root.s(4)

                        Text {
                            Layout.fillWidth: true
                            text: {
                                if (root.sourceLang === "auto" && root.detectedLang !== "") {
                                    let detected = I18n.t("quickactions.translate.detected", { lang: root.languageName(root.detectedLang) });
                                    return detected !== "quickactions.translate.detected" ? detected : ("Detected: " + root.languageName(root.detectedLang));
                                }
                                return root.sourceLang === "auto"
                                    ? I18n.t("quickactions.translate.auto_detect", "Auto Detect")
                                    : root.languageName(root.sourceLang);
                            }
                            color: (root.sourceLang === "auto" && root.detectedLang !== "") ? ThemeBackend.blue : ThemeBackend.subtext0
                            font.family: ThemeBackend.fontFamily
                            font.pixelSize: root.s(10)
                            font.bold: root.sourceLang === "auto" && root.detectedLang !== ""
                            elide: Text.ElideRight
                            verticalAlignment: Text.AlignVCenter
                        }

                        IconButton {
                            size: root.s(22)
                            cornerRadius: 0
                            buttonIcon: "󰆒"
                            iconFontSize: root.s(12)
                            accentColor: "transparent"
                            textColor: ThemeBackend.subtext0
                            glassShadow: 0
                            onClicked: root.pasteClipboard()
                        }

                        IconButton {
                            visible: sourceInput.text.length > 0 || root.translatedText.length > 0
                            size: root.s(22)
                            cornerRadius: 0
                            buttonIcon: "󰅖"
                            iconFontSize: root.s(12)
                            accentColor: "transparent"
                            textColor: ThemeBackend.subtext0
                            glassShadow: 0
                            onClicked: root.clearAll()
                        }
                    }

                    Input {
                        id: sourceInput
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        multiLine: true
                        baseColor: ThemeBackend.surface0
                        bgOpacity: 0
                        borderColor: "transparent"
                        accentColor: ThemeBackend.blue
                        textColor: ThemeBackend.text
                        subTextColor: ThemeBackend.subtext0
                        cornerRadius: 0
                        horizontalPadding: root.s(8)
                        verticalPadding: root.s(4)
                        fontPixelSize: Math.round(root.s(12))
                        placeholderText: I18n.t("quickactions.translate.placeholder", "Type or paste text to translate...")
                        leadingIcon: ""
                        isWidgetVisible: root.visible
                        onTextEdited: root.scheduleTranslate(false)
                    }
                }
            }

            // Translated text box + copy/status bar
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.preferredHeight: 1.1
                radius: 0
                clip: true
                color: outGlass.active ? "transparent" : Qt.alpha(ThemeBackend.surface0, ThemeBackend.elementOpacity)
                border.width: 1
                border.color: root.statusState === "error" ? ThemeBackend.red : Qt.alpha(ThemeBackend.surface2, 0.5)

                GlassFill {
                    id: outGlass
                    anchors.fill: parent
                    radius: 0
                    tintColor: ThemeBackend.surface0
                    tintAmount: 0.35
                }

                ColumnLayout {
                    anchors.fill: parent
                    spacing: 0

                    RowLayout {
                        Layout.fillWidth: true
                        Layout.preferredHeight: root.s(26)
                        Layout.leftMargin: root.s(8)
                        Layout.rightMargin: root.s(4)
                        spacing: root.s(6)

                        Text {
                            Layout.fillWidth: true
                            text: {
                                if (root.statusState === "loading") return I18n.t("quickactions.translate.translating", "Translating...");
                                if (root.statusState === "error") return root.errorMessage;
                                return root.languageName(root.targetLang);
                            }
                            color: root.statusState === "error" ? ThemeBackend.red : (root.statusState === "loading" ? ThemeBackend.peach : ThemeBackend.subtext0)
                            font.family: ThemeBackend.fontFamily
                            font.pixelSize: root.s(10)
                            font.bold: root.statusState === "error" || root.statusState === "loading"
                            elide: Text.ElideRight
                            verticalAlignment: Text.AlignVCenter
                        }

                        Text {
                            visible: root.copiedFlash
                            text: I18n.t("quickactions.translate.copied", "Copied")
                            color: ThemeBackend.green
                            font.family: ThemeBackend.fontFamily
                            font.pixelSize: root.s(10)
                            font.bold: true
                        }

                        IconButton {
                            visible: root.statusState === "error" && sourceInput.text.trim() !== ""
                            size: root.s(22)
                            cornerRadius: 0
                            buttonIcon: "󰑐"
                            iconFontSize: root.s(12)
                            accentColor: "transparent"
                            textColor: ThemeBackend.subtext0
                            glassShadow: 0
                            onClicked: root.translateNow()
                        }

                        IconButton {
                            visible: root.translatedText.length > 0
                            size: root.s(22)
                            cornerRadius: 0
                            buttonIcon: "󰆏"
                            iconFontSize: root.s(12)
                            accentColor: "transparent"
                            textColor: root.copiedFlash ? ThemeBackend.green : ThemeBackend.subtext0
                            glassShadow: 0
                            onClicked: root.copyTranslation()
                        }
                    }

                    Flickable {
                        id: outputFlickable
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        Layout.leftMargin: root.s(8)
                        Layout.rightMargin: root.s(8)
                        Layout.bottomMargin: root.s(6)
                        contentWidth: width
                        contentHeight: outputCol.implicitHeight
                        boundsBehavior: Flickable.StopAtBounds
                        clip: true

                        ScrollBar.vertical: ScrollBar {
                            active: outputFlickable.moving || outputFlickable.movingVertically
                            width: root.s(4)
                            policy: ScrollBar.AsNeeded
                            contentItem: Rectangle {
                                implicitWidth: root.s(4)
                                radius: 0
                                color: ThemeBackend.surface2
                            }
                        }

                        ColumnLayout {
                            id: outputCol
                            width: outputFlickable.width
                            spacing: root.s(4)

                            TextEdit {
                                id: outputText
                                Layout.fillWidth: true
                                readOnly: true
                                selectByMouse: true
                                wrapMode: TextEdit.Wrap
                                text: root.translatedText.length > 0
                                    ? root.translatedText
                                    : (root.statusState === "loading" ? "" : I18n.t("quickactions.translate.empty_output", "Translation appears here"))
                                color: root.translatedText.length > 0 ? ThemeBackend.text : ThemeBackend.subtext0
                                selectionColor: Qt.alpha(ThemeBackend.blue, 0.3)
                                selectedTextColor: ThemeBackend.text
                                font.family: ThemeBackend.fontFamily
                                font.pixelSize: Math.round(root.s(12.5))
                                opacity: root.translatedText.length > 0 ? 1.0 : 0.65
                            }

                            Text {
                                Layout.fillWidth: true
                                visible: root.transliteration.length > 0
                                text: root.transliteration
                                color: ThemeBackend.subtext0
                                font.family: ThemeBackend.fontFamily
                                font.pixelSize: Math.round(root.s(10.5))
                                font.italic: true
                                wrapMode: Text.Wrap
                            }
                        }
                    }
                }
            }
        }
    }
}
