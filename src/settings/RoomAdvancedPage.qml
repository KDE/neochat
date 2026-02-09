// SPDX-FileCopyrightText: 2021 Carl Schwan <carl@carlschwan.eu>
// SPDX-FileCopyrightText: 2025 Joshua Goins <josh@redstrate.com>
// SPDX-License-Identifier: GPL-3.0-only

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import QtQuick.Window

import org.kde.kirigami.platform as Platform
import org.kde.kirigami.controls as KControls
import org.kde.kirigami.forms as Forms
import org.kde.kirigami.dialogs as KDialog

import org.kde.neochat

KControls.ScrollablePage {
    id: root

    property NeoChatRoom room

    title: i18nc("@window:title", "Advanced")

    Forms.Form {
        Forms.FormGroup {
            Forms.FormEntry {
                subtitle: root.room.id
                contentItem: QQC2.Label {
                    text: i18nc("@info:label", "Room ID")
                }
                trailingItems: QQC2.Button {
                    text: i18nc("@action:button", "Copy room ID to clipboard")
                    icon.name: "edit-copy"
                    display: QQC2.AbstractButton.IconOnly

                    onClicked: {
                        Clipboard.saveText(root.room.id);
                    }

                    QQC2.ToolTip.text: text
                    QQC2.ToolTip.delay: Platform.Units.toolTipDelay
                    QQC2.ToolTip.visible: hovered
                }
            }
            Forms.FormSeparator {}
            Forms.FormEntry {
                subtitle: root.room.version
                contentItem: QQC2.Label {
                    text: i18nc("@info:label", "Room Version")
                }
                trailingItems: QQC2.Button {
                    visible: root.room.canSwitchVersions()
                    enabled: root.room.version < root.room.maxRoomVersion
                    text: i18nc("@action:button", "Upgrade Room…")
                    icon.name: "arrow-up-double"

                    onClicked: {
                        if (root.room.canSwitchVersions()) {
                            roomUpgradeDialog.currentRoomVersion = root.room.version;
                            roomUpgradeDialog.open();
                        }
                    }
                    QQC2.ToolTip {
                        text: text
                        delay: Platform.Units.toolTipDelay
                    }
                }
            }
        }
        Forms.FormGroup {
            title: i18nc("@title:group", "Room Creators")
            visible: creatorModel.count > 0 // This shouldn't be possible, but this is meant for libQuotient <0.10
            Repeater {
                id: creatorModel
                model: root.room.creatorIds
                delegate: Forms.FormEntry {
                    id: creatorUserDelegate
                    required property string modelData
                    contentItem: QQC2.Label {
                        text: creatorUserDelegate.modelData
                        textFormat: Text.PlainText
                    }
                }
            }
        }
    }

    property KDialog.Dialog roomUpgradeDialog: KDialog.Dialog {
        id: roomUpgradeDialog

        property var currentRoomVersion

        width: Platform.Units.gridUnit * 16

        title: i18nc("@title", "Upgrade the Room")
        contentItem: Forms.FormGroup {
            background: null
            Forms.FormEntry {
                title: i18nc("@label:spinbox", "Select new version")
                contentItem: QQC2.SpinBox {
                    id: spinBox
                    Layout.fillWidth: true
                    from: root.room.version
                    to: root.room.maxRoomVersion
                    value: root.room.version
                }
            }
        }
        customFooterActions: [
            QQC2.Action {
                text: i18nc("@action:button", "Confirm")
                icon.name: "dialog-ok"
                onTriggered: {
                    root.room.switchVersion(spinBox.value);
                    roomUpgradeDialog.close();
                }
            }
        ]
    }
}
