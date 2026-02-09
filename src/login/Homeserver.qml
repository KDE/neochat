// SPDX-FileCopyrightText: 2023 Tobias Fella <tobias.fella@kde.org>
// SPDX-License-Identifier: GPL-2.0-or-later

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts

import org.kde.kirigami.controls as KirigamiControls
import org.kde.kirigami.forms as Forms

import org.kde.neochat

LoginStep {
    id: root

    onActiveFocusChanged: if (activeFocus) {
        urlField.forceActiveFocus();
    }

    Forms.FormEntry {
        id: urlEntry
        title: i18n("Server Url:")
        clickEnabled: false
        contentItem: ColumnLayout {
            QQC2.TextField {
                id: urlField
                Layout.fillWidth: true
                Accessible.name: urlEntry.title
                placeholderText: "user@example.com"
                validator: RegularExpressionValidator {
                    regularExpression: /([a-zA-Z0-9\-]+\.)*[a-zA-Z0-9]+(:[0-9]+)?/
                }
                onTextChanged: timer.restart()
                Keys.onReturnPressed: {
                    if (root.nextAction.enabled) {
                        root.nextAction.trigger();
                    }
                }

                Timer {
                    id: timer
                    interval: 500
                    onTriggered: Registration.homeserver = urlField.text
                }
            }
            KirigamiControls.InlineMessage {
                Layout.fillWidth: true
                visible: Registration.status === Registration.ServerNoRegistration
                text: i18n("Registration is disabled on this server.")
            }
        }
    }

    nextAction: QQC2.Action {
        text: Registration.testing ? i18n("Loading") : Registration.status === Registration.Oidc ? i18nc("@action:button", "Continue in Browser") : null
        enabled: Registration.status > Registration.ServerNoRegistration
        onTriggered: {
            if (Registration.status === Registration.Oidc) {
                Qt.openUrlExternally(Registration.oidcUrl)
            } else {
                root.processed("Username")
            }
        }
    }
    previousAction: QQC2.Action {
        onTriggered: root.processed("LoginRegister")
    }
}
