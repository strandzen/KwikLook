// SPDX-License-Identifier: GPL-2.0-or-later
// SPDX-FileCopyrightText: 2026 strandzen <strandzen@gmail.com>
import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import kwiklook

// .desktop files (application launchers, links): their icon, name and description,
// then what they run or open. The bar's view toggle shows the file's text instead.
CentredPage {
    id: view
    objectName: "desktopView"

    readonly property var entry: Viewer.desktopEntry

    columnSpacing: Kirigami.Units.largeSpacing

    Kirigami.Icon {
        Layout.alignment: Qt.AlignHCenter
        implicitWidth: Kirigami.Units.iconSizes.enormous
        implicitHeight: implicitWidth
        source: view.entry.icon || "application-x-executable"
        fallback: "application-x-executable"
    }
    Kirigami.Heading {
        objectName: "desktopName"
        Layout.fillWidth: true
        Layout.preferredWidth: 0 // wrapped text: don't widen the layout
        level: 1
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.Wrap
        text: view.entry.name || Viewer.fileName
    }
    QQC2.Label {
        Layout.fillWidth: true
        Layout.preferredWidth: 0
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.Wrap
        color: Kirigami.Theme.disabledTextColor
        visible: text !== ""
        text: [view.entry.genericName, view.entry.comment].filter(part => part).join(" · ")
    }

    // What it runs or opens; empty rows hidden.
    Kirigami.FormLayout {
        Layout.fillWidth: true
        Layout.topMargin: Kirigami.Units.largeSpacing

        QQC2.Label {
            Kirigami.FormData.label: i18nc("@label what a launcher starts", "Command:")
            Layout.maximumWidth: view.columnWidth / 2
            wrapMode: Text.WrapAnywhere
            visible: text !== ""
            text: view.entry.exec || ""
        }
        QQC2.Label {
            Kirigami.FormData.label: i18nc("@label what a link opens", "Address:")
            Layout.maximumWidth: view.columnWidth / 2
            wrapMode: Text.WrapAnywhere
            visible: text !== ""
            text: view.entry.url || ""
        }
        QQC2.Label {
            Kirigami.FormData.label: i18nc("@label menu categories", "Categories:")
            Layout.maximumWidth: view.columnWidth / 2
            wrapMode: Text.Wrap
            visible: text !== ""
            text: view.entry.categories || ""
        }
        QQC2.Label {
            Kirigami.FormData.label: i18nc("@label", "Runs in:")
            visible: view.entry.terminal === true
            text: i18nc("@info runs in", "A terminal")
        }
        QQC2.Label {
            Kirigami.FormData.label: i18nc("@label", "In menus:")
            visible: view.entry.hidden === true
            text: i18nc("@info hidden from menus", "Hidden")
        }
    }
}
