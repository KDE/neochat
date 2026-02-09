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
        usernameField.forceActiveFocus();
    }

    Forms.FormEntry {
        title: i18n("Username:")
        clickEnabled: false
        contentItem: ColumnLayout {
            Layout.fillWidth: true
            QQC2.TextField {
                id: usernameField
                Layout.fillWidth: true
                placeholderText: "user"
                onTextChanged: timer.restart()
                Keys.onReturnPressed: {
                    if (root.nextAction.enabled) {
                        root.nextAction.trigger();
                    }
                }
            }
            KControls.InlineMessage {
                Layout.fillWidth: true
                visible: Registration.status === Registration.UsernameTaken
                text: i18n("Username unavailable")
                type: KControls.MessageType.Warning
            }
        }
    }

    Timer {
        id: timer
        interval: 500
        onTriggered: Registration.username = usernameField.text
    }

    nextAction: QQC2.Action {
        text: Registration.status === Registration.TestingUsername ? i18n("Loading") : null

        onTriggered: root.processed("RegisterPassword")
        enabled: Registration.status === Registration.Ready
    }

    previousAction: QQC2.Action {
        onTriggered: root.processed("Homeserver")
    }
}
