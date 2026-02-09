// SPDX-FileCopyrightText: 2022 James Graham <james.h.graham@protonmail.com>
// SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts

import org.kde.kirigami.platform as Platform
import org.kde.kirigami.controls as KControls
import org.kde.kirigami.forms as Forms
import org.kde.kitemmodels

import org.kde.neochat

KControls.ScrollablePage {
    id: root

    property NeoChatRoom room

    title: i18nc('@title:window', 'Permissions')

    readonly property bool loading: permissionsModel.loaded && !root.room.roomCreatorHasUltimatePowerLevel()

    readonly property PowerLevelModel powerLevelModel: PowerLevelModel {
        showMute: false
    }

    readonly property PermissionsModel permissionsModel: PermissionsModel {
        room: root.room
    }

    Forms.Form {
        Forms.FormGroup {
            title: i18nc("@title", "Power Levels")
            enabled: root.room.canSendState("m.room.power_levels")
            Repeater {
                model: KSortFilterProxyModel {
                    sourceModel: root.permissionsModel
                    filterRowCallback: function (source_row, source_parent) {
                        return sourceModel.data(sourceModel.index(source_row, 0, source_parent), PermissionsModel.IsDefaultValueRole);
                    }
                }
                delegate: Forms.FormEntry {
                    id: defaultPermissionDelegate
                    required property string name
                    required property string description
                    required property string type
                    required property int level
                    required property string levelName

                    title: name
                    subtitle: description
                    fullWidth: true
                    contentItem: QQC2.ComboBox {
                        Layout.fillWidth: true
                        textRole: "name"
                        valueRole: "value"
                        model: root.powerLevelModel
                        onCurrentValueChanged: if (root.room.canSendState("m.room.power_levels")) {
                            root.permissionsModel.setPowerLevel(defaultPermissionDelegate.type, currentValue);
                        }
                        Component.onCompleted: {
                            let index = indexOfValue(defaultPermissionDelegate.level)
                            if (index === -1) {
                                displayText = defaultPermissionDelegate.levelName;
                            } else {
                                currentIndex = index;
                            }
                        }
                    }
                }
            }
        }
        Forms.FormGroup {
            title: i18nc("@title", "Messages")
            enabled: root.room.canSendState("m.room.power_levels")
            Repeater {
                model: KSortFilterProxyModel {
                    sourceModel: root.permissionsModel
                    filterRowCallback: function (source_row, source_parent) {
                        return sourceModel.data(sourceModel.index(source_row, 0, source_parent), PermissionsModel.IsMessagePermissionRole);
                    }
                }
                delegate: Forms.FormEntry {
                    id: messagePermissionDelegate
                    required property string name
                    required property string description
                    required property string type
                    required property int level
                    required property string levelName

                    title: name
                    subtitle: description
                    fullWidth: true
                    contentItem: QQC2.ComboBox {
                        Layout.fillWidth: true
                        textRole: "name"
                        valueRole: "value"
                        model: root.powerLevelModel
                        onCurrentValueChanged: if (root.room.canSendState("m.room.power_levels")) {
                            root.permissionsModel.setPowerLevel(messagePermissionDelegate.type, currentValue);
                        }
                        Component.onCompleted: {
                            let index = indexOfValue(messagePermissionDelegate.level)
                            if (index === -1) {
                                displayText = messagePermissionDelegate.levelName;
                            } else {
                                currentIndex = index;
                            }
                        }
                    }
                }
            }
        }
        Forms.FormGroup {
            title: i18nc("@title", "Moderation")
            enabled: root.room.canSendState("m.room.power_levels")
            Repeater {
                model: KSortFilterProxyModel {
                    sourceModel: root.permissionsModel
                    filterRowCallback: function (source_row, source_parent) {
                        return sourceModel.data(sourceModel.index(source_row, 0, source_parent), PermissionsModel.IsBasicPermissionRole);
                    }
                }
                delegate: Forms.FormEntry {
                    id: moderationPermissionDelegate
                    required property string name
                    required property string description
                    required property string type
                    required property int level
                    required property string levelName

                    title: name
                    subtitle: description
                    fullWidth: true
                    contentItem: QQC2.ComboBox {
                        Layout.fillWidth: true
                        textRole: "name"
                        valueRole: "value"
                        model: root.powerLevelModel
                        onCurrentValueChanged: if (root.room.canSendState("m.room.power_levels")) {
                            root.permissionsModel.setPowerLevel(moderationPermissionDelegate.type, currentValue);
                        }
                        Component.onCompleted: {
                            let index = indexOfValue(moderationPermissionDelegate.level)
                            if (index === -1) {
                                displayText = moderationPermissionDelegate.levelName;
                            } else {
                                currentIndex = index;
                            }
                        }
                    }
                }
            }
        }
        Forms.FormGroup {
            title: i18nc("@title", "General")
            enabled: root.room.canSendState("m.room.power_levels")
            Repeater {
                model: KSortFilterProxyModel {
                    sourceModel: root.permissionsModel
                    filterRowCallback: function (source_row, source_parent) {
                        return sourceModel.data(sourceModel.index(source_row, 0, source_parent), PermissionsModel.IsGeneralPermissionRole);
                    }
                }
                delegate: Forms.FormEntry {
                    id: generalPermissionDelegate
                    required property string name
                    required property string description
                    required property string type
                    required property int level
                    required property string levelName

                    title: name
                    subtitle: description
                    fullWidth: true
                    contentItem: QQC2.ComboBox {
                        Layout.fillWidth: true
                        textRole: "name"
                        valueRole: "value"
                        model: root.powerLevelModel
                        onCurrentValueChanged: if (root.room.canSendState("m.room.power_levels")) {
                            root.permissionsModel.setPowerLevel(generalPermissionDelegate.type, currentValue);
                        }
                        Component.onCompleted: {
                            let index = indexOfValue(generalPermissionDelegate.level)
                            if (index === -1) {
                                displayText = generalPermissionDelegate.levelName;
                            } else {
                                currentIndex = index;
                            }
                        }
                    }
                }
            }
        }
        Forms.FormGroup {
            title: i18nc("@title", "Other Events")
            enabled: root.room.canSendState("m.room.power_levels")
            Repeater {
                id: otherEventsRepeater

                model: KSortFilterProxyModel {
                    sourceModel: root.permissionsModel
                    filterRowCallback: function (source_row, source_parent) {
                        let isBasicPermissionRole = sourceModel.data(sourceModel.index(source_row, 0, source_parent), PermissionsModel.IsBasicPermissionRole);
                        let isDefaultValueRole = sourceModel.data(sourceModel.index(source_row, 0, source_parent), PermissionsModel.IsDefaultValueRole);
                        let isMessagePermissionRole = sourceModel.data(sourceModel.index(source_row, 0, source_parent), PermissionsModel.IsMessagePermissionRole);
                        let isGeneralPermissionRole = sourceModel.data(sourceModel.index(source_row, 0, source_parent), PermissionsModel.IsGeneralPermissionRole);
                        return !isBasicPermissionRole && !isDefaultValueRole && !isMessagePermissionRole && !isGeneralPermissionRole;
                    }
                }
                delegate: Forms.FormEntry {
                    id: otherPermissionDelegate
                    required property string name
                    required property string description
                    required property string type
                    required property int level
                    required property string levelName

                    title: name
                    subtitle: description
                    fullWidth: true
                    contentItem: QQC2.ComboBox {
                        Layout.fillWidth: true
                        textRole: "name"
                        valueRole: "value"
                        model: root.powerLevelModel
                        onCurrentValueChanged: if (root.room.canSendState("m.room.power_levels")) {
                            root.permissionsModel.setPowerLevel(otherPermissionDelegate.type, currentValue);
                        }
                        Component.onCompleted: {
                            let index = indexOfValue(otherPermissionDelegate.level)
                            if (index === -1) {
                                displayText = otherPermissionDelegate.levelName;
                            } else {
                                currentIndex = index;
                            }
                        }
                    }
                }
            }
            Forms.FormSeparator {
                visible: otherEventsRepeater.count > 0
            }
            Forms.FormEntry {
                contentItem: RowLayout {
                    KControls.ActionTextField {
                        id: newEventAddField

                        Layout.fillWidth: true

                        placeholderText: i18nc("@placeholder", "Event Type…")
                        enabled: NotificationsManager.keywordNotificationAction !== PushRuleAction.Unknown

                        rightActions: KControls.Action {
                            icon.name: "edit-clear"
                            visible: newEventAddField.text.length > 0
                            onTriggered: {
                                newEventAddField.text = "";
                            }
                        }

                        onAccepted: {
                            root.permissionsModel.setPowerLevel(newEventAddField.text, newEventPowerLevel.currentValue);
                            newEventAddField.text = "";
                        }
                    }
                    QQC2.ComboBox {
                        id: newEventPowerLevel
                        focusPolicy: Qt.NoFocus // provided by parent
                        model: root.powerLevelModel
                        textRole: "name"
                        valueRole: "value"
                    }
                    QQC2.Button {
                        id: addButton

                        text: i18nc("@action:button", "Add keyword")
                        Accessible.name: text
                        icon.name: "list-add"
                        display: QQC2.AbstractButton.IconOnly
                        enabled: newEventAddField.text.length > 0

                        onClicked: {
                            root.permissionsModel.setPowerLevel(newEventAddField.text, newEventPowerLevel.currentValue);
                            newEventAddField.text = "";
                        }

                        QQC2.ToolTip {
                            text: addButton.text
                            delay: Platform.Units.toolTipDelay
                        }
                    }
                }
            }
        }
    }

    Item {
        visible: root.loading
        Layout.fillWidth: true
        implicitHeight: root.height * 0.9
        KControls.LoadingPlaceholder {
            anchors.centerIn: parent
            text: i18nc("@placeholder", "Loading…")
        }
    }
}
