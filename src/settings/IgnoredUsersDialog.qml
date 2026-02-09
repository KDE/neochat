// SPDX-FileCopyrightText: 2024 Tobias Fella <tobias.fella@kde.org>
// SPDX-License-Identifier: GPL-2.0-or-later

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts

import org.kde.kirigami.platform as Platform
import org.kde.kirigami.controls as KControls
import org.kde.kirigami.forms as Forms

import org.kde.neochat

KControls.ScrollablePage {
    id: root

    required property NeoChatConnection connection

    title: i18nc("@title:window", "Ignored Users")

    width: Platform.Units.gridUnit * 16
    height: Platform.Units.gridUnit * 32

    children: KControls.PlaceholderMessage {
        icon.name: "im-invisible-user"
        text: i18nc("Placeholder message when no user is ignored", "No ignored users")
        visible: repeater.count === 0

        anchors.centerIn: parent
    }

    Forms.Form {
        Forms.FormGroup {
            visible: repeater.count > 0
            Repeater {
                id: repeater
                model: root.connection.ignoredUsers()
                delegate: Forms.FormEntry {
                    id: ignoredUserDelegate
                    required property string modelData
                    contentItem: RowLayout {
                        spacing: 0
                        QQC2.Label {
                            Layout.fillWidth: true
                            text: ignoredUserDelegate.modelData
                            elide: Text.ElideRight
                            Accessible.ignored: true // base class sets this text on root already
                        }
                        QQC2.ToolButton {
                            text: i18nc("@action:button", "Unignore this user")
                            icon.name: "list-remove-symbolic"
                            onClicked: root.connection.removeFromIgnoredUsers(ignoredUserDelegate.modelData)
                            display: QQC2.Button.IconOnly
                            QQC2.ToolTip.text: text
                            QQC2.ToolTip.visible: hovered
                            QQC2.ToolTip.delay: Platform.Units.toolTipDelay
                            Layout.preferredHeight: Platform.Units.gridUnit * 2
                        }
                    }
                }
            }
        }
    }

    Connections {
        target: root.connection
        function onIgnoredUsersListChanged() {
            repeater.model = root.connection.ignoredUsers();
        }
    }
}
