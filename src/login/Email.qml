// SPDX-FileCopyrightText: 2023 Tobias Fella <tobias.fella@kde.org>
// SPDX-License-Identifier: GPL-2.0-or-later

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts

import org.kde.kirigami.platform as Platform
import org.kde.kirigami.primitives as Primitives
import org.kde.kirigami.forms as Forms

import org.kde.neochat

LoginStep {
    id: root

    onActiveFocusChanged: if (activeFocus) {
        emailField.forceActiveFocus();
    }

    Forms.FormEntry {
        id: emailEntry
        title: i18n("Add an e-mail address:")
        clickEnabled: false
        contentItem: QQC2.TextField {
            id: emailField
            Layout.fillWidth: true
            Accessible.name: emailEntry.title
            placeholderText: "user@example.com"
            onTextChanged: Registration.email = text
            Keys.onReturnPressed: {
                if (root.nextAction.enabled) {
                    root.nextAction.trigger();
                }
            }
        }
    }
    Forms.FormEntry {
        id: confirmEntry
        visible: false
        title: i18n("Confirm e-mail address")
        subtitle: i18n("A confirmation e-mail has been sent to your address. Please continue here <b>after</b> clicking on the confirmation link in the e-mail")
        clickEnabled: false
        contentItem: QQC2.TextField {
            Layout.fillWidth: true
            Accessible.name: confirmEntry.title
            onTextChanged: Registration.email = text
            Keys.onReturnPressed: {
                if (root.nextAction.enabled) {
                    root.nextAction.trigger();
                }
            }
        }
    }
    Forms.FormAction {
        id: resendButton
        visible: false
        action: QQC2.Action {
            text: i18nc("@button", "Re-send confirmation e-mail")
            onTriggered: Registration.registerEmail()
        }
    }

    nextAction: QQC2.Action {
        enabled: emailField.text.length > 0
        onTriggered: {
            if (confirmEntry.visible) {
                Registration.registerAccount();
            } else {
                Registration.registerEmail();
                confirmEntry.visible = true;
                resendButton.visible = true;
            }
        }
    }
    previousAction: QQC2.Action {
        onTriggered: root.processed("Username")
    }
}
