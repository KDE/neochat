// SPDX-FileCopyrightText: 2025 Joshua Goins <josh@redstrate.com>
// SPDX-License-Identifier: GPL-2.0-or-later

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts

import org.kde.kirigami.controls as KControls
import org.kde.kirigami.forms as Forms

import org.kde.neochat

KControls.ScrollablePage {
    id: root

    property NeoChatRoom room

    title: i18nc('@title:window', 'Profile')

    function setDisplayName(): void {
        root.room.connection.localUser.rename(displayNameDelegate.text, root.room);
    }

    Forms.Form {
        Forms.FormGroup {
            Forms.FormEntry {
                contentItem: QQC2.Label {
                    id: noticeLabel
                    text: i18nc("@info", "Customize your profile only for this room.")
                }
            }
            Forms.FormSeparator {}
            Forms.FormEntry {
                title: i18nc("@label:textbox", "Display Name")
                fullWidth: true
                contentItem: QQC2.TextField {
                    id: displayNameDelegate
                    Layout.fillWidth: true
                    text: root.room.member(root.room.connection.localUserId).displayName
                }
            }
        }
        Forms.FormGroup {
            Forms.FormAction {
                action: QQC2.Action {
                    icon.name: "document-save-symbolic"
                    text: i18nc("@action:button Save profile", "Save")
                    onTriggered: root.setDisplayName()
                }
            }
            Forms.FormSeparator {}
            Forms.FormAction {
                action: QQC2.Action {
                    icon.name: "kt-restore-defaults-symbolic"
                    text: i18nc("@action:button", "Reset to Default")
                    onTriggered: {
                        displayNameDelegate.text = root.room.connection.localUser.displayName;
                        root.setDisplayName();
                    }
                }
            }
        }
    }
}
