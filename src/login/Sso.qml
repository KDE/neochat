// SPDX-FileCopyrightText: 2020 Tobias Fella <tobias.fella@kde.org>
// SPDX-License-Identifier: GPL-2.0-or-later

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts

import org.kde.kirigami.forms as Forms

import org.kde.neochat

LoginStep {
    id: root

    noControls: true

    Component.onCompleted: LoginHelper.loginWithSso()

    Connections {
        target: LoginHelper
        function onSsoUrlChanged() {
            UrlHelper.openUrl(LoginHelper.ssoUrl);
        }
    }

    Forms.FormEntry {
        contentItem: QQC2.Label {
            Layout.fillWidth: true
            text: i18n("Continue the login process in your browser.")
        }
    }

    previousAction: QQC2.Action {
        onTriggered: root.processed("Login")
    }

    nextAction: QQC2.Action {
        text: i18nc("@action:button", "Re-open SSO URL")
        onTriggered: UrlHelper.openUrl(LoginHelper.ssoUrl)
    }
}
