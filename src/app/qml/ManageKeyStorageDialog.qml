// SPDX-FileCopyrightText: 2023 Tobias Fella <tobias.fella@kde.org>
// SPDX-License-Identifier: GPL-2.0-or-later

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

    property bool processing: false
    required property NeoChatConnection connection

    title: i18nc("@title:window", "Manage Key Storage")

    topPadding: Platform.Units.gridUnit
    leftPadding: 0
    rightPadding: 0

    header: KControls.InlineMessage {
        id: banner
        showCloseButton: true
        visible: false
        type: KControls.MessageType.Error
        position: KControls.InlineMessage.Position.Header
    }

    Connections {
        target: root.connection
        function onKeyBackupError(): void {
            securityKeyField.clear()
            root.processing = false
            banner.text = i18nc("@info:status", "The recovery key was not correct.")
            banner.visible = true
        }

        function onKeyBackupUnlocked(): void {
            root.processing = false
            banner.text = i18nc("@info:status", "Encryption keys restored.")
            banner.type = KControls.MessageType.Positive
            banner.visible = true
        }

        function onBackupFinished(result: int): void {
            banner.type = result === NeoChatConnection.Success ? KControls.MessageType.Positive : KControls.MessageType.Error
            banner.text = result === NeoChatConnection.Success ? i18nc("@info", "Loaded keys from backup") : i18nc("@info", "Failed to load keys from backup")
            banner.visible = true;
            root.processing = false;
        }
    }

    Forms.Form {
        Forms.FormGroup {
            title: i18nc("@title", "Verify Session")
            visible: !root.connection.isVerifiedSession // If you've already verified there is nothing to...verify
            Forms.FormEntry {
                title: i18nc("@info:description", "It's recommended to verify this session from another device, if possible. You can do so under the Devices page.")
            }
        }
        Forms.FormGroup {
            title: i18nc("@title", "Unlock using Recovery Key")
            visible: !root.connection.isVerifiedSession || Controller.libquotientMinorVersion >= 10 && (!root.connection.allPrivateCSKeysAvailable || !root.connection.isBackupDecryptionKeyAvailable)  // If you've already verified there is nothing to unlock, but we might not have all private keys
            Forms.FormEntry {
                title: i18nc("@info", "If you have a recovery key (also known as a “security key” or “backup passphrase”), enter it below or upload it as a file.")
            }
            Forms.FormSeparator {}
            Forms.FormEntry {
                title: i18nc("@label:textbox", "Recovery Key:")
                clickEnabled: false
                contentItem: KControls.PasswordField {
                    id: securityKeyField
                    Layout.fillWidth: true
                }
            }
            Forms.FormSeparator {}
            Forms.FormAction {
                enabled: !root.processing
                action: QQC2.Action {
                    text: i18nc("@action:button", "Upload From File")
                    icon.name: "cloud-upload"
                    onTriggered: {
                        root.processing = true
                        openFileDialog.open()
                    }
                }
            }
            Forms.FormSeparator {}
            Forms.FormAction {
                enabled: securityKeyField.text.length > 0 && !root.processing
                action: QQC2.Action {
                    text: i18nc("@action:button", "Unlock")
                    icon.name: "unlock"
                    onTriggered: {
                        root.processing = true
                        root.connection.unlockSSSS(securityKeyField.text)
                    }
                }
            }
        }
        Forms.FormGroup {
            title: i18nc("@title", "Unlock from Cross-Signing")
            visible: root.connection.isVerifiedSession && (Controller.libquotientMinorVersion < 10 || (!root.connection.allPrivateCSKeysAvailable ||  !root.connection.isBackupDecryptionKeyAvailable)) // This is only functional when verified and useless when we already have private keys
            Forms.FormEntry {
                title: i18nc("@info", "If you have previously verified this device, you request encryption keys from other verified devices.")
            }
            Forms.FormSeparator {}
            Forms.FormAction {
                enabled: !root.processing && root.connection.isVerifiedSession
                action: QQC2.Action {
                    text: i18nc("@action:button", "Request From Other Devices")
                    icon.name: "emblem-shared-symbolic"
                    onTriggered: {
                        root.processing = true
                        root.connection.unlockSSSS("")
                    }
                }
            }
        }
        Forms.FormGroup {
            title: i18nc("@title", "Decryption Key Backup")
            visible: Controller.libquotientMinorVersion > 9 && root.connection.isVerifiedSession // This is only functional when verified
            Forms.FormAction {
                enabled: root.connection.isBackupDecryptionKeyAvailable && !root.processing
                action: QQC2.Action {
                    text: i18nc("@action:button", "Load Decryption Keys from Backup")
                    onTriggered: {
                        root.connection.importFromBackup()
                        root.processing = true;
                    }
                }
            }
        }
    }

    readonly property OpenFileDialog openFileDialog: OpenFileDialog {
        id: openFileDialog
        onChosen: path => securityKeyField.text = Controller.loadFileContent(path)
    }
}
