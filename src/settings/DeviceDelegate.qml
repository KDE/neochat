// SPDX-FileCopyrightText: 2020 - 2023 Tobias Fella <tobias.fella@kde.org>
// SPDX-FileCopyrightText: 2022 James Graham <james.h.graham@protonmail.com>
// SPDX-License-Identifier: GPL-2.0-or-later

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts

import org.kde.kirigami.platform as Platform
import org.kde.kirigami.primitives as Primitives
import org.kde.kirigami.controls as KControls
import org.kde.kirigami.dialogs as KDialogs
import org.kde.kirigami.forms as Forms

import org.kde.neochat

Forms.FormEntry {
    id: root

    required property string id
    required property string timestamp
    required property string displayName
    required property int type

    required property DevicesModel devicesModel

    property bool editDeviceName: false
    property bool showVerifyButton

    clickEnabled: true
    onClicked: root.editDeviceName = true

    contentItem: RowLayout {
        spacing: Platform.Units.largeSpacing

        Primitives.Icon {
            source: "network-connect"
            implicitWidth: Platform.Units.iconSizes.medium
            implicitHeight: Platform.Units.iconSizes.medium
        }
        ColumnLayout {
            id: deviceLabel
            Layout.fillWidth: true
            spacing: Platform.Units.smallSpacing
            visible: !root.editDeviceName

            QQC2.Label {
                Layout.fillWidth: true
                text: root.displayName
                elide: Text.ElideRight
                wrapMode: Text.Wrap
                maximumLineCount: 2
            }

            QQC2.Label {
                Layout.fillWidth: true
                text: root.timestamp.length > 0 ? i18nc("@label (Device ID), Last activity: (timestamp)", "%1, Last activity: %2", root.id, root.timestamp) : root.id
                color: Platform.Theme.disabledTextColor
                font: Platform.Theme.smallFont
                elide: Text.ElideRight
                visible: text.length > 0
            }
        }
        KControls.ActionTextField {
            id: nameField
            Accessible.description: i18n("New device name")
            Layout.fillWidth: true
            Layout.preferredHeight: deviceLabel.implicitHeight
            visible: root.editDeviceName

            text: root.displayName

            rightActions: [
                QQC2.Action {
                    text: i18n("Cancel editing display name")
                    icon.name: "edit-delete-remove"
                    onTriggered: {
                        root.editDeviceName = false;
                    }
                },
                KControls.Action {
                    text: i18n("Confirm new display name")
                    icon.name: "checkmark"
                    visible: nameField.text !== root.displayName
                    onTriggered: {
                        root.devicesModel.setName(root.id, nameField.text);
                    }
                }
            ]

            onAccepted: root.devicesModel.setName(root.id, nameField.text)
        }
        QQC2.ToolButton {
            display: QQC2.AbstractButton.IconOnly
            text: i18nc("@action:button", "Edit device name")
            icon.name: "document-edit"
            onClicked: root.editDeviceName = true
            QQC2.ToolTip.text: text
            QQC2.ToolTip.delay: Platform.Units.toolTipDelay
            QQC2.ToolTip.visible: hovered
        }
        QQC2.ToolButton {
            display: QQC2.AbstractButton.IconOnly
            visible: root.showVerifyButton && (root.type !== DevicesModel.Verified || NeoChatConfig.alwaysVerifyDevice)
            text: i18nc("@action:button", "Verify device")
            icon.name: "security-low-symbolic"
            onClicked: root.devicesModel.connection.startKeyVerificationSession(root.devicesModel.connection.localUserId, root.id)

            QQC2.ToolTip.text: text
            QQC2.ToolTip.delay: Platform.Units.toolTipDelay
            QQC2.ToolTip.visible: hovered
        }
        Primitives.Icon {
            visible: root.showVerifyButton && root.type === DevicesModel.Verified
            implicitWidth: Platform.Units.iconSizes.smallMedium
            implicitHeight: Platform.Units.iconSizes.smallMedium
            source: "security-high"

            HoverHandler {
                id: verifyHover
            }
            QQC2.ToolTip {
                text: i18nc("This device is verified", "Verified")
                delay: Platform.Units.toolTipDelay
                visible: verifyHover.hovered
            }
        }
        QQC2.ToolButton {
            display: QQC2.AbstractButton.IconOnly
            text: i18nc("@action:button", "Logout device…")
            icon.name: "edit-delete-remove"
            onClicked: {
                passwordSheet.deviceId = root.id;
                passwordSheet.open();
            }

            QQC2.ToolTip.text: text
            QQC2.ToolTip.delay: Platform.Units.toolTipDelay
            QQC2.ToolTip.visible: hovered
        }
    }

    KDialogs.Dialog {
        id: passwordSheet

        property string deviceId

        preferredWidth: Platform.Units.gridUnit * 24

        title: i18nc("@title:dialog", "Remove device")

        standardButtons: QQC2.Dialog.Cancel

        Component.onCompleted: passwordField.forceActiveFocus()

        contentItem: Forms.FormGroup {
            background: null
            Forms.FormEntry {
                title: i18n("Password:")
                clickEnabled: false
                contentItem: KControls.PasswordField {
                    id: passwordField
                    Layout.fillWidth: true
                }
            }
        }
        onAccepted: {
            root.devicesModel.logout(passwordSheet.deviceId, passwordField.text);
            passwordField.text = "";
        }
        footer: QQC2.DialogButtonBox {
            QQC2.Button {
                text: i18nc("@action:button As in 'Remove this device'", "Remove")
                icon.name: "delete"

                onClicked: passwordSheet.close()

                QQC2.DialogButtonBox.buttonRole: QQC2.DialogButtonBox.AcceptRole
            }
        }
    }
}
