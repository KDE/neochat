// SPDX-FileCopyrightText: 2019-2020 Black Hat <bhat@encom.eu.org>
// SPDX-FileCopyrightText: 2021 Carl Schwan <carl@carlschwan.eu>
// SPDX-License-Identifier: GPL-3.0-only

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts

import org.kde.kirigami.platform as Platform
import org.kde.kirigami.primitives as Primitives
import org.kde.kirigami.controls as KControls
import org.kde.kirigami.forms as Forms

import org.kde.neochat

KControls.ScrollablePage {
    id: root

    property NeoChatRoom room
    property string needUpgradeRoom: i18nc("@info", "You need to upgrade this room to a newer version to enable this setting.")

    title: i18nc("@title", "Security")

    Forms.Form {
        Forms.FormGroup {
            title: i18nc("@option:check", "Encryption")
            Forms.FormEntry {
                visible: root.room.usesEncryption
                leadingItems: Primitives.Icon {
                    source: "lock-symbolic"
                    implicitWidth: Platform.Units.iconSizes.smallMedium
                    implicitHeight: Platform.Units.iconSizes.smallMedium
                }
                contentItem: QQC2.Label {
                    Layout.fillWidth: true
                    text: i18nc("@info", "This room uses encryption.")
                    wrapMode: Text.WordWrap
                }
            }
            Forms.FormAction {
                id: enableEncryptionSwitch
                enabled: root.room.canEncryptRoom
                visible: !root.room.usesEncryption
                subtitle: i18nc("@info:description", "Once enabled, encryption cannot be disabled.")
                action: QQC2.Action {
                    icon.name: "lock-symbolic"
                    text: i18nc("@action:button Enable encryption in this room", "Enable Encryption…")
                    onTriggered: (confirmEncryptionDialog.createObject(QQC2.Overlay.overlay, {
                        room: root.room
                    }) as ConfirmEncryptionDialog).open()
                }
            }
        }
        Forms.FormGroup {
            title: i18nc("@option:check", "Access")
            Forms.FormEntry {
                enabled: root.room.canSendState("m.room.join_rules")
                subtitle: i18nc("@info", "Only invited people can join.")
                contentItem: QQC2.RadioButton {
                    text: i18nc("@option:check", "Private (invite only)")
                    checked: root.room.joinRuleString === "invite"
                    onCheckedChanged: if (checked && root.room.joinRuleString != "invite") {
                        root.room.joinRuleString = "invite";
                    }
                }
            }
            Forms.FormEntry {
                enabled: root.room.canSendState("m.room.join_rules") && ["8", "9", "10", "11", "12"].includes(root.room.version)
                subtitle: i18nc("@info", "Anyone in the selected spaces can find and join.") + (!["8", "9", "10", "11", "12"].includes(root.room.version) ? `\n${root.needUpgradeRoom}` : "")
                contentItem: QQC2.RadioButton {
                    text: i18nc("@option:check", "Space members")
                    checked: root.room.joinRuleString === "restricted"
                    onCheckedChanged: if (checked && root.room.joinRuleString != "restricted") {
                        (selectSpacesDialog.createObject(QQC2.Overlay.overlay) as SelectSpacesDialog).open();
                    }
                }
                trailingItems: QQC2.Button {
                    visible: root.room.joinRuleString === "restricted"
                    text: i18nc("@action:button", "Select spaces")
                    icon.name: "list-add"

                    onClicked: (selectSpacesDialog.createObject(QQC2.Overlay.overlay) as SelectSpacesDialog).open()

                    QQC2.ToolTip.text: text
                    QQC2.ToolTip.delay: Platform.Units.toolTipDelay
                    QQC2.ToolTip.visible: hovered

                    Component {
                        id: selectSpacesDialog
                        SelectSpacesDialog {
                            room: root.room
                        }
                    }
                }
            }
            Forms.FormEntry {
                // https://spec.matrix.org/v1.4/rooms/#feature-matrix
                enabled: root.room.canSendState("m.room.join_rules") && ["7", "8", "9", "10", "11", "12"].includes(root.room.version)
                subtitle: i18nc("@info", "People not in the room need to request an invite to join the room.") + (!["7", "8", "9", "10", "11", "12"].includes(root.room.version) ? `\n${root.needUpgradeRoom}` : "")
                contentItem: QQC2.RadioButton {
                    text: i18nc("@option:check", "Knock")
                    checked: root.room.joinRuleString === "knock"
                    onCheckedChanged: if (checked && root.room.joinRuleString != "knock") {
                        root.room.joinRuleString = "knock";
                    }
                }
            }
            Forms.FormEntry {
                enabled: root.room.canSendState("m.room.join_rules")
                subtitle: i18nc("@option:check", "Anyone can find and join.")
                contentItem: QQC2.RadioButton {
                    text: i18nc("@option:check", "Public")
                    checked: root.room.joinRuleString === "public"
                    onCheckedChanged: if (checked && root.room.joinRuleString != "public") {
                        root.room.joinRuleString = "public";
                    }
                }
            }
        }
        Forms.FormGroup {
            title: i18nc("@option:check", "Message history visibility")
            Forms.FormEntry {
                enabled: root.room.canSendState("m.room.history_visibility")
                subtitle: i18nc("@option:check", "Anyone, regardless of whether they have joined, can view history.")
                contentItem: QQC2.RadioButton {
                    text: i18nc("@option:check", "Anyone")
                    checked: root.room.historyVisibility === "world_readable"
                    onCheckedChanged: if (checked) {
                        root.room.historyVisibility = "world_readable";
                    }
                }
            }
            Forms.FormEntry {
                enabled: root.room.canSendState("m.room.history_visibility")
                subtitle: i18nc("@option:check", "All members can view the entire message history, even before they joined.")
                contentItem: QQC2.RadioButton {
                    text: i18nc("@option:check", "Members only")
                    checked: root.room.historyVisibility === "shared"
                    onCheckedChanged: if (checked) {
                        root.room.historyVisibility = "shared";
                    }
                }
            }
            Forms.FormEntry {
                enabled: root.room.canSendState("m.room.history_visibility")
                subtitle: i18nc("@option:check", "New members can view the message history from the point they were invited to the room.")
                contentItem: QQC2.RadioButton {
                    text: i18nc("@option:check", "Members only (since invite)")
                    checked: root.room.historyVisibility === "invited"
                    onCheckedChanged: if (checked) {
                        root.room.historyVisibility = "invited";
                    }
                }
            }
            Forms.FormEntry {
                enabled: root.room.canSendState("m.room.history_visibility")
                subtitle: i18nc("@option:check", "New members can view the message history from the point they joined the room.")
                contentItem: QQC2.RadioButton {
                    text: i18nc("@option:check", "Members only (since joining)")
                    checked: root.room.historyVisibility === "joined"
                    onCheckedChanged: if (checked) {
                        root.room.historyVisibility = "joined";
                    }
                }
            }
        }
    }

    property Component confirmEncryptionDialog: Component {
        id: confirmEncryptionDialog

        ConfirmEncryptionDialog {
            onClosed: {
                // At the point this is executed, the state in the room is not yet changed.
                // The value will be updated when room.onEncryption() emitted.
                // This is in case if user simply closed the dialog.
                enableEncryptionSwitch.checked = false;
            }
        }
    }

    property Connections connections: Connections {
        target: root.room
        function onEncryption() {
            enableEncryptionSwitch.checked = root.room.usesEncryption;
        }
    }
}
