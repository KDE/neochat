// SPDX-FileCopyrightText: 2023 Tobias Fella <tobias.fella@kde.org>
// SPDX-License-Identifier: GPL-2.0-or-later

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

    required property NeoChatConnection connection

    title: i18nc("@title:window", "Security & Safety")

    header: KControls.InlineMessage {
        id: banner
        showCloseButton: true
        visible: false
        type: KControls.MessageType.Error
        position: KControls.InlineMessage.Position.Header
    }

    Forms.Form {
        Forms.FormGroup {
            Forms.FormEntry {
                clickEnabled: true
                leadingItems: Primitives.Icon {
                    implicitWidth: Platform.Units.iconSizes.smallMedium
                    implicitHeight: Platform.Units.iconSizes.smallMedium
                    source: "im-invisible-user"
                }
                contentItem: QQC2.Label {
                    Layout.fillWidth: true
                    text: i18nc("@action:button", "Ignored Users")
                    horizontalAlignment: QQC2.Label.AlignLeft
                }
                onClicked: root.QQC2.ApplicationWindow.window.pageStack.layers.push(ignoredUsersDialogComponent);
            }
        }
        Forms.FormGroup {
            title: i18nc("@title:group", "Messages")
            Forms.FormEntry {
                subtitle: i18nc("@info:label", "You can customize this per-room under room settings. If unchecked, disables link previews in every room.")
                contentItem: QQC2.CheckBox {
                    text: i18nc("@label:checkbox", "Show link previews")
                    checked: NeoChatConfig.showLinkPreview
                    onToggled: {
                        NeoChatConfig.showLinkPreview = checked;
                        NeoChatConfig.save();
                    }
                }
            }
            Forms.FormSeparator {}
            Forms.FormEntry {
                contentItem: QQC2.CheckBox {
                    text: i18nc("@label:checkbox", "Send typing notifications")
                    enabled: !NeoChatConfig.isTypingNotificationsImmutable
                    checked: NeoChatConfig.typingNotifications
                    onToggled: {
                        NeoChatConfig.typingNotifications = checked;
                        NeoChatConfig.save();
                    }
                }
            }
            Forms.FormSeparator {}
            Forms.FormEntry {
                visible: Controller.libquotientMinorVersion >= 10
                contentItem: QQC2.CheckBox {
                    text: i18nc("@option:check", "Send read receipts")
                    checked: NeoChatConfig.publicReadReceipts
                    enabled: !NeoChatConfig.isPublicReadReceiptsImmutable
                    onToggled: {
                        NeoChatConfig.publicReadReceipts = checked;
                        NeoChatConfig.save();
                    }
                }
            }
            Forms.FormSeparator {}
            Forms.FormEntry {
                subtitle: i18nc("@info", "When this option is enabled, images and videos are only shown after a button is clicked.")
                contentItem: QQC2.CheckBox {
                    text: i18nc("@label:checkbox", "Hide images and videos by default")
                    checked: NeoChatConfig.hideImages
                    enabled: !NeoChatConfig.isHideImagesImmutable
                    onToggled: {
                        NeoChatConfig.hideImages = checked;
                        NeoChatConfig.save();
                    }
                }
            }
        }
        Forms.FormGroup {
            title: i18nc("@title:group", "Invites")
            Forms.FormEntry {
                subtitle: i18nc("@info:description", "Anyone can send you invites.")
                contentItem: QQC2.RadioButton {
                    text: i18nc("@info:label", "Everyone")
                    checked: !NeoChatConfig.rejectUnknownInvites && !root.connection.blockAllInvites
                }
            }
            Forms.FormEntry {
                subtitle: root.connection.canCheckMutualRooms ? i18nc("@info", "Only users you share a room with can send you invites.") : i18nc("@info", "Your server does not support this setting.")
                contentItem: QQC2.RadioButton {
                    text: i18nc("@option:check", "Known users")
                    checked: NeoChatConfig.rejectUnknownInvites
                    enabled: !NeoChatConfig.isRejectUnknownInvitesImmutable && root.connection.canCheckMutualRooms
                    onCheckedChanged: {
                        NeoChatConfig.rejectUnknownInvites = checked;
                        NeoChatConfig.save();
                    }
                }
            }
            Forms.FormEntry {
                subtitle: root.connection.supportsMatrixSpecVersion("v1.18") ? i18nc("@info:description", "No one can send you invites.") : i18nc("@info", "Your server does not support this setting.")
                contentItem: QQC2.RadioButton {
                    text: i18nc("@info:label", "No one")
                    checked: root.connection.blockAllInvites
                    enabled: root.connection.supportsMatrixSpecVersion("v1.18")
                    onCheckedChanged: root.connection.blockAllInvites = checked
                }
            }
        }
        Forms.FormGroup {
            title: i18nc("@title:group", "Encryption")
            Forms.FormEntry {
                subtitle: i18nc("@info", "If enabled, NeoChat will use encryption when starting new direct messages.")
                contentItem: QQC2.CheckBox {
                    text: i18nc("@option:check", "Turn on encryption in new chats")
                    checked: NeoChatConfig.preferUsingEncryption
                    enabled: !NeoChatConfig.isPreferUsingEncryptionImmutable
                    onToggled: {
                        NeoChatConfig.preferUsingEncryption = checked;
                        NeoChatConfig.save();
                    }
                }
            }
            Forms.FormSeparator {}
            Forms.FormAction {
                subtitle: i18nc("@info", "Import or unlock encryption keys from other devices.")
                action: QQC2.Action {
                    text: i18nc("@action:inmenu", "Manage Key Storage")
                    icon.name: "unlock"
                    onTriggered: root.QQC2.ApplicationWindow.window.pageStack.layers.push(Qt.createComponent('org.kde.neochat', 'ManageKeyStorageDialog'), {
                        connection: root.connection
                    })
                }
            }
            Forms.FormSeparator {}
            Forms.FormAction {
                subtitle: i18nc("@info", "Import encryption keys from a backup file.")
                action: QQC2.Action {
                    text: i18nc("@action:button", "Import Keys")
                    icon.name: "document-import"
                    onTriggered: {
                        let dialog = root.QQC2.ApplicationWindow.window.pageStack.layers.push(Qt.createComponent("org.kde.neochat.settings", "ImportKeysDialog"), {
                            connection: root.connection
                        });
                        dialog.success.connect(() => {
                            banner.text = i18nc("@info", "Keys imported successfully");
                            banner.type = Kirigami.MessageType.Positive;
                            banner.visible = true;
                        });
                        banner.visible = false;
                    }
                }
            }
            Forms.FormSeparator {}
            Forms.FormAction {
                subtitle: i18nc("@info", "Export this device's encryption keys to a file.")
                action: QQC2.Action {
                    text: i18nc("@action:button", "Export Keys")
                    icon.name: "document-export"
                    onTriggered: {
                        root.QQC2.ApplicationWindow.window.pageStack.layers.push(Qt.createComponent("org.kde.neochat.settings", "ExportKeysDialog"), {
                            connection: root.connection
                        });
                        banner.visible = false;
                    }
                }
            }
        }
    }

    Component {
        id: ignoredUsersDialogComponent
        IgnoredUsersDialog {
            connection: root.connection
        }
    }
}
