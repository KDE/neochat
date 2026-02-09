// SPDX-FileCopyrightText: 2023 Tobias Fella <tobias.fella@kde.org>
// SPDX-FileCopyrightText: 2025 Joshua Goins <josh@redstrate.com>
// SPDX-License-Identifier: GPL-2.0-or-later

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts

import org.kde.kirigami.platform as Platform
import org.kde.kirigami.primitives as Primitives
import org.kde.kirigami.controls as KControls
import org.kde.kirigami.forms as Forms
import org.kde.kirigamiaddons.labs.components as KirigamiComponents

import org.kde.neochat

ColumnLayout {
    id: root

    required property NeoChatRoom currentRoom
    readonly property var invitingMember: currentRoom.qmlSafeMember(currentRoom.invitingUserId)
    readonly property string inviteTimestamp: root.currentRoom.inviteTimestamp.toLocaleString(Qt.locale(), Locale.ShortFormat)

    spacing: Platform.Units.smallSpacing

    Item {
        Layout.fillHeight: true
    }

    QQC2.AbstractButton {
        Layout.alignment: Qt.AlignHCenter
        contentItem: KirigamiComponents.Avatar {
            implicitWidth: Platform.Units.iconSizes.huge
            implicitHeight: Platform.Units.iconSizes.huge

            name: root.invitingMember.displayName
            source: NeoChatConfig.hideImages ? undefined : root.invitingMember.avatarUrl
            color: root.invitingMember.color
        }
        onClicked: RoomManager.resolveResource(root.currentRoom.invitingUserId)
    }

    Loader {
        active: !root.currentRoom.isDirectChat()

        Layout.alignment: Qt.AlignHCenter
        Layout.fillWidth: true

        sourceComponent: ColumnLayout {
            spacing: Platform.Units.smallSpacing

            QQC2.Label {
                text: i18nc("@info:label 'Username' has invited you to this room at 'timestamp'.", "%1 has invited you to this room at %2.", root.invitingMember.displayName, root.inviteTimestamp)

                Layout.alignment: Qt.AlignHCenter
            }

            KControls.Heading {
                text: root.currentRoom.displayName

                Layout.alignment: Qt.AlignHCenter
            }

            KControls.SelectableLabel {
                Layout.fillWidth: true
                font: Platform.Theme.smallFont
                textFormat: TextEdit.PlainText
                visible: root.currentRoom && root.currentRoom.canonicalAlias
                text: root.currentRoom && root.currentRoom.canonicalAlias ? root.currentRoom.canonicalAlias : ""
                color: Platform.Theme.disabledTextColor
                horizontalAlignment: Text.AlignHCenter
            }
        }
    }

    Loader {
        active: root.currentRoom.isDirectChat()

        Layout.alignment: Qt.AlignHCenter
        Layout.fillWidth: true

        sourceComponent: ColumnLayout {
            spacing: Platform.Units.smallSpacing

            KControls.Heading {
                text: root.invitingMember.displayName

                Layout.alignment: Qt.AlignHCenter
            }

            QQC2.Label {
                text: root.invitingMember.id
                color: Platform.Theme.disabledTextColor

                Layout.alignment: Qt.AlignHCenter
            }

            QQC2.Label {
                text: i18nc("@info:label This user invited you to chat at 'timestamp'", "This user invited you to chat at %1.", root.inviteTimestamp)

                Layout.alignment: Qt.AlignHCenter
            }
        }
    }

    Forms.Form {
        Layout.fillWidth: true
        Forms.FormGroup {
            Forms.FormAction {
                action: QQC2.Action {
                    text: i18nc("@action:button Accept this invite", "Accept Invite")
                    icon.name: "dialog-ok-symbolic"
                    onTriggered: root.currentRoom.acceptInvitation()
                }
            }
            Forms.FormSeparator {}
            Forms.FormAction {
                action: QQC2.Action {
                    text: i18nc("@action:button Reject this invite", "Reject Invite")
                    icon.name: "dialog-cancel-symbolic"
                    onTriggered: root.currentRoom.forget()
                }
            }
        }
        Forms.FormGroup {
            Forms.FormAction {
                action: QQC2.Action {
                    text: i18nc("@action:button View this user's profile", "View %1's Profile", root.invitingMember.displayName)
                    icon.name: "user-properties-symbolic"
                    onTriggered: RoomManager.resolveResource(root.currentRoom.invitingUserId)
                }
            }
            Forms.FormSeparator {}
            Forms.FormAction {
                action: QQC2.Action {
                    text: i18nc("@action:button Ignore the user", "Ignore %1 and Reject Invite", root.invitingMember.displayName)
                    icon.name: "list-remove-symbolic"
                    onTriggered: {
                        root.currentRoom.forget()
                        root.currentRoom.connection.addToIgnoredUsers(root.currentRoom.invitingUserId);
                    }
                }
            }
        }
    }
    RowLayout {
        visible: (root.currentRoom.connection as NeoChatConnection).canCheckMutualRooms
        spacing: 0

        Layout.topMargin: Platform.Units.largeSpacing * 2
        Layout.fillWidth: true

        Item {
            Layout.fillWidth: true
        }

        RowLayout {
            spacing: Platform.Units.smallSpacing

            Layout.fillWidth: true

            Item {
                Layout.fillWidth: true
            }

            Primitives.Icon {
                source: "help-hint-symbolic"
                color: Platform.Theme.disabledTextColor

                Layout.preferredWidth: Platform.Units.iconSizes.small
                Layout.preferredHeight: Platform.Units.iconSizes.small
            }

            QQC2.Label {
                color: Platform.Theme.disabledTextColor
                text: xi18nc("@info:label Ensure you are referring to the same translation used for that settings page", "You can reject invitations from unknown users under the <interface>Security & Safety</interface> settings.")
                wrapMode: Text.WordWrap

                // + 5 to prevent it from wrapping unnecessarily
                Layout.maximumWidth: implicitWidth + 5
                Layout.fillWidth: true
            }

            Item {
                Layout.fillWidth: true
            }
        }

        Item {
            Layout.fillWidth: true
        }
    }

    Item {
        Layout.fillHeight: true
    }
}
