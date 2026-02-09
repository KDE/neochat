// SPDX-FileCopyrightText: 2023 James Graham <james.h.graham@protonmail.com>
// SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL

import QtQuick
import QtQuick.Window
import QtQuick.Layouts
import QtQuick.Controls as QQC2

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
     * @brief Signal emitted when a valid room id or alias is entered.
     */
    signal roomSelected(string roomId, string displayName, url avatarUrl, string alias, string topic, int memberCount, bool isJoined)

    title: i18nc("@title", "Manually Enter a Room")
    showCloseButton: false
    standardButtons: QQC2.Dialog.Cancel

    width: Math.min(QQC2.ApplicationWindow.window.width, Platform.Units.gridUnit * 24)
    leftPadding: Platform.Units.largeSpacing
    rightPadding: Platform.Units.largeSpacing
    topPadding: Platform.Units.largeSpacing
    bottomPadding: Platform.Units.largeSpacing

    onAccepted: {
        // We don't necessarily have all the info so fill out the best we can.
        let roomId = roomIdAliasText.isAlias() ? "" : roomIdAliasText.text;
        let displayName = "";
        let avatarUrl = "";
        let alias = roomIdAliasText.isAlias() ? roomIdAliasText.text : "";
        let topic = "";
        let memberCount = -1;
        let isJoined = false;
        if (roomIdAliasText.room) {
            roomId = roomIdAliasText.room.id;
            displayName = roomIdAliasText.room.displayName;
            avatarUrl = roomIdAliasText.room.avatarUrl.toString().length > 0 ? connection.makeMediaUrl(roomIdAliasText.room.avatarUrl) : "";
            alias = roomIdAliasText.room.canonicalAlias;
            topic = roomIdAliasText.room.topic;
            memberCount = roomIdAliasText.room.joinedCount;
            isJoined = true;
        }
        root.roomSelected(roomId, displayName, avatarUrl, alias, topic, memberCount, isJoined);
    }

    contentItem: ColumnLayout {
        QQC2.Label {
            id: roomIDTextFieldLabel
            Layout.fillWidth: true
            text: i18n("Room ID or Alias:")
        }
        QQC2.TextField {
            id: roomIdAliasText
            property bool isValidText: text.match(/(#|!)(.+):(.+)/g)
            property bool correctStart: text.startsWith("#") || text.startsWith("!")
            property NeoChatRoom room: {
                if (!acceptableInput) {
                    return null;
                }
                if (isAlias()) {
                    return root.connection.roomByAlias(text) as NeoChatRoom;
                } else {
                    return root.connection.room(text) as NeoChatRoom;
                }
            }

            function isAlias() {
                return roomIdAliasText.text.startsWith("#");
            }

            Layout.fillWidth: true
            Accessible.name: roomIDTextFieldLabel.text
            onTextChanged: timer.restart()
        }
        KirigamiControls.InlineMessage {
            Layout.fillWidth: true
            visible: !timer.running && (!roomIdAliasText.isValidText || !roomIdAliasText.correctStart)
            text: {
                if (roomIdAliasText.text.length > 0 && !roomIdAliasText.correctStart) {
                    return i18n("Must start with # for an alias or ! for an ID");
                }
                if (timer.running) {
                    return "";
                }
                if (roomIdAliasText.text.length > 0 && !roomIdAliasText.isValidText) {
                    return i18n("The input is not a valid room ID or alias");
                }
                return roomIdAliasText.correctStart ? "" : i18n("Must start with # for an alias or ! for an ID");
            }
            type: userIdText.text.length > 0 ? KirigamiControls.MessageType.Error : KirigamiControls.MessageType.Information
        }
        Timer {
            id: timer
            interval: 1000
        }
    }

    onVisibleChanged: {
        roomIdAliasText.forceActiveFocus();
        timer.restart();
    }

    footer: QQC2.DialogButtonBox {
        QQC2.Button {
            text: i18nc("@action:button Join this room/space", "Join")
            icon.name: "checkmark"
            enabled: roomIdAliasText.isValidText

            onClicked: root.accept()

            QQC2.DialogButtonBox.buttonRole: QQC2.DialogButtonBox.AcceptRole
        }
    }
}
