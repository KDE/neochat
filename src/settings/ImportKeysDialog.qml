// SPDX-FileCopyrightText: 2024 Tobias Fella <tobias.fella@kde.org>
// SPDX-License-Identifier: LGPL-2.0-or-later

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Dialogs
import QtQuick.Layouts

import org.kde.kirigami.controls as KControls
import org.kde.kirigami.layouts as KLayouts
import org.kde.kirigami.forms as Forms

import org.kde.neochat

KControls.ScrollablePage {
    id: root

    required property NeoChatConnection connection

    property string backupFile: ""

    signal success

    title: i18nc("@title:window", "Import Keys")

    header: KControls.InlineMessage {
        id: banner
        showCloseButton: true
        visible: false
        type: KControls.MessageType.Error
        position: KControls.InlineMessage.Position.Header
    }

    Forms.Form {
        Forms.FormGroup {
            Forms.FormAction {
                id: fileButton
                subtitle: root.backupFile
                action: QQC2.Action {
                    text: i18nc("@action:button", "Choose backup file")
                    icon.name: "cloud-upload"
                    onTriggered: {
                        let dialog = Qt.createComponent("QtQuick.Dialogs", "FileDialog").createObject(root, {
                            fileMode: FileDialog.OpenFile
                        });
                        dialog.accepted.connect(() => {
                            root.backupFile = dialog.selectedFile.toString();
                        });
                        dialog.open();
                    }
                }
            }
            Forms.FormSeparator {}
            Forms.FormEntry {
                title: i18nc("@label:textbox", "Passphrase:")
                clickEnabled: false
                fullWidth: true
                contentItem: KControls.PasswordField {
                    id: passphraseField
                    Layout.fillWidth: true
                }
            }
            Forms.FormSeparator {}
            Forms.FormAction {
                enabled: root.backupFile.length > 0 && passphraseField.text.length > 0
                action: QQC2.Action {
                    text: i18nc("@action:button", "Import keys")
                    onTriggered: {
                        banner.visible = false;
                        let error = KeyImport.importKeys(Controller.loadFileContent(root.backupFile), passphraseField.text, root.connection);
                        passphraseField.text = "";
                        if (error === KeyImport.Success) {
                            root.success();
                            (root.KLayouts.PageStack.pageStack as KControls.PageRow).layers.pop();
                        } else if (error === KeyImport.InvalidPassphrase) {
                            banner.text = i18nc("@info", "Invalid passphrase");
                            banner.type = KControls.MessageType.Error;
                            banner.visible = true;
                        } else if (error === KeyImport.InvalidData) {
                            banner.text = i18nc("@info", "Invalid key backup data");
                            banner.type = KControls.MessageType.Error;
                            banner.visible = true;
                        } else {
                            banner.text = i18nc("@info", "Unknown error");
                            banner.type = KControls.MessageType.Error;
                            banner.visible = true;
                        }
                    }
                }
            }
        }
    }
}
