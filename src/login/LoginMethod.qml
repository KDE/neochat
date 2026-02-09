// SPDX-FileCopyrightText: 2020 Tobias Fella <tobias.fella@kde.org>
// SPDX-License-Identifier: GPL-2.0-or-later

import QtQuick
import QtQuick.Controls as QQC2

import org.kde.kirigami.forms as Forms

import org.kde.neochat

LoginStep {
    id: root

    onActiveFocusChanged: if (activeFocus) {
        loginPasswordButton.forceActiveFocus();
    }

    Forms.FormAction {
        id: loginPasswordButton
        action: QQC2.Action {
            text: i18nc("@action:button", "Login with password")
            onTriggered: root.processed("Password")
        }
    }
    Forms.FormAction {
        action: QQC2.Action {
            text: i18nc("@action:button", "Login with single sign-on")
            onTriggered: root.processed("Sso")
        }
    }
}
