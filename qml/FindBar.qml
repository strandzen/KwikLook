// SPDX-License-Identifier: GPL-2.0-or-later
// SPDX-FileCopyrightText: 2026 strandzen <strandzen@gmail.com>
import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import kwiklook

// The find bar below text and PDFs, like Kate's: the search text, “3 of 12”, previous,
// next, close. Enter finds the next match, Shift+Enter the previous one; Esc closes
// (Main.qml). Case doesn't matter. What it looks for is Viewer.searchText; the view
// searches and tells the bar how many matches there are.
QQC2.ToolBar {
    id: bar
    objectName: "findBar"

    // Matches found, and which one is shown (0-based; -1: none).
    property int count: 0
    property int current: -1

    // Asks the view to make this match the current one.
    signal show(int index)

    // To the next match (1) or the previous one (-1), around the ends.
    function step(by) {
        if (count > 0) {
            show((current + by + count) % count);
        }
    }

    function focusField() {
        field.forceActiveFocus();
        field.selectAll();
    }

    position: QQC2.ToolBar.Footer
    visible: Viewer.searchOpen
    onVisibleChanged: if (visible) focusField()

    RowLayout {
        anchors.fill: parent
        spacing: Kirigami.Units.smallSpacing

        QQC2.TextField {
            id: field
            objectName: "findField"
            Layout.fillWidth: true
            Layout.maximumWidth: Kirigami.Units.gridUnit * 20
            placeholderText: i18nc("@info:placeholder", "Find…")
            text: Viewer.searchText
            onTextEdited: Viewer.searchText = text
            Keys.onReturnPressed: event => bar.step(event.modifiers & Qt.ShiftModifier ? -1 : 1)
            Keys.onEnterPressed: event => bar.step(event.modifiers & Qt.ShiftModifier ? -1 : 1)
        }
        QQC2.Label {
            objectName: "findCount"
            color: Kirigami.Theme.disabledTextColor
            text: Viewer.searchText === "" ? ""
                : bar.count > 0 ? i18nc("@info search result, e.g. 3 of 12", "%1 of %2", bar.current + 1, bar.count)
                : i18nc("@info search result", "Not found")
        }
        Item {
            Layout.fillWidth: true
        }
        IconButton {
            icon.name: "go-up"
            text: i18nc("@action:button", "Previous Match")
            enabled: bar.count > 0
            onClicked: bar.step(-1)
        }
        IconButton {
            icon.name: "go-down"
            text: i18nc("@action:button", "Next Match")
            enabled: bar.count > 0
            onClicked: bar.step(1)
        }
        IconButton {
            icon.name: "dialog-close"
            text: i18nc("@action:button close the find bar", "Close")
            onClicked: Viewer.searchOpen = false
        }
    }
}
