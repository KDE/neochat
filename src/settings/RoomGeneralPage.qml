// SPDX-FileCopyrightText: 2019-2020 Black Hat <bhat@encom.eu.org>
// SPDX-FileCopyrightText: 2021 Carl Schwan <carl@carlschwan.eu>
// SPDX-License-Identifier: GPL-3.0-only

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import QtQuick.Window

import org.kde.kirigami.platform as Platform
import org.kde.kirigami.controls as KControls
import org.kde.kirigami.forms as Forms
import org.kde.kirigamiaddons.labs.components as KirigamiComponents

import org.kde.neochat

KControls.ScrollablePage {
    id: root

    property NeoChatRoom room
    required property NeoChatConnection connection

    title: i18nc("@title", "General")

    Forms.Form {
        Forms.FormGroup {
            background: null
            KirigamiComponents.Avatar {
                id: avatar
                Layout.alignment: Qt.AlignHCenter
                name: root.room.name
                source: root.room.avatarMediaUrl
                implicitWidth: Platform.Units.iconSizes.enormous
                implicitHeight: Platform.Units.iconSizes.enormous

                QQC2.Button {
                    enabled: root.room.canSendState("m.room.avatar")
                    visible: enabled
                    icon.name: "cloud-upload"
                    text: i18nc("@action:button", "Update avatar")
                    display: QQC2.AbstractButton.IconOnly

                    onClicked: {
                        const fileDialog = openFileDialog.createObject(QQC2.Overlay.overlay) as OpenFileDialog;
                        fileDialog.chosen.connect(function (path) {
                            if (!path) {
                                return;
                            }
                            root.room.changeAvatar(path);
                        });
                        fileDialog.open();
                    }

                    anchors {
                        bottom: parent.bottom
                        right: parent.right
                    }

                    QQC2.ToolTip.text: text
                    QQC2.ToolTip.visible: hovered
                    QQC2.ToolTip.delay: Platform.Units.toolTipDelay
                }
            }
        }
        Forms.FormGroup {
            Forms.FormEntry {
                title: i18nc("@label:textbox Room name", "Name:")
                fullWidth: true
                clickEnabled: root.room.canSendState("m.room.name")
                contentItem: QQC2.TextField {
                    id: roomNameField
                    Layout.fillWidth: true
                    text: root.room.name
                    readOnly: !root.room.canSendState("m.room.name")
                }
            }
            Forms.FormSeparator {}
            Forms.FormEntry {
                title: i18nc("@label:textobx Room topic", "Topic:")
                fullWidth: true
                clickEnabled: root.room.canSendState("m.room.name")
                contentItem: QQC2.TextField {
                    id: roomTopicField
                    Layout.fillWidth: true
                    text: root.room.topic
                    wrapMode: Text.Wrap
                    readOnly: !root.room.canSendState("m.room.topic")
                }
            }
            Forms.FormSeparator {}
            Forms.FormAction {
                visible: !roomNameField.readOnly || !roomTopicField.readOnly
                action: QQC2.Action {
                    text: i18nc("@action:button", "Save")
                    icon.name: "document-save-symbolic"
                    onTriggered: {
                        if (root.room.name != roomNameField.text) {
                            root.room.setName(roomNameField.text);
                        }
                        if (root.room.topic != roomTopicField.text) {
                            root.room.setTopic(roomTopicField.text);
                        }
                    }
                }
            }
        }
        Forms.FormGroup {
            title: i18nc("@title", "Aliases")
            Forms.FormEntry {
                visible: root.room.aliases.length <= 0
                contentItem: QQC2.Label {
                    text: i18nc("@info", "No canonical alias set")
                }
            }
            Repeater {
                id: altAliasRepeater
                model: root.room.aliases.slice().reverse()
                delegate: Forms.FormEntry {
                    id: altAliasDelegate
                    required property string modelData

                    subtitle: root.room.canonicalAlias.length > 0 && modelData === root.room.canonicalAlias ? "Canonical alias" : ""
                    contentItem: QQC2.Label {
                        text: altAliasDelegate.modelData
                        textFormat: Text.PlainText
                    }
                    trailingItems: RowLayout {
                        QQC2.ToolButton {
                            id: setCanonicalAliasButton
                            visible: altAliasDelegate.modelData !== root.room.canonicalAlias && root.room.canSendState("m.room.canonical_alias")
                            text: i18nc("@action:button", "Make this alias the room's canonical alias")
                            icon.name: "checkmark"
                            display: QQC2.AbstractButton.IconOnly

                            onClicked: root.room.setCanonicalAlias(altAliasDelegate.modelData)

                            QQC2.ToolTip.text: text
                            QQC2.ToolTip.delay: Platform.Units.toolTipDelay
                            QQC2.ToolTip.visible: hovered
                        }
                        QQC2.ToolButton {
                            id: deleteButton
                            visible: root.room.canSendState("m.room.canonical_alias")
                            text: i18nc("@action:button", "Delete alias")
                            icon.name: "edit-delete-remove"
                            display: QQC2.AbstractButton.IconOnly

                            onClicked: root.room.unmapAlias(altAliasDelegate.modelData)

                            QQC2.ToolTip.text: text
                            QQC2.ToolTip.delay: Platform.Units.toolTipDelay
                            QQC2.ToolTip.visible: hovered
                        }
                    }
                }
            }
            Forms.FormEntry {
                visible: root.room.canSendState("m.room.canonical_alias")
                contentItem: KControls.ActionTextField {
                    id: aliasAddField
                    Layout.fillWidth: true
                    placeholderText: i18nc("The new alias (room address) to be added to a room", "#new_alias:server.org")
                    rightActions: KControls.Action {
                        icon.name: "edit-clear"
                        visible: aliasAddField.text.length > 0
                        onTriggered: {
                            aliasAddField.text = "";
                        }
                    }
                    onAccepted: {
                        root.room.mapAlias(aliasAddField.text);
                    }
                }
                trailingItems: QQC2.Button {
                    text: i18nc("@action:button", "Add new alias")
                    Accessible.name: text
                    icon.name: "list-add"
                    display: QQC2.AbstractButton.IconOnly
                    enabled: aliasAddField.text.length > 0

                    onClicked: root.room.mapAlias(aliasAddField.text)

                    QQC2.ToolTip.text: text
                    QQC2.ToolTip.delay: Platform.Units.toolTipDelay
                    QQC2.ToolTip.visible: hovered
                }
            }
        }
        Forms.FormGroup {
            title: i18nc("@title", "Link Previews")
            Forms.FormEntry {
                visible: !NeoChatConfig.showLinkPreview
                contentItem: KControls.InlineMessage {
                    Layout.fillWidth: true
                    text: i18nc("As in the user has switched off showing previews of hyperlinks in timeline messages", "Link previews are disabled globally in Appearance settings")
                    type: KControls.MessageType.Information
                    actions: QQC2.Action {
                        icon.name: "checkmark-symbolic"
                        text: i18nc("@action:button Enable link previews globally", "Enable")
                        onTriggered: {
                            NeoChatConfig.showLinkPreview = true;
                            NeoChatConfig.save();
                        }
                    }
                }
            }
            Forms.FormEntry {
                visible: NeoChatConfig.showLinkPreview
                subtitle: root.room.defaultUrlPreviewState ? i18nc("@info", "Link previews were enabled by default by the room admins.") : i18nc("@info", "Link previews were disabled by default by the room admins.")
                contentItem: QQC2.CheckBox {
                    text: i18nc("@label:checkbox", "Enable link previews for this room")
                    checkable: true
                    checked: root.room.urlPreviewEnabled
                    onToggled: root.room.urlPreviewEnabled = checked
                }
            }
            Forms.FormEntry {
                visible: root.room.canSendState("org.matrix.room.preview_urls")
                contentItem: QQC2.CheckBox {
                    text: i18nc("@label:checkbox", "Enable link previews by default")
                    checkable: true
                    checked: root.room.defaultUrlPreviewState
                    onToggled: root.room.defaultUrlPreviewState = checked
                }
            }
        }
        Forms.FormGroup {
            title: i18nc("@title", "Official Parent Spaces")
            Repeater {
                id: officalParentRepeater
                model: root.room.parentIds

                delegate: Forms.FormEntry{
                    id: officalParentDelegate
                    required property string modelData
                    property NeoChatRoom space: root.connection.room(modelData) as NeoChatRoom
                    subtitle: {
                        if (space) {
                            if (space.canonicalAlias.length > 0) {
                                return space.canonicalAlias;
                            } else {
                                return modelData;
                            }
                        } else {
                            return "";
                        }
                    }
                    contentItem: QQC2.Label {
                        text: {
                            if (officalParentDelegate.space) {
                                return officalParentDelegate.space.displayName;
                            } else {
                                return officalParentDelegate.modelData;
                            }
                        }
                    }
                    trailingItems: RowLayout {
                        QQC2.Label {
                            visible: root.room.canonicalParent === officalParentDelegate.modelData
                            text: i18nc("@action:button", "Canonical")
                        }
                        QQC2.ToolButton {
                            visible: root.room.canSendState("m.space.parent") && root.room.canonicalParent !== officalParentDelegate.modelData
                            display: QQC2.AbstractButton.IconOnly
                            text: i18nc("@action:button", "Make canonical parent")
                            icon.name: "checkmark"
                            onClicked: root.room.canonicalParent = officalParentDelegate.modelData

                            QQC2.ToolTip.text: text
                            QQC2.ToolTip.delay: Platform.Units.toolTipDelay
                            QQC2.ToolTip.visible: hovered
                        }
                        QQC2.ToolButton {
                            visible: officalParentDelegate?.space.canSendState("m.space.child") && root.room.canSendState("m.space.parent")
                            display: QQC2.AbstractButton.IconOnly
                            text: i18nc("@action:button", "Remove parent")
                            icon.name: "edit-delete-remove"
                            onClicked: root.room.removeParent(officalParentDelegate.modelData)

                            QQC2.ToolTip.text: text
                            QQC2.ToolTip.visible: hovered
                            QQC2.ToolTip.delay: Platform.Units.toolTipDelay
                        }
                    }
                }
            }
            Forms.FormEntry {
                visible: officalParentRepeater.count <= 0
                contentItem: QQC2.Label {
                    text: i18nc("@info", "This room has no official parent spaces.")
                }
            }
            Forms.FormAction {
                visible: root.room.canSendState("m.space.parent")
                action: QQC2.Action {
                    text: i18nc("@action:button", "Add new official parent")
                    onTriggered: {
                        let dialog = Qt.createComponent("org.kde.neochat.settings", "SelectParentDialog").createObject(root.QQC2.Overlay.overlay, {
                            room: root.room
                        }) as SelectParentDialog;
                        console.warn(dialog)
                        dialog.open();
                    }
                }
            }
        }
        Forms.FormGroup {
            background: null
            KControls.InlineMessage {
                Layout.fillWidth: true
                visible: root.room.predecessorId
                text: i18nc("@info", "This room continues another conversation.")
                type: KControls.MessageType.Information
                actions: QQC2.Action {
                    text: i18nc("@action:button", "See older messages…")
                    onTriggered: {
                        RoomManager.resolveResource(root.room.predecessorId);
                        root.close();
                    }
                }
            }
            KControls.InlineMessage {
                Layout.fillWidth: true
                visible: root.room.successorId
                text: i18nc("@info", "This room has been replaced.")
                type: KControls.MessageType.Information
                actions: KControls.Action {
                    text: i18nc("@action:button", "See new room…")
                    onTriggered: {
                        RoomManager.resolveResource(root.room.predecessorId);
                        root.close();
                    }
                }
            }
        }
    }

    property Component openFileDialog: Component {
        id: openFileDialog

        OpenFileDialog {
            parentWindow: root.Window.window
        }
    }
}
