// SPDX-FileCopyrightText: 2024 Tobias Fella <tobias.fella@kde.org>
// SPDX-License-Identifier: LGPL-2.0-or-later

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import QtQuick.Window

import org.kde.kirigami.platform as Platform
import org.kde.kirigami.primitives as Primitives
import org.kde.kirigami.controls as KirigamiControls
import org.kde.kirigami.layouts as KirigamiLayouts
import org.kde.kirigami.forms as Forms

import org.kde.neochat

Forms.Form {
    id: root

    required property NeoChatConnection connection

    Forms.FormGroup {
        title: i18nc("@title:group", "Account Data")
        Repeater {
            model: root.connection.accountDataEventTypes
            delegate: Forms.FormAction {
                id: accountDataItem
                required property string modelData
                action: QQC2.Action {
                    text: accountDataItem.modelData
                    onTriggered: (root.KirigamiLayouts.PageStack.pageStack as KirigamiControls.PageRow).pushDialogLayer(Qt.createComponent('org.kde.neochat', 'MessageSourceSheet'), {
                        sourceText: root.connection.accountDataJsonString(modelData)
                    }, {
                        title: i18nc("@title:window", "Event Source"),
                                                                                                                        width: Platform.Units.gridUnit * 25
                    })
                }
            }
        }
    }
    Forms.FormGroup {
        Forms.FormEntry {
            subtitle: i18n("This should not be shared with anyone, even other users. This token gives full access to your account.")
            fullWidth: true
            contentItem: QQC2.Switch {
                id: showAccessTokenSwitch
                Layout.fillWidth: true
                text: i18nc("@info", "Show Access Token")
                checked: true
            }
        }
        Forms.FormEntry {
            visible: !showAccessTokenSwitch.checked
            title: i18nc("@info", "Access Token:")
            fullWidth: true
            contentItem: QQC2.Label {
                Layout.fillWidth: true
                text: root.connection.accessToken
                horizontalAlignment: QQC2.Label.AlignLeft
                wrapMode: QQC2.Label.Wrap
            }
            trailingItems: QQC2.Button {
                text: i18nc("@action:button", "Copy access token to clipboard")
                icon.name: "edit-copy"
                display: QQC2.AbstractButton.IconOnly

                onClicked: Clipboard.saveText(root.connection.accessToken)

                QQC2.ToolTip.text: text
                QQC2.ToolTip.delay: Platform.Units.toolTipDelay
                QQC2.ToolTip.visible: hovered
            }
        }
    }
}
