// SPDX-FileCopyrightText: 2022 James Graham <james.h.graham@protonmail.com>
// SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import QtQuick.Window

import org.kde.kirigami.platform as Platform
import org.kde.kirigami.primitives as Primitives
import org.kde.kirigami.controls as KirigamiControls
import org.kde.kirigami.layouts as KirigamiLayouts
import org.kde.kirigami.forms as Forms

import org.kde.neochat

Forms.Form {
    id: root

    required property NeoChatRoom room
    required property NeoChatConnection connection

    Forms.FormGroup {
        title: i18nc("@title", "Choose Room")
        Forms.FormAction {
            subtitle: i18nc("@info", "Click to choose a room")
            action: QQC2.Action {
                text: root.room?.displayNameForHtml ?? i18nc("@info", "No room selected")
                onTriggered: {
                    let dialog = (root.KirigamiLayouts.PageStack.pageStack as KirigamiControls.PageRow).pushDialogLayer(Qt.createComponent('org.kde.neochat', 'ChooseRoomDialog'), {
                        connection: root.connection,
                    }, {
                        title: i18nc("@title:dialog", "Choose Room"),
                                                                                                                        width: Platform.Units.gridUnit * 24
                    });
                    dialog.chosen.connect(ids => root.room = root.connection.room(ids[0]))
                }
            }
        }
        Forms.FormSeparator {
            visible: root.room
        }
        Forms.FormEntry {
            visible: root.room
            contentItem: QQC2.Label {
                Layout.fillWidth: true
                text: i18n("Room Id: %1", root.room?.id ?? "")
                horizontalAlignment: QQC2.Label.AlignLeft
            }
        }
        Forms.FormSeparator {}
        Forms.FormEntry {
            visible: root.room && Controller.libquotientMinorVersion >= 10
            contentItem: QQC2.CheckBox {
                text: i18nc("@option:check Toggle for whether this room is considered a direct chat or not", "Direct Chat")
                checked: root.room?.isDirectChat() ?? false
                enabled: (root.room?.totalMemberCount ?? 0) === 2
                onCheckedChanged: {
                    if (checked) {
                        root.room.markAsDirectChat();
                    } else {
                        root.connection.removeFromDirectChats(root.room.id);
                    }
                }
            }
        }
    }
    Forms.FormGroup {
        visible: roomAccountData.count > 0
        title: i18n("Room Account Data")
        Repeater {
            id: roomAccountData
            model: root.room?.accountDataEventTypes ?? 0
            delegate: Forms.FormAction {
                id: accountDelegate
                required property string modelData
                action: QQC2.Action {
                    text: accountDelegate.modelData
                    onTriggered: (root.KirigamiLayouts.PageStack.pageStack as KirigamiControls.PageRow).pushDialogLayer(Qt.createComponent('org.kde.neochat', 'MessageSourceSheet'), {
                        sourceText: root.room.roomAcountDataJson(accountDelegate.modelData)
                    }, {
                        title: i18n("Event Source"),
                        width: Platform.Units.gridUnit * 25
                    })
                }
            }
        }
    }
    Forms.FormGroup {
        visible: roomState.count > 0
        title: i18n("Room State")
        Repeater {
            id: roomState
            model: StateModel {
                id: stateModel
                room: root.room
            }
            delegate: Forms.FormAction {
                id: stateDelegate
                required property string type
                required property int eventCount
                required property string stateKey
                subtitle: i18ncp("'Event' being some JSON data, not something physically happening.", "%1 event of this type", "%1 events of this type", eventCount)
                action: QQC2.Action {
                    text: stateDelegate.type
                    onTriggered: {
                        if (stateDelegate.eventCount === 1) {
                            root.openEventSource(stateDelegate.type, stateDelegate.stateKey);
                        } else {
                            (root.KirigamiLayouts.PageStack.pageStack as KirigamiControls.PageRow).pushDialogLayer(Qt.createComponent('org.kde.neochat.devtools', 'StateKeys'), {
                                room: root.room,
                                eventType: stateDelegate.type
                            }, {
                                title: i18nc("'Event' being some JSON data, not something physically happening.", "Event Information")
                            });
                        }
                    }
                }
            }
        }
    }

    function openEventSource(type: string, stateKey: string): void {
        onClicked: (root.KirigamiLayouts.PageStack.pageStack as KirigamiControls.PageRow).pushDialogLayer(Qt.createComponent('org.kde.neochat', 'MessageSourceSheet'), {
            model: stateModel,
            allowEdit: true,
            room: root.room,
            type: type,
            stateKey: stateKey,
        }, {
            title: i18n("Event Source"),
            width: Platform.Units.gridUnit * 25
        });
    }
}
