// SPDX-FileCopyrightText: 2024 Tobias Fella <tobias.fella@kde.org>
// SPDX-License-Identifier: LGPL-2.0-or-later

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import QtQuick.Window

import org.kde.kirigami as Kirigami
import org.kde.kirigamiaddons.formcard as FormCard

import org.kde.neochat
import org.kde.ki18n

ColumnLayout {
    id: root

    required property NeoChatConnection connection

    Connections {
        target: connection

        function onPusherDataAvailable(json: string): void {
            (root.Kirigami.PageStack.pageStack as Kirigami.PageRow).pushDialogLayer(Qt.createComponent('org.kde.neochat', 'MessageSourceSheet'), {
                sourceText: json
            }, {
                title: KI18n.i18nc("@title:window", "Event Source"),
                width: Kirigami.Units.gridUnit * 25
            })
        }
    }

    FormCard.FormHeader {
        title: KI18n.i18nc("@title:group", "Account Data")
    }
    FormCard.FormCard {
        Repeater {
            model: root.connection.accountDataEventTypes
            delegate: FormCard.FormButtonDelegate {
                required property string modelData
                text: modelData
                onClicked: (root.Kirigami.PageStack.pageStack as Kirigami.PageRow).pushDialogLayer(Qt.createComponent('org.kde.neochat', 'MessageSourceSheet'), {
                    sourceText: root.connection.accountDataJsonString(modelData)
                }, {
                    title: KI18n.i18nc("@title:window", "Event Source"),
                    width: Kirigami.Units.gridUnit * 25
                })
            }
        }
    }
    FormCard.FormCard {
        FormCard.FormButtonDelegate {
            text: KI18n.i18nc("@info Push data for this client", "Pushers")
            onClicked: root.connection.requestPusherData()
        }
    }
    FormCard.FormCard {
        FormCard.FormSwitchDelegate {
            id: showAccessTokenCheckbox
            text: KI18n.i18nc("@info", "Show Access Token")
            description: KI18n.i18n("This should not be shared with anyone, even other users. This token gives full access to your account.")
        }
        FormCard.FormTextDelegate {
            text: KI18n.i18nc("@info", "Access Token")
            description: root.connection.accessToken
            visible: showAccessTokenCheckbox.checked

            contentItem.children: QQC2.Button {
                text: KI18n.i18nc("@action:button", "Copy access token to clipboard")
                icon.name: "edit-copy"
                display: QQC2.AbstractButton.IconOnly

                onClicked: Clipboard.saveText(root.connection.accessToken)

                QQC2.ToolTip.text: text
                QQC2.ToolTip.delay: Kirigami.Units.toolTipDelay
                QQC2.ToolTip.visible: hovered
            }
        }
    }
}
