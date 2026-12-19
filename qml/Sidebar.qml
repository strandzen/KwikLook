// SPDX-License-Identifier: GPL-2.0-or-later
// SPDX-FileCopyrightText: 2026 strandzen <strandzen@gmail.com>
import QtQuick
import org.kde.kirigami as Kirigami

// A panel left of a view (pages, contents) that slides open, with a line at its right.
// What's in it keeps the full width while sliding, so nothing resizes or reflows.
Item {
    id: root

    property bool open: false
    default property alias content: body.data

    implicitWidth: open ? body.width : 0
    visible: implicitWidth > 0
    clip: true
    Behavior on implicitWidth {
        NumberAnimation {
            duration: Kirigami.Units.longDuration
            easing.type: Easing.InOutQuad
        }
    }
    Kirigami.Theme.colorSet: Kirigami.Theme.Window
    Kirigami.Theme.inherit: false

    Rectangle {
        anchors.fill: parent
        color: Kirigami.Theme.backgroundColor
    }
    Item {
        id: body
        // One width for every tab: nothing jumps when switching, and the names fit.
        width: Kirigami.Units.gridUnit * 12
        height: parent.height
    }
    Kirigami.Separator {
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.bottom: parent.bottom
    }
}
