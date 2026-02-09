// SPDX-FileCopyrightText: 2026 Zach Scott <dagg@kyzune.com>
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
        registrationTokenField.forceActiveFocus();
    }

    Forms.FormEntry {
        id: registrationTokenTextField
        title: i18nc("@label", "Registration Token:")
        clickEnabled: false
        contentItem: ColumnLayout {
            Layout.fillWidth: true
            KControls.PasswordField {
                id: registrationTokenField
                Layout.fillWidth: true
                placeholderText: i18n("Registration token")
                onTextChanged: timer.restart()
                Keys.onReturnPressed: {
                    if (root.nextAction.enabled) {
                        root.nextAction.trigger();
                    }
                }
            }
            KControls.InlineMessage {
                Layout.fillWidth: true
                visible: Registration.status === Registration.InvalidRegistrationToken
                text: i18nc("@info", "Invalid registration token")
                type: KControls.MessageType.Error
            }
        }
    }

    Timer {
        id: timer
        interval: 500
        onTriggered: Registration.registrationToken = registrationTokenField.text
    }

    nextAction: QQC2.Action {
        onTriggered: Registration.registerAccount();
        enabled: Registration.status === Registration.Ready || Registration.status === Registration.NoRegistrationTokenPrevalidation
    }

    previousAction: QQC2.Action {
        onTriggered: root.processed("RegisterPassword")
    }
}
