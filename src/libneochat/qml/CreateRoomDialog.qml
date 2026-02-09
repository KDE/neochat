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

    title: i18nc("@title", "Create Room")
    implicitWidth: Platform.Units.gridUnit * 20
    showCloseButton: false
    standardButtons: QQC2.Dialog.Cancel

    onAccepted: {
        root.connection.createRoom(roomNameField.text, "", root.parentId, privateTypeDelegate.checked, roomAddressField.text);
        root.newChild(roomNameField.text);
    }

    footer: QQC2.DialogButtonBox {
        QQC2.Button {
            icon.name: "list-add-symbolic"
            text: i18nc("@action:button Create new room", "Create")
            enabled: roomNameField.text.length > 0
            QQC2.DialogButtonBox.buttonRole: QQC2.DialogButtonBox.AcceptRole
        }
    }

    Component.onCompleted: roomNameField.forceActiveFocus()

    ColumnLayout {
        spacing: 0
        Forms.FormEntry {
            subtitle: i18nc("@info:description", "This room can only be joined with an invite.")
            contentItem: QQC2.RadioButton {
                id: privateTypeDelegate
                text: i18nc("@info:label", "Private")
                checked: true
            }
        }
        Forms.FormEntry {
            subtitle: i18nc("@info:description", "This room can be found and joined by anyone.")
            contentItem: QQC2.RadioButton {
                id: publicTypeDelegate
                text: i18nc("@info:label", "Public")
                checked: true
            }
        }
        Forms.FormSeparator {}
        Forms.FormEntry {
            title: i18nc("@info:label Name of the room", "Name:")
            contentItem: QQC2.TextField {
                id: roomNameField
                Layout.fillWidth: true
                placeholderText: i18nc("@info:placeholder Placeholder for room name", "New Room")
            }
        }
        Forms.FormEntry {
            visible: publicTypeDelegate.checked
            title: i18nc("@info:label Address or alias to refer to the room by", "Address:")
            contentItem: QQC2.TextField {
                id: roomAddressField
                Layout.fillWidth: true
                placeholderText: i18nc("@info:placeholder Placeholder address for the room", "new-room")
            }
        }
    }
}
