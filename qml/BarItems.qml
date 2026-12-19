// SPDX-License-Identifier: GPL-2.0-or-later
// SPDX-FileCopyrightText: 2026 strandzen <strandzen@gmail.com>
pragma Singleton

import QtQuick

// What can be put in the preview's bar (TitleBar.qml), by the names kept in the
// settings (BarLeft, BarRight): icon and name for the bar and the settings window.
// "Spacer" stretches and can be used more than once. "ViewMode" (formatted / source)
// shows only for files that can show both ways (Viewer.formattedKind), "Pages" (the sidebar)
// only for files with one (PDFs with several pages or contents, Markdown and HTML with headings), "IndexSheet" only with several files.
// known() tells the names the bar can show (saved settings may hold names of removed items).
QtObject {
    readonly property var items: ({
        Previous: { icon: "go-previous", text: i18nc("@action:button", "Previous File") },
        Next: { icon: "go-next", text: i18nc("@action:button", "Next File") },
        IndexSheet: { icon: "view-list-icons", text: i18nc("@action:button all files as a grid", "Index Sheet") },
        Pages: { icon: "sidebar-expand-left", text: i18nc("@action:button sidebar with small pages or the headings of a document", "Sidebar") },
        ViewMode: { icon: "view-preview", text: i18nc("@action:button show a file formatted (e.g. Markdown), not as source", "Formatted View") },
        Information: { icon: "documentinfo", text: i18nc("@action:button", "Information") },
        Share: { icon: "document-share", text: i18nc("@action:button", "Share") },
        OpenWith: { icon: "document-open", text: i18nc("@action:button", "Open With…") },
        Open: { icon: "quickopen", text: i18nc("@action:button open the file in its usual application", "Open") },
        ShowInDolphin: { icon: "system-file-manager", text: i18nc("@action:button", "Show in Dolphin") },
        CopyPath: { icon: "edit-copy-path", text: i18nc("@action:button", "Copy Path") },
        Close: { icon: "window-close", text: i18nc("@action:button", "Close") },
        Spacer: { icon: "distribute-horizontal-x", text: i18nc("@item a gap in the bar that stretches", "Flexible Space") }
    })
    readonly property var buttons: Object.keys(items).filter(item => item !== "Spacer")

    function known(item) {
        return items.hasOwnProperty(item);
    }
    function iconName(item) {
        return known(item) ? items[item].icon : "";
    }
    function text(item) {
        return known(item) ? items[item].text : "";
    }
}
