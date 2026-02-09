// SPDX-FileCopyrightText: 2020 Tobias Fella <tobias.fella@kde.org>
// SPDX-License-Identifier: GPL-2.0-or-later

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts

import org.kde.kirigami.platform as Platform
import org.kde.kirigami.primitives as Primitives
import org.kde.kirigami.forms as Forms

import org.kde.neochat.login

LoginStep {
    id: root

    Layout.fillWidth: true

    onActiveFocusChanged: if (activeFocus) {
        loginButton.forceActiveFocus(Qt.TabFocusReason);
    }

    Forms.FormAction {
        id: loginButton
        Layout.fillWidth: true
        action: QQC2.Action {
            text: i18nc("@action:button", "Login")
            icon.name: "user-symbolic"
            onTriggered: root.processed("Login")
        }
    }
    Forms.FormSeparator {}
    Forms.FormAction {
        action: QQC2.Action {
            text: i18nc("@action:button", "Register")
            icon.name: "network-server-symbolic"
            onTriggered: root.processed("Homeserver")
        }
    }
}
