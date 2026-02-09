// SPDX-FileCopyrightText: 2024 Carl Schwan <carl@carlschwan.eu>
// SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts

import org.kde.kirigami.dialogs as KDialog
import org.kde.kirigami.forms as Forms

QQC2.Dialog {
    id: root
    property alias linkText: link.text
    property alias linkUrl: url.text

    title: i18nc("@title:window", "Insert Link")
    standardButtons: QQC2.Dialog.Ok | QQC2.Dialog.Cancel
    header: KDialog.DialogHeader {
        dialog: root
    }

    contentItem: ColumnLayout {
        Forms.FormEntry {
            id: linkField
            title: i18nc("@label:textbox", "Link Text:")
            clickEnabled: false
            fullWidth: true
            contentItem: QQC2.TextField {
                id: link
                Layout.fillWidth: true
                Accessible.name: linkField.title
            }
        }
        Forms.FormSeparator {}
        Forms.FormEntry {
            id: urlField
            title: i18nc("@label:textbox", "Url:")
            clickEnabled: false
            fullWidth: true
            contentItem: QQC2.TextField {
                id: url
                Layout.fillWidth: true
                Accessible.name: urlField.title
            }
        }
    }
}
