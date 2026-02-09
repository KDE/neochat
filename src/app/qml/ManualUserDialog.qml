// SPDX-FileCopyrightText: 2024 James Graham <james.h.graham@protonmail.com>
// SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts

import org.kde.kirigami.platform as Platform
import org.kde.kirigami.controls as KirigamiControls
import org.kde.kirigami.dialogs as KDialog

import org.kde.neochat

KDialog.Dialog {
    id: root

    /**
     * @brief The connection for the current user.
     */
    required property NeoChatConnection connection

    /**
     * @brief Thrown when a user is selected.
     */
    signal userSelected(string userId)

    title: i18nc("@title", "User ID")
    showCloseButton: false

    width: Math.min(QQC2.ApplicationWindow.window.width, Platform.Units.gridUnit * 24)
    leftPadding: Platform.Units.largeSpacing
    rightPadding: Platform.Units.largeSpacing
    topPadding: Platform.Units.largeSpacing
    bottomPadding: Platform.Units.largeSpacing
    standardButtons: QQC2.Dialog.Cancel

    onAccepted: root.userSelected(userIdText.text)

    contentItem: ColumnLayout {
        QQC2.Label {
            id: roomIDTextFieldLabel
            Layout.fillWidth: true
            text: i18n("User ID:")
        }
        QQC2.TextField {
            id: userIdText
            property bool isValidText: text.match(/@(.+):(.+)/g)
            property bool correctStart: text.startsWith("@")

            Layout.fillWidth: true
            Accessible.name: roomIDTextFieldLabel.text
            onTextChanged: timer.restart()
        }
        KirigamiControls.InlineMessage {
            Layout.fillWidth: true
            visible: !timer.running && (!userIdText.isValidText || !userIdText.correctStart)
            text: {
                if (userIdText.text.length > 0 && !userIdText.correctStart) {
                    return i18n("User IDs Must start with @");
                }
                if (timer.running) {
                    return "";
                }
                if (userIdText.text.length > 0 && !userIdText.isValidText) {
                    return i18n("The input is not a valid user ID");
                }
                return userIdText.correctStart ? "" : i18n("User IDs Must start with @");
            }
            type: userIdText.text.length > 0 ? KirigamiControls.MessageType.Error : KirigamiControls.MessageType.Information
        }
        Timer {
            id: timer
            interval: 1000
        }
    }

    onVisibleChanged: {
        userIdText.forceActiveFocus();
        timer.restart();
    }

    footer: QQC2.DialogButtonBox {
        QQC2.Button {
            text: i18nc("@action:button Perform an action with this user ID", "Ok")
            icon.name: "checkmark"
            enabled: userIdText.isValidText

            onClicked: root.accept()

            QQC2.DialogButtonBox.buttonRole: QQC2.DialogButtonBox.AcceptRole
        }
    }
}
