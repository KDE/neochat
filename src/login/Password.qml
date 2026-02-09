// SPDX-FileCopyrightText: 2020 Tobias Fella <tobias.fella@kde.org>
// SPDX-License-Identifier: GPL-2.0-or-later

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts

import org.kde.kirigami.controls as KControls
import org.kde.kirigami.forms as Forms

import org.kde.neochat

LoginStep {
    id: root

    onActiveFocusChanged: if (activeFocus)
        passwordField.forceActiveFocus()

    Forms.FormEntry {
        id: passwordTextField
        enabled: !LoginHelper.isLoggingIn
        title: i18n("Password:")
        clickEnabled: false
        contentItem: ColumnLayout {
            Layout.fillWidth: true
            KControls.PasswordField {
                Layout.fillWidth: true
                onTextChanged: LoginHelper.password = text
                Keys.onReturnPressed: {
                    root.nextAction.trigger();
                }
            }
            KControls.InlineMessage {
                Layout.fillWidth: true
                visible: LoginHelper.isInvalidPassword
                text: i18n("Invalid username or password")
                type: KControls.MessageType.Error
            }
        }
    }

    nextAction: QQC2.Action {
        text: i18nc("@action:button", "Login")
        enabled: passwordField.text.length > 0 && !LoginHelper.isLoggingIn
        onTriggered: {
            root.clearError();
            LoginHelper.login();
        }
    }
    previousAction: QQC2.Action {
        onTriggered: root.processed("Login")
    }
}
