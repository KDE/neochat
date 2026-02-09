// SPDX-FileCopyrightText: 2023 James Graham <james.h.graham@protonmail.com>
// SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts

import org.kde.kirigami.platform as Platform
import org.kde.kirigami.primitives as Primitives
import org.kde.kirigami.controls as KControls
import org.kde.kirigami.dialogs as KDialogs
import org.kde.kirigami.layouts as KLayouts
import org.kde.kirigami.forms as Forms
import org.kde.kirigamiaddons.labs.components as Components

import org.kde.neochat

/**
 * @brief A dialog to select a parent space to add to a given room.
 */
KDialogs.Dialog {
    id: root

    /**
     * @brief The current room that a parent is being selected for.
     */
    required property NeoChatRoom room

    title: i18nc("@title", "Select new official parent")
    showCloseButton: false
    standardButtons: QQC2.Dialog.Cancel || QQC2.Dialog.Ok

    width: Math.min(QQC2.ApplicationWindow.window.width, Platform.Units.gridUnit * 24)
    leftPadding: 0
    rightPadding: 0
    topPadding: 0
    bottomPadding: 0

    onAccepted: root.room.addParent(chosenRoomDelegate.roomId, makeCanonicalCheck.checked, existingOfficialCheck.checked);

    contentItem: Forms.FormGroup {
        background: null
        Forms.FormAction {
            visible: !chosenRoomDelegate.visible
            action: QQC2.Action {
                text: i18nc("@action:button", "Pick room")
                onTriggered: {
                    let dialog = root.QQC2.ApplicationWindow.window.pageStack.pushDialogLayer(Qt.createComponent('org.kde.neochat', 'ExploreRoomsPage'), {
                        connection: root.room.connection,
                        showOnlySpaces: true,
                        showOnlySpacesButton: false
                    }, {
                        title: i18nc("@title", "Choose Parent Space")
                    });
                    dialog.roomSelected.connect((roomId, displayName, avatarUrl, alias, topic, memberCount, isJoined) => {
                        chosenRoomDelegate.roomId = roomId;
                        chosenRoomDelegate.displayName = displayName;
                        chosenRoomDelegate.avatarUrl = avatarUrl;
                        chosenRoomDelegate.alias = alias;
                        chosenRoomDelegate.topic = topic;
                        chosenRoomDelegate.memberCount = memberCount;
                        chosenRoomDelegate.isJoined = isJoined;
                        chosenRoomDelegate.visible = true;
                    });
                }
            }
        }
        Forms.FormEntry{
            id: chosenRoomDelegate
            property string roomId
            property string displayName
            property url avatarUrl
            property string alias
            property string topic
            property int memberCount
            property bool isJoined

            visible: false
            clickEnabled: true
            leadingItems: Components.Avatar {
                Layout.preferredWidth: Platform.Units.gridUnit * 2
                Layout.preferredHeight: Platform.Units.gridUnit * 2

                source: chosenRoomDelegate.avatarUrl
                name: chosenRoomDelegate.displayName
            }
            contentItem: ColumnLayout {
                Layout.fillWidth: true
                RowLayout {
                    Layout.fillWidth: true
                    KControls.Heading {
                        Layout.fillWidth: true
                        level: 4
                        text: chosenRoomDelegate.displayName
                        font.bold: true
                        textFormat: Text.PlainText
                        elide: Text.ElideRight
                        wrapMode: Text.NoWrap
                    }
                    QQC2.Label {
                        visible: chosenRoomDelegate.isJoined
                        text: i18n("Joined")
                        color: Platform.Theme.linkColor
                    }
                }
                QQC2.Label {
                    Layout.fillWidth: true
                    visible: text
                    text: chosenRoomDelegate.topic ? chosenRoomDelegate.topic.replace(/(\r\n\t|\n|\r\t)/gm, " ") : ""
                    textFormat: Text.PlainText
                    elide: Text.ElideRight
                    wrapMode: Text.NoWrap
                }
                RowLayout {
                    Layout.fillWidth: true
                    Primitives.Icon {
                        source: "user"
                        color: Platform.Theme.disabledTextColor
                        implicitHeight: Platform.Units.iconSizes.small
                        implicitWidth: Platform.Units.iconSizes.small
                    }
                    QQC2.Label {
                        text: chosenRoomDelegate.memberCount + " " + (chosenRoomDelegate.alias ?? chosenRoomDelegate.roomId)
                        color: Platform.Theme.disabledTextColor
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }
                }
            }
            onClicked: {
                let dialog = (root.KLayouts.PageStack.pageStack as KControls.PageRow).pushDialogLayer(Qt.createComponent('org.kde.neochat', 'ExploreRoomsPage'), {
                    connection: root.room.connection,
                    showOnlySpaces: true,
                    showOnlySpacesButton: false
                }, {});
                dialog.roomSelected.connect((roomId, displayName, avatarUrl, alias, topic, memberCount, isJoined) => {
                    chosenRoomDelegate.roomId = roomId;
                    chosenRoomDelegate.displayName = displayName;
                    chosenRoomDelegate.avatarUrl = avatarUrl;
                    chosenRoomDelegate.alias = alias;
                    chosenRoomDelegate.topic = topic;
                    chosenRoomDelegate.memberCount = memberCount;
                    chosenRoomDelegate.isJoined = isJoined;
                    chosenRoomDelegate.visible = true;
                });
            }
        }
        Forms.FormEntry {
            id: existingOfficialCheckEntry
            property NeoChatRoom space: root.room.connection.room(chosenRoomDelegate.roomId)
            enabled: chosenRoomDelegate.visible && space && space.canSendState("m.space.child")
            contentItem: QQC2.CheckBox {
                id: existingOfficialCheck
                text: i18n("Set this room as a child of the space %1", existingOfficialCheckEntry.space?.displayName ?? "")
                checked: existingOfficialCheckEntry.enabled
            }
        }
        Forms.FormEntry {
            visible: chosenRoomDelegate.visible && !root.room.canModifyParent(chosenRoomDelegate.roomId)
            contentItem: QQC2.Label {
                text: existingOfficialCheckEntry.space ? (existingOfficialCheckEntry.space.isSpace ? i18n("You do not have a high enough privilege level in the parent to set this state") : i18n("The selected room is not a space")) : i18n("You do not have the privileges to complete this action")
                color: Platform.Theme.negativeTextColor
            }
        }
        Forms.FormEntry {
            id: makeCanonicalCheckEntry
            enabled: chosenRoomDelegate.visible
            contentItem: QQC2.CheckBox {
                id: makeCanonicalCheck
                text: i18n("Make this space the canonical parent")
                checked: makeCanonicalCheckEntry.enabled
            }
        }
    }
}
