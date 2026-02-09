// SPDX-FileCopyrightText: 2023 Tobias Fella <tobias.fella@kde.org>
// SPDX-License-Identifier: GPL-2.0-or-later

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts

import org.kde.kirigami.controls as KControls
import org.kde.kirigami.forms as Forms

import org.kde.neochat

LoginStep {
    id: root

    onActiveFocusChanged: if (activeFocus) {
        passwordField.forceActiveFocus();
    }

    Forms.FormEntry {
        title: i18n("Password:")
        clickEnabled: false
        contentItem: KControls.PasswordField {
            id: passwordField
            Layout.fillWidth: true
            onTextChanged: Registration.password = text
            Keys.onReturnPressed: {
                confirmPasswordField.forceActiveFocus();
            }
        }
    }
    Forms.FormEntry {
        title: i18n("Confirm Password:")
        clickEnabled: false
        contentItem: ColumnLayout {
            Layout.fillWidth: true
            KControls.PasswordField {
                id: confirmPasswordField
                Layout.fillWidth: true
                placeholderText: i18n("Confirm password")
                onTextChanged: LoginHelper.password = text
                Keys.onReturnPressed: {
                    if (root.nextAction.enabled) {
                        root.nextAction.trigger();
                    }
                }
            }
            KControls.InlineMessage {
                Layout.fillWidth: true
                visible: passwordField.text.length === confirmPasswordField.text.length && passwordField.text !== confirmPasswordField.text
                text: i18n("The passwords do not match.")
                type: KControls.MessageType.Error
            }
        }
    }

    nextAction: QQC2.Action {
        onTriggered: {
            passwordField.enabled = false;
            Registration.registerAccount();
        }
        enabled: passwordField.text === confirmPasswordField.text
    }

    previousAction: QQC2.Action {
        onTriggered: root.processed("Username")
    }
}
