// SPDX-FileCopyrightText: 2019 Black Hat <bhat@encom.eu.org>
// SPDX-FileCopyrightText: 2020 Carl Schwan <carl@carlschwan.eu>
// SPDX-License-Identifier: GPL-3.0-only

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts

import org.kde.kirigami as Kirigami
import org.kde.kirigamiaddons.components as KirigamiComponents
import org.kde.prison

import org.kde.neochat
import org.kde.ki18n

Kirigami.Dialog {
    id: root

    // This dialog is sometimes used outside the context of a room, e.g., when scanning a user's QR code.
    // Make sure that code is prepared to deal with this property being null
    property NeoChatRoom room
    property var user
    // Used for the "View Main Profile" feature so you can toggle back to the room profile.
    property NeoChatRoom oldRoom

    property NeoChatConnection connection

    property CommonRoomsModel model: CommonRoomsModel {
        connection: root.connection
        userId: root.user.id
    }

    property LimiterModel limiterModel: LimiterModel {
        maximumCount: 5
        sourceModel: root.model
    }

    readonly property ProfileFieldsHelper profileFieldsHelper: ProfileFieldsHelper {
        connection: root.connection
        userId: root.user.id
    }

    readonly property bool isSelf: root.user.id === root.connection.localUserId
    readonly property bool hasMutualRooms: root.model.count > 0
    readonly property bool isRoomProfile: root.room
    readonly property string shareUrl: "https://matrix.to/#/" + root.user.id
    readonly property string displayName: root.room ? root.room.member(root.user.id).displayName : root.user.displayName

    leftPadding: Kirigami.Units.largeSpacing * 2
    rightPadding: Kirigami.Units.largeSpacing * 2
    topPadding: Kirigami.Units.largeSpacing * 2
    bottomPadding: Kirigami.Units.largeSpacing * 2

    standardButtons: Kirigami.Dialog.NoButton

    width: Math.min(QQC2.ApplicationWindow.window.width, Kirigami.Units.gridUnit * 24)
    title: KI18n.i18nc("@title:menu Account details dialog", "Account Details")

    header: null

    contentItem: ColumnLayout {
        spacing: 0

        RowLayout {
            id: detailRow

            spacing: Kirigami.Units.largeSpacing

            Layout.fillWidth: true

            KirigamiComponents.Avatar {
                id: avatar

                Layout.preferredWidth: Kirigami.Units.iconSizes.large
                Layout.preferredHeight: Kirigami.Units.iconSizes.large

                name: root.displayName
                source: {
                    if (root.room) {
                        return root.room.member(root.user.id).avatarUrl;
                    } else if(root.user.avatarUrl.toString() !== '') {
                        return root.connection.makeMediaUrl(root.user.avatarUrl);
                    }
                    return "";
                }
                color: root.room ? root.room.member(root.user.id).color : QmlUtils.getUserColor(root.user.hueF)
            }

            ColumnLayout {
                spacing: 0

                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter

                Kirigami.Heading {
                    clip: true // Intentional to limit insane Unicode in display names

                    elide: Text.ElideRight
                    wrapMode: Text.NoWrap
                    text: root.displayName
                    textFormat: Text.PlainText

                    Layout.fillWidth: true
                }

                Kirigami.SelectableLabel {
                    textFormat: TextEdit.PlainText
                    text: idLabelTextMetrics.elidedText
                    color: Kirigami.Theme.disabledTextColor
                    font: Kirigami.Theme.smallFont

                    Layout.fillWidth: true

                    TextMetrics {
                        id: idLabelTextMetrics
                        text: root.user.id
                        elide: Qt.ElideRight
                        elideWidth: root.availableWidth - avatar.width - detailRow.spacing * 2 - detailRow.Layout.leftMargin - detailRow.Layout.rightMargin
                    }
                }
            }

            QQC2.AbstractButton {
                contentItem: Barcode {
                    barcodeType: Barcode.QRCode
                    content: root.shareUrl
                }

                onClicked: {
                    const map = Qt.createComponent('org.kde.neochat', 'QrCodeMaximizeComponent').createObject(QQC2.Overlay.overlay, {
                        text: root.shareUrl,
                        title: root.displayName,
                        subtitle: root.user.id,
                        avatarColor: root.room?.member(root.user.id).color ?? null,
                        avatarSource: avatar.source,
                    }) as QrCodeMaximizeComponent;
                    root.close();
                    map.open();
                }

                Layout.preferredWidth: Kirigami.Units.iconSizes.large
                Layout.preferredHeight: Kirigami.Units.iconSizes.large
                Layout.rightMargin: Kirigami.Units.largeSpacing

                QQC2.ToolTip.visible: hovered
                QQC2.ToolTip.text: root.shareUrl
                QQC2.ToolTip.delay: Kirigami.Units.toolTipDelay
            }
        }

        Kirigami.ActionToolBar {
            Layout.topMargin: Kirigami.Units.largeSpacing

            actions: [
                Kirigami.Action {
                    text: root.connection.directChatExists(root.user) ? KI18n.i18nc("@action:intoolbar Open existing direct message", "Open Chat") : KI18n.i18nc("@action:intoolbar Message this user directly", "Start Chat")
                    icon.name: "document-send-symbolic"
                    visible: !root.isSelf

                    onTriggered: {
                        root.close();
                        root.connection.requestDirectChat(root.user.id);
                    }
                },
                Kirigami.Action {
                    text: KI18n.i18nc("@action:intoolbar Edit This Account", "Edit")
                    icon.name: "document-edit"
                    visible: root.isSelf

                    onTriggered: NeoChatSettingsView.openWithInitialProperties("accounts", {initialAccount: root.connection});
                },
                Kirigami.Action {
                    icon.name: "im-invisible-user-symbolic"
                    text: root.connection.isIgnored(root.user.id) ? KI18n.i18nc("@action:intoolbar Unignore or 'unblock' this user", "Unignore") : KI18n.i18nc("@action:intoolbar Ignore or 'block' this user", "Ignore")
                    visible: !root.isSelf

                    onTriggered: {
                        root.close();
                        root.connection.isIgnored(root.user.id) ? root.connection.removeFromIgnoredUsers(root.user.id) : root.connection.addToIgnoredUsers(root.user.id);
                    }
                },
                Kirigami.Action {
                    text: KI18n.i18nc("@action:intoolbar Copy shareable link for this user", "Copy Link")
                    icon.name: "username-copy-symbolic"

                    onTriggered: Clipboard.saveText(root.shareUrl)
                },
                Kirigami.Action {
                    text: KI18n.i18nc("@action:intoolbar Search for this user's messages.", "Search Messages…")
                    icon.name: "search-symbolic"
                    visible: root.room // TODO: re-enable once we support searching through all rooms at once

                    onTriggered: {
                        ((root.QQC2.ApplicationWindow.window as Kirigami.ApplicationWindow).pageStack as Kirigami.PageRow).pushDialogLayer(Qt.createComponent('org.kde.neochat', 'RoomSearchPage'), {
                        room: root.room,
                        senderId: root.user.id
                    }, {
                        title: KI18n.i18nc("@action:title", "Search")
                    });
                        root.close();
                    }
                },
                Kirigami.Action {
                    text: KI18n.i18nc("@action:button 'Report' as in 'Report this user to the administrators'", "Report…")
                    icon.name: "dialog-warning-symbolic"
                    visible: root.connection.supportsMatrixSpecVersion("v1.13")

                    onTriggered: {
                        let dialog = ((root.QQC2.ApplicationWindow.window as Kirigami.ApplicationWindow).pageStack as Kirigami.PageRow).pushDialogLayer(Qt.createComponent('org.kde.neochat', 'ReasonDialog'), {
                        title: KI18n.i18nc("@title:dialog", "Report User"),
                        placeholder: KI18n.i18nc("@info:placeholder", "Optionally give a reason for reporting this user"),
                        icon: "dialog-warning-symbolic",
                        actionText: KI18n.i18nc("@action:button 'Report' as in 'Report this user to the administrators'", "Report"),
                        reporting: true,
                        connection: root.connection,
                    }, {
                        title: KI18n.i18nc("@title", "Report User"),
                        width: Kirigami.Units.gridUnit * 25
                    }) as ReasonDialog;
                        dialog.accepted.connect(reason => {
                            root.connection.reportUser(root.user.id, reason);
                        });
                    }
                },
                Kirigami.Action {
                    visible: root.room

                    text: KI18n.i18nc("@action:button", "View Main Profile")
                    icon.name: "user-properties-symbolic"
                    onTriggered: {
                        root.oldRoom = root.room;
                        root.room = null;
                    }
                },
                Kirigami.Action {
                    visible: !root.room && root.oldRoom

                    text: KI18n.i18nc("@action:button", "View Room Profile")
                    icon.name: "user-properties-symbolic"
                    onTriggered: {
                        root.room = root.oldRoom;
                        root.oldRoom = null;
                    }
                }
            ]
        }

        Kirigami.Heading {
            text: KI18n.i18nc("@title Moderation actions for this user", "Moderation")
            level: 2
            visible: root.isRoomProfile && moderationToolbar.actions.filter(function (it) { return it.visible; }).length > 0

            Layout.topMargin: Kirigami.Units.largeSpacing
        }

        Kirigami.ActionToolBar {
            id: moderationToolbar

            flat: false
            visible: root.isRoomProfile

            Layout.fillWidth: true
            Layout.topMargin: Kirigami.Units.smallSpacing

            actions: [
                Kirigami.Action {
                    visible: {
                        if (root.room) {
                            return !root.isSelf && root.room.canSendState("kick") && root.room.containsUser(root.user.id) && root.room.memberEffectivePowerLevel(root.user.id) < root.room.memberEffectivePowerLevel(root.connection.localUserId);
                        }
                        return false;
                    }

                    text: KI18n.i18nc("@action:button Kick the user from the room", "Kick…")
                    icon.name: "im-kick-user"
                    onTriggered: {
                        let dialog = (root.QQC2.ApplicationWindow.window as Kirigami.ApplicationWindow).pageStack.pushDialogLayer(Qt.createComponent('org.kde.neochat', 'ReasonDialog'), {
                            title: KI18n.i18nc("@title:dialog", "Kick User"),
                            placeholder: KI18n.i18nc("@info:placeholder", "Optionally give a reason for kicking this user"),
                            actionText: KI18n.i18nc("@action:button 'Kick' as in 'Kick this user from the room'", "Kick"),
                            icon: "im-kick-user",
                            reporting: false,
                            connection: root.connection,
                        }, {
                            title: KI18n.i18nc("@title:dialog", "Kick User"),
                            width: Kirigami.Units.gridUnit * 25
                        });
                        dialog.accepted.connect(reason => {
                            root.room.kickMember(root.user.id, reason);
                        });
                        root.close();
                    }
                },
                Kirigami.Action {
                    visible: {
                        if (root.room) {
                            return !root.isSelf && root.room.canSendState("ban") && !root.room.isUserBanned(root.user.id) && root.room.memberEffectivePowerLevel(root.user.id) < root.room.memberEffectivePowerLevel(root.connection.localUserId);
                        }
                        return false;
                    }

                    text: KI18n.i18nc("@action:button Ban this user from the room", "Ban…")
                    icon.name: "im-ban-user"
                    icon.color: Kirigami.Theme.negativeTextColor
                    onTriggered: {
                        let dialog = (root.QQC2.ApplicationWindow.window as Kirigami.ApplicationWindow).pageStack.pushDialogLayer(Qt.createComponent('org.kde.neochat', 'ReasonDialog'), {
                            title: KI18n.i18nc("@title:dialog", "Ban User"),
                            placeholder: KI18n.i18nc("@info:placeholder", "Optionally give a reason for banning this user"),
                            actionText: KI18n.i18nc("@action:button 'Ban' as in 'Ban this user'", "Ban"),
                            icon: "im-ban-user",
                            reporting: false,
                            connection: root.connection,
                        }, {
                            title: KI18n.i18nc("@title:dialog", "Ban User"),
                            width: Kirigami.Units.gridUnit * 25
                        });
                        dialog.accepted.connect(reason => {
                            root.room.ban(root.user.id, reason);
                        });
                        root.close();
                    }
                },
                Kirigami.Action {
                    visible: {
                        if (root.room) {
                            return !root.isSelf && root.room.canSendState("ban") && root.room.isUserBanned(root.user.id);
                        }
                        return false;
                    }

                    text: KI18n.i18nc("@action:button Unban the user from this room", "Unban")
                    icon.name: "im-irc"
                    icon.color: Kirigami.Theme.negativeTextColor
                    onTriggered: {
                        root.room.unban(root.user.id);
                        root.close();
                    }
                },
                Kirigami.Action {
                    visible: (root.user.id === root.connection.localUserId || (root.room?.canSendState("redact") ?? false))

                    text: KI18n.i18nc("@action:button Remove messages from the user in this room", "Remove Messages…")
                    icon.name: "delete"
                    icon.color: Kirigami.Theme.negativeTextColor
                    onTriggered: {
                        let dialog = ((root.QQC2.ApplicationWindow.window as Kirigami.ApplicationWindow).pageStack as Kirigami.PageRow).pushDialogLayer(Qt.createComponent('org.kde.neochat', 'ReasonDialog'), {
                            title: KI18n.i18nc("@title:dialog", "Remove Messages"),
                            placeholder: KI18n.i18nc("@info:placeholder", "Optionally give a reason for removing this user's recent messages"),
                            actionText: KI18n.i18nc("@action:button 'Remove' as in 'Remove these messages'", "Remove"),
                            icon: "delete",
                            reporting: false,
                            connection: root.connection,
                        }, {
                            title: KI18n.i18nc("@title", "Remove Messages"),
                            width: Kirigami.Units.gridUnit * 25
                        });
                        dialog.accepted.connect(reason => {
                            root.room.deleteMessagesByUser(root.user.id, reason);
                        });
                        root.close();
                    }
                }
            ]
        }

        Kirigami.Heading {
            text: KI18n.i18nc("@title Role such as 'Admin' or 'Moderator' for this user", "Power Level")
            level: 2
            visible: root.isRoomProfile

            Layout.topMargin: Kirigami.Units.largeSpacing
        }

        RowLayout {
            spacing: Kirigami.Units.smallSpacing
            visible: root.isRoomProfile

            Layout.topMargin: Kirigami.Units.smallSpacing

            QQC2.Label {
                text: root.room ? QmlUtils.nameForPowerLevelValue(root.room.memberEffectivePowerLevel(root.user.id)) : ""
            }

            QQC2.Button {
                visible: {
                    if (root.room) {
                        return root.room.canSendState("m.room.power_levels") && !(root.room.roomCreatorHasUltimatePowerLevel() && root.room.isCreator(root.user.id));
                    }
                    return false;
                }
                text: KI18n.i18nc("@action:button Set the power level (such as 'Admin') for this user", "Set Power Level")
                icon.name: "document-edit-symbolic"
                display: QQC2.AbstractButton.IconOnly

                QQC2.ToolTip.visible: hovered
                QQC2.ToolTip.text: text
                QQC2.ToolTip.delay: Kirigami.Units.toolTipDelay

                onClicked: {
                    (powerLevelDialog.createObject(this, {
                        room: root.room,
                        userId: root.user.id,
                        powerLevel: root.room.memberEffectivePowerLevel(root.user.id)
                    }) as PowerLevelDialog).open();
                    root.close();
                }

                Component {
                    id: powerLevelDialog
                    PowerLevelDialog {
                        id: powerLevelDialog
                    }
                }
            }
        }

        Kirigami.Heading {
            text: KI18n.i18nc("@title The user's timezone", "Timezone")
            level: 2
            visible: root.connection.supportsProfileFields ? root.profileFieldsHelper.loading || root.profileFieldsHelper.localTime.length > 0 : false

            Layout.topMargin: Kirigami.Units.largeSpacing
        }

        RowLayout {
            spacing: Kirigami.Units.smallSpacing
            visible: root.connection.supportsProfileFields

            Layout.topMargin: Kirigami.Units.smallSpacing

            QQC2.BusyIndicator {
                visible: root.profileFieldsHelper.loading
            }

            QQC2.Label {
                id: timezoneChip
                visible: !root.profileFieldsHelper.loading && root.profileFieldsHelper.localTime.length > 0
                text: root.profileFieldsHelper.localTime
            }
        }

        Kirigami.Heading {
            text: KI18n.i18nc("@title The set of common rooms between your current user and the one shown", "Mutual Rooms")
            level: 2
            visible: !root.isSelf && root.connection.canCheckMutualRooms

            Layout.topMargin: Kirigami.Units.largeSpacing
        }

        RowLayout {
            spacing: Kirigami.Units.smallSpacing
            visible: !root.isSelf && root.connection.canCheckMutualRooms

            Layout.topMargin: Kirigami.Units.smallSpacing

            QQC2.BusyIndicator {
                visible: roomRepeater.count === 0 && root.model.loading

                Layout.preferredWidth: Kirigami.Units.iconSizes.medium
                Layout.preferredHeight: Kirigami.Units.iconSizes.medium
            }

            QQC2.Label {
                visible: roomRepeater.count === 0 && !root.model.loading
                text: KI18n.i18nc("@info:label", "No rooms in common")
                verticalAlignment: Text.AlignVCenter

                Layout.preferredHeight: Kirigami.Units.iconSizes.medium
                Layout.fillHeight: true
            }

            Repeater {
                id: roomRepeater

                model: root.limiterModel

                delegate: KirigamiComponents.AvatarButton {
                    required property string roomName
                    required property string roomAvatar
                    required property string roomId

                    Layout.preferredWidth: Kirigami.Units.iconSizes.medium
                    Layout.preferredHeight: Kirigami.Units.iconSizes.medium

                    name: roomName
                    source: roomAvatar

                    onClicked: {
                        root.close();
                        RoomManager.resolveResource(roomId);
                    }

                    QQC2.ToolTip.visible: hovered
                    QQC2.ToolTip.text: name
                    QQC2.ToolTip.delay: Kirigami.Units.toolTipDelay
                }
            }

            QQC2.Label {
                text: KI18n.i18ncp("@info:label And '%1' more rooms you have in common with this user, but are not shown", "and 1 more…", "and %1 more…", root.limiterModel.extraCount)
                visible: root.limiterModel.extraCount > 0
                color: Kirigami.Theme.disabledTextColor
            }
        }

        Kirigami.Heading {
            text: KI18n.i18nc("@title Private note for this user", "Private Note")
            level: 2

            Layout.topMargin: Kirigami.Units.largeSpacing
        }

        QQC2.TextArea {
            id: noteText

            text: root.connection.noteForUser(root.user.id)
            textFormat: TextEdit.PlainText
            wrapMode: TextEdit.Wrap
            placeholderText: KI18n.i18nc("@info:placeholder", "Only visible to you")

            onTextEdited: editTimer.restart()

            Layout.fillWidth: true
            Layout.topMargin: Kirigami.Units.smallSpacing

            // Prevent unnecessary edits by waiting 1 second
            Timer {
                id: editTimer

                interval: 1000
                onTriggered: root.connection.setNoteForUser(root.user.id, noteText.text)
            }
        }
    }
}
