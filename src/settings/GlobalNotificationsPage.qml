// SPDX-FileCopyrightText: 2022 James Graham <james.h.graham@protonmail.com>
// SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts

import org.kde.kirigami as Kirigami
import org.kde.kitemmodels

import org.kde.neochat

Kirigami.ScrollablePage {
    id: root

    required property NeoChatConnection connection

    title: i18nc("@title:window", "Notifications")

    readonly property PushRuleModel pushRuleModel: PushRuleModel {
        connection: root.connection
    }

    readonly property Component ruleDelegate: Component {
        NotificationRuleItem {
            onDeleteRule: {
                root.pushRuleModel.removeKeyword(id);
            }
            onNotificatonActionChanged: action => root.pushRuleModel.setPushRuleAction(id, action)
        }
    }
    
    actions: [
        Kirigami.Action {
            displayComponent: QQC2.Switch {
                text: i18nc("@option:check Whether notifications are enabled for this account", "Enabled for this account")
                checkable: true
                checked: root.pushRuleModel.globalNotificationsEnabled
                enabled: root.pushRuleModel.globalNotificationsSet
                onToggled: root.pushRuleModel.globalNotificationsEnabled = checked
            }
        }
    ]

    background: Item {
        Kirigami.PlaceholderMessage {
            icon.name: "notifications"
            text: i18nc("@info:placeholder", "Notifications Disabled")
            visible: !root.pushRuleModel.globalNotificationsEnabled

            anchors.centerIn: parent
        }
    }

    Kirigami.Form {
        Kirigami.FormGroup {
            visible: root.pushRuleModel.globalNotificationsEnabled
            Kirigami.FormEntry {
                contentItem: QQC2.Switch {
                    text: i18nc("@option:check", "Enable notifications for this device")
                    checked: root.connection.enableDeviceNotifications
                    onToggled: root.connection.enableDeviceNotifications = checked
                }
            }
            Kirigami.FormSeparator {}
            Kirigami.FormEntry {
                visible: root.connection.enableDeviceNotifications && root.connection.inKDESession()
                clickEnabled: true
                leadingItems: Kirigami.Icon {
                    implicitWidth: Kirigami.Units.iconSizes.smallMedium
                    implicitHeight: Kirigami.Units.iconSizes.smallMedium
                    source: "configure-symbolic"
                }
                contentItem: QQC2.Label {
                    Layout.fillWidth: true
                    text: i18nc("@action:button", "Configure System Notifications…")
                    horizontalAlignment: QQC2.Label.AlignLeft
                }
                // TODO: replace with proper KNotifications API in the future and when we can depend on it!
                onClicked: Qt.openUrlExternally("systemsettings:/kcm_notifications/--notifyrc neochat")
            }
        }
        Kirigami.FormGroup {
            title: i18nc("@title:group Background/push notifications", "Background Notifications")
            visible: root.pushRuleModel.globalNotificationsEnabled && root.connection.enableDeviceNotifications && root.connection.pushNotificationsAvailable
            Kirigami.FormEntry {
                contentItem: RowLayout {
                    spacing: Kirigami.Units.largeSpacing
                    Kirigami.Icon {
                        source: {
                            if (root.connection.pushNotificationsAvailable && !root.connection.enablePushNotifications) {
                                "data-warning"
                            } else {
                                "data-information"
                            }
                        }
                    }
                    QQC2.Label {
                        text: {
                            if (root.connection.pushNotificationsAvailable) {
                                if (root.connection.enablePushNotifications) {
                                    return i18nc("@info:label", "Notifications can appear even when NeoChat isn't running.");
                                } else {
                                    return i18nc("@info:label", "The configured push distributor does not have a Matrix gateway.");
                                }
                            }
                            return ""; // this section would be hidden anyway!
                        }
                        wrapMode: Text.WordWrap

                        Layout.fillWidth: true
                    }
                }
            }
            Kirigami.FormSeparator {}
            Kirigami.FormEntry {
                visible: root.connection.inKDESession()
                clickEnabled: true
                leadingItems: Kirigami.Icon {
                    implicitWidth: Kirigami.Units.iconSizes.smallMedium
                    implicitHeight: Kirigami.Units.iconSizes.smallMedium
                    source: "configure-symbolic"
                }
                contentItem: QQC2.Label {
                    Layout.fillWidth: true
                    text: i18nc("@action:button", "Configure Background Notifications…")
                    horizontalAlignment: QQC2.Label.AlignLeft
                }
                onClicked: Qt.openUrlExternally("systemsettings:/kcm_push_notifications")
            }
        }
        Kirigami.FormGroup {
            title: i18nc("@title:group", "Room Notifications")
            visible: root.pushRuleModel.globalNotificationsEnabled && root.connection.enableDeviceNotifications
            Kirigami.FormEntry {
                leadingItems: Kirigami.Icon {
                    implicitWidth: Kirigami.Units.iconSizes.smallMedium
                    implicitHeight: Kirigami.Units.iconSizes.smallMedium
                    source: "data-information"
                }
                contentItem: QQC2.Label {
                    Layout.fillWidth: true
                    text: i18nc("@info", "These are the default notification settings for all rooms. You can customize notifications per-room in the room list or room settings.")
                    horizontalAlignment: QQC2.Label.AlignLeft
                    wrapMode: Text.WordWrap
                }
                onClicked: Qt.openUrlExternally("systemsettings:/kcm_push_notifications")
            }
        }
        Kirigami.FormGroup {
            visible: root.pushRuleModel.globalNotificationsEnabled && root.connection.enableDeviceNotifications
            Repeater {
                model: KSortFilterProxyModel {
                    sourceModel: root.pushRuleModel
                    filterRowCallback: function (source_row, source_parent) {
                        let sectionRole = sourceModel.data(sourceModel.index(source_row, 0, source_parent), PushRuleModel.SectionRole);
                        return sectionRole == PushRuleSection.Room;
                    }
                }
                delegate: root.ruleDelegate
            }
        }
        Kirigami.FormGroup {
            title: i18nc("@title:group Mention notifications", "Mentions")
            visible: root.pushRuleModel.globalNotificationsEnabled && root.connection.enableDeviceNotifications
            Repeater {
                model: KSortFilterProxyModel {
                    sourceModel: root.pushRuleModel
                    filterRowCallback: function (source_row, source_parent) {
                        let sectionRole = sourceModel.data(sourceModel.index(source_row, 0, source_parent), PushRuleModel.SectionRole);
                        return sectionRole == PushRuleSection.Mentions;
                    }
                }
                delegate: root.ruleDelegate
            }
        }
        Kirigami.FormGroup {
            title: i18nc("@title:group", "Keywords")
            visible: root.pushRuleModel.globalNotificationsEnabled && root.connection.enableDeviceNotifications
            Repeater {
                model: KSortFilterProxyModel {
                    sourceModel: root.pushRuleModel
                    filterRowCallback: function (source_row, source_parent) {
                        let sectionRole = sourceModel.data(sourceModel.index(source_row, 0, source_parent), PushRuleModel.SectionRole);
                        return sectionRole == PushRuleSection.Keywords;
                    }
                }
                delegate: root.ruleDelegate
            }
            Kirigami.FormEntry {
                contentItem: RowLayout {
                    Layout.fillWidth: true
                    Kirigami.ActionTextField {
                        id: keywordAddField

                        Layout.fillWidth: true

                        placeholderText: i18n("Keyword…")
                        enabled: NotificationsManager.keywordNotificationAction !== PushRuleAction.Unknown

                        rightActions: Kirigami.Action {
                            icon.name: "edit-clear"
                            visible: keywordAddField.text.length > 0
                            onTriggered: {
                                keywordAddField.text = "";
                            }
                        }

                        onAccepted: {
                            root.pushRuleModel.addKeyword(keywordAddField.text);
                            keywordAddField.text = "";
                        }
                    }
                    QQC2.Button {
                        id: addButton

                        text: i18n("Add keyword")
                        Accessible.name: text
                        icon.name: "list-add"
                        display: QQC2.AbstractButton.IconOnly
                        enabled: NotificationsManager.keywordNotificationAction !== PushRuleAction.Unknown

                        onClicked: {
                            root.pushRuleModel.addKeyword(keywordAddField.text);
                            keywordAddField.text = "";
                        }

                        QQC2.ToolTip {
                            text: addButton.text
                            delay: Kirigami.Units.toolTipDelay
                        }
                    }
                }
            }
        }
        Kirigami.FormGroup {
            title: i18nc("@title:group", "Invites")
            visible: root.pushRuleModel.globalNotificationsEnabled && root.connection.enableDeviceNotifications
            Repeater {
                model: KSortFilterProxyModel {
                    sourceModel: root.pushRuleModel
                    filterRowCallback: function (source_row, source_parent) {
                        let sectionRole = sourceModel.data(sourceModel.index(source_row, 0, source_parent), PushRuleModel.SectionRole);
                        return sectionRole == PushRuleSection.Invites;
                    }
                }
                delegate: root.ruleDelegate
            }
        }
        Kirigami.FormGroup {
            title: i18nc("@title:group", "Unknown")
            visible: unknownModel.rowCount() > 0 && root.pushRuleModel.globalNotificationsEnabled && root.connection.enableDeviceNotifications
            Repeater {
                model: KSortFilterProxyModel {
                    sourceModel: root.pushRuleModel
                    filterRowCallback: function (source_row, source_parent) {
                        let sectionRole = sourceModel.data(sourceModel.index(source_row, 0, source_parent), PushRuleModel.SectionRole);
                        return sectionRole == PushRuleSection.Unknown;
                    }
                }
                delegate: root.ruleDelegate
            }
        }
    }
}
