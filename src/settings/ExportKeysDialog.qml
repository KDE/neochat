// SPDX-FileCopyrightText: 2024 Tobias Fella <tobias.fella@kde.org>
// SPDX-License-Identifier: LGPL-2.0-or-later

import QtCore
import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import QtQuick.Dialogs

import org.kde.kirigami.controls as KControls
import org.kde.kirigami.forms as Forms

import org.kde.neochat

KControls.ScrollablePage {
    id: root

    title: i18nc("@title:window", "Export Keys")

    required property NeoChatConnection connection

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
                title: i18nc("@label:textbox", "Passphrase:")
                clickEnabled: false
                fullWidth: true
                contentItem: KControls.PasswordField {
                    id: passphraseField
                    Layout.fillWidth: true
                }
            }
            Forms.FormEntry {
                contentItem: QQC2.Label {
                    text: i18n("A passphrase to secure your key backup. It should not be your account password.")
                }
            }
            Forms.FormSeparator {}
            Forms.FormAction {
                enabled: passphraseField.text.length > 0
                action: QQC2.Action {
                    text: i18nc("@action:button", "Export keys")
                    onTriggered: {
                        let dialog = saveDialog.createObject(root);
                        dialog.accepted.connect(() => {
                            banner.visible = false;
                            let error = root.connection.exportMegolmSessions(passphraseField.text, dialog.selectedFile);
                            passphraseField.text = "";
                            if (error === KeyImport.Success) {
                                banner.text = i18nc("@info", "Keys exported successfully");
                                banner.type = Kirigami.MessageType.Positive;
                                banner.visible = true;
                            } else {
                                banner.text = i18nc("@info", "Unknown error");
                                banner.type = Kirigami.MessageType.Error;
                                banner.visible = true;
                            }
                        });
                        dialog.open();
                    }
                }
            }
        }
    }

    Component {
        id: saveDialog
        FileDialog {
            fileMode: FileDialog.SaveFile
            currentFolder: NeoChatConfig.lastSaveDirectory.length > 0 ? NeoChatConfig.lastSaveDirectory : StandardPaths.writableLocation(StandardPaths.DocumentsLocation)
        }
    }
}
