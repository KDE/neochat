// SPDX-FileCopyrightText: 2023 Tobias Fella <tobias.fella@kde.org>
// SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-or-later OR LicenseRef-KDE-Accepted-GPL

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

import org.kde.neochat.libneochat

KDialogs.Dialog {
    id: root

    property string parentId

    required property NeoChatConnection connection

    signal addChild(string childId, bool setChildParent, bool canonical)
    signal newChild(string childName)

    title: i18nc("@title", "Select Existing Room")
    width: Math.min(QQC2.ApplicationWindow.window.width, Platform.Units.gridUnit * 24)
    standardButtons: KDialogs.Dialog.Ok | KDialogs.Dialog.Cancel

    onAccepted: root.addChild(chosenRoomDelegate.roomId, existingOfficialCheck.checked, makeCanonicalCheck.checked);

    Component.onCompleted: pickRoomDelegate.forceActiveFocus()

    contentItem: Forms.FormGroup {
        background: null
        Forms.FormAction {
            id: pickRoomDelegate
            visible: !chosenRoomDelegate.visible
            action: QQC2.Action {
                text: i18nc("@action:button", "Pick Room")
                onTriggered: {
                    let dialog = (root.KLayouts.PageStack.pageStack as KControls.PageRow).pushDialogLayer(Qt.createComponent('org.kde.neochat.libneochat', 'ExploreRoomsPage'), {
                        connection: root.connection
                    }, {
                        title: i18nc("@title Explore public rooms and spaces", "Explore")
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
                implicitWidth: Platform.Units.gridUnit * 2
                implicitHeight: Platform.Units.gridUnit * 2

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
                    connection: root.connection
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
        Forms.FormSeparator {}
        Forms.FormEntry {
            id: existingOfficialCheckEntry
            visible: root.parentId.length > 0
            enabled: {
                if (chosenRoomDelegate.visible) {
                    let room = root.connection.room(chosenRoomDelegate.roomId) as NeoChatRoom;
                    if (room) {
                        if (room.canSendState("m.space.parent")) {
                            return true;
                        }
                    }
                }
                return false;
            }
            subtitle: enabled ? i18nc("@info:description", "You have the required privilege level in the child to set this state") : i18n("You do not have a high enough privilege level in the child to set this state")
            contentItem: QQC2.CheckDelegate {
                id: existingOfficialCheck
                Layout.fillWidth: true
                text: i18nc("@option:check As in make the space from which this dialog was created an official parent.", "Make this parent official")
                checked: existingOfficialCheckEntry.enabled
            }
        }
        Forms.FormSeparator {}
        Forms.FormEntry {
            id: makeCanonicalCheckEntry
            enabled: existingOfficialCheck.enabled
            subtitle: i18nc("@info:description", "The canonical parent is the default one if a room has multiple parent spaces.")
            contentItem: QQC2.CheckDelegate {
                id: makeCanonicalCheck
                Layout.fillWidth: true
                text: i18nc("@option:check The canonical parent is the default one if a room has multiple parent spaces.", "Make this space the canonical parent")
                checked: makeCanonicalCheckEntry.enabled
            }
        }
    }
}
