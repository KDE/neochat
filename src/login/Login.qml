// SPDX-FileCopyrightText: 2020 Carl Schwan <carl@carlschwan.eu>
// SPDX-FileCopyrightText: 2020 Tobias Fella <tobias.fella@kde.org>
// SPDX-License-Identifier: GPL-2.0-or-later

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts

import org.kde.kirigami.forms as Forms

import org.kde.neochat

LoginStep {
    id: root

    onActiveFocusChanged: if (activeFocus)
        matrixIdField.forceActiveFocus()

    Component.onCompleted: {
        LoginHelper.matrixId = "";
    }

    Forms.FormEntry {
        id: idEntry
        title: i18n("Matrix ID:")
        clickEnabled: false
        fullWidth: true
        contentItem: QQC2.TextField {
            id: matrixIdField
            Layout.fillWidth: true
            Accessible.name: idEntry.title
            text: LoginHelper.matrixId
            placeholderText: "@user:example.org"
            onTextChanged: LoginHelper.matrixId = text
            Keys.onReturnPressed: {
                root.nextAction.trigger();
            }
        }
    }

    nextAction: QQC2.Action {
        text: LoginHelper.isLoggedIn ? i18n("Already logged in") : (LoginHelper.testing && matrixIdField.acceptableInput) ? i18n("Loading…") : i18nc("@action:button", "Continue")
        onTriggered: {
            if (LoginHelper.supportsSso && LoginHelper.supportsPassword) {
                root.processed("LoginMethod");
            } else if (LoginHelper.supportsSso) {
                root.processed("Sso");
            } else {
                root.processed("Password");
            }
        }
        enabled: LoginHelper.homeserverReachable
    }
    previousAction: QQC2.Action {
        onTriggered: {
            root.processed("LoginRegister");
        }
    }
}
