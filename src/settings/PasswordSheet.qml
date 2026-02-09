// SPDX-FileCopyrightText: 2024 James Graham <james.h.graham@protonmail.com>
// SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts

import org.kde.kirigami.platform as Platform
import org.kde.kirigami.controls as KControls
import org.kde.kirigami.forms as Forms
import org.kde.kirigami.dialogs as KDialogs

KDialogs.Dialog {
    id: root

    signal submitPassword(string password)

    title: i18nc("@title:dialog", "Enter password")

    preferredWidth: Platform.Units.gridUnit * 24

    standardButtons: QQC2.Dialog.Ok | QQC2.Dialog.Cancel
    onAccepted: {
        root.submitPassword(passwordField.text);
        passwordField.text = "";
        root.close();
    }

    contentItem: Forms.FormGroup {
        background: null
        Forms.FormEntry {
            title: i18nc("@label:textbox", "Password:")
            clickEnabled: false
            fullWidth: true
            contentItem: KControls.PasswordField {
                id: passwordField
                Layout.fillWidth: true
            }
        }
    }
}
