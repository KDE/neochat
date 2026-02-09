// SPDX-FileCopyrightText: 2023 Tobias Fella <tobias.fella@kde.org>
// SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-or-later OR LicenseRef-KDE-Accepted-GPL

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2

import org.kde.kirigami.platform as Platform
import org.kde.kirigami.dialogs as KDialog
import org.kde.kirigami.forms as Forms

import org.kde.neochat

KDialog.Dialog {
    id: root

    property string parentId

    required property NeoChatConnection connection

    signal newChild(string childName)

    title: i18nc("@title", "Create a Space")
    implicitWidth: Platform.Units.gridUnit * 20
    showCloseButton: false
    standardButtons: QQC2.Dialog.Cancel

    Component.onCompleted: roomNameField.forceActiveFocus()

    onAccepted: {
        root.connection.createSpace(roomNameField.text, "", root.parentId);
        root.newChild(roomNameField.text);
    }

    footer: QQC2.DialogButtonBox {
        QQC2.Button {
            icon.name: "list-add-symbolic"
            text: i18nc("@action:button Create new space", "Create")
            enabled: roomNameField.text.length > 0

            QQC2.DialogButtonBox.buttonRole: QQC2.DialogButtonBox.AcceptRole
        }
    }

    ColumnLayout {
        Forms.FormEntry {
            title: i18nc("@info:label Name of the space", "Name:")
            contentItem: QQC2.TextField {
                id: roomNameField
                Layout.fillWidth: true
                placeholderText: i18nc("@info:placeholder", "New Space")
            }
        }
    }
}
