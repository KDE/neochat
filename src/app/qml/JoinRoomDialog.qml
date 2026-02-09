// SPDX-FileCopyrightText: 2024 Tobias Fella <tobias.fella@kde.org>
// SPDX-License-Identifier: GPL-2.0-or-later

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts

import org.kde.kirigami.platform as Platform
import org.kde.kirigami.controls as KirigamiControls
import org.kde.kirigami.primitives as Primitives
import org.kde.kirigami.dialogs as KDialogs
import org.kde.kirigami.forms as Forms
import org.kde.kirigamiaddons.components as KirigamiComponents

import org.kde.neochat

KDialogs.Dialog {
    id: root

    required property string room
    required property NeoChatConnection connection

    leftPadding: 0
    rightPadding: 0
    topPadding: 0
    bottomPadding: 0

    standardButtons: KDialogs.Dialog.NoButton

    width: Math.min(QQC2.ApplicationWindow.window.width, Platform.Units.gridUnit * 24)
    title: i18nc("@title:dialog", "Join Room")

    contentItem: Forms.FormGroup {
        background: null
        Forms.FormEntry {
            leadingItems: KirigamiComponents.Avatar {
                id: avatar
                implicitWidth: Platform.Units.iconSizes.large
                implicitHeight: Platform.Units.iconSizes.large

                name: root.room.slice(1, -1)
                initialsMode: KirigamiComponents.Avatar.UseInitials
            }
            contentItem: KirigamiControls.Heading {
                level: 1
                Layout.fillWidth: true
                font.bold: true

                elide: Text.ElideRight
                wrapMode: Text.NoWrap
                text: root.room
                textFormat: Text.PlainText
            }
        }
        Forms.FormSeparator {}
        Forms.FormAction {
            visible: root.connection.inKDESession()
            action: QQC2.Action {
                text: i18nc("@action:button", "Join room")
                icon.name: "irc-join-channel"
                onTriggered: {
                    RoomManager.resolveResource(root.room, "join_confirmed");
                    root.close();
                }
            }
        }
    }
}
