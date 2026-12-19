// SPDX-License-Identifier: GPL-2.0-or-later
// SPDX-FileCopyrightText: 2026 strandzen <strandzen@gmail.com>
import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

// A scrolling page on the View colour with its content in a centred column, capped in
// width (.desktop files, cards, fonts). Never scrolls sideways: long text wraps.
QQC2.ScrollView {
    id: root

    default property alias content: column.data
    property alias columnSpacing: column.spacing
    // Behind the column, as large as the content (for handlers).
    property alias pageData: page.data
    property real maximumWidth: Kirigami.Units.gridUnit * 28
    readonly property alias columnWidth: column.width
    // In the middle when it fits, from the top when it scrolls; else always from the top.
    property bool centredVertically: true

    Kirigami.Theme.colorSet: Kirigami.Theme.View
    Kirigami.Theme.inherit: false
    QQC2.ScrollBar.horizontal.policy: QQC2.ScrollBar.AlwaysOff

    background: Rectangle {
        color: Kirigami.Theme.backgroundColor
    }

    Item {
        id: page
        implicitWidth: root.availableWidth
        implicitHeight: column.implicitHeight + Kirigami.Units.gridUnit * 2

        ColumnLayout {
            id: column
            anchors.horizontalCenter: parent.horizontalCenter
            y: root.centredVertically ? Math.max(Kirigami.Units.gridUnit, (root.availableHeight - implicitHeight) / 2) : Kirigami.Units.gridUnit
            width: Math.min(parent.width - Kirigami.Units.gridUnit * 2, root.maximumWidth)
        }
    }
}
