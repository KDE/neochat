// SPDX-FileCopyrightText: 2022 James Graham <james.h.graham@protonmail.com>
// SPDX-License-Identifier: GPL-2.0-or-later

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

    property PushRuleModel pushRuleModel: PushRuleModel {
        connection: root.room.connection as NeoChatConnection
    }

    title: i18nc('@title:window', 'Notifications')

    Forms.Form {
        Forms.FormGroup {
            title: i18nc("@title:group", "Send Notifications For")
            Forms.FormEntry {
                contentItem: QQC2.RadioButton {
                    icon.name: "globe"
                    text: i18nc("As in the default notification setting", "Default Settings")
                    checked: root.room.pushNotificationState === PushNotificationState.Default
                    enabled: root.room.pushNotificationState !== PushNotificationState.Unknown
                    onToggled: {
                        root.room.pushNotificationState = PushNotificationState.Default;
                    }
                }
            }
            Forms.FormEntry {
                contentItem: QQC2.RadioButton {
                    icon.name: "notifications"
                    text: i18nc("As in 'notify for all messages'", "All Messages")
                    checked: root.room.pushNotificationState === PushNotificationState.All
                    enabled: root.room.pushNotificationState !== PushNotificationState.Unknown
                    onToggled: {
                        root.room.pushNotificationState = PushNotificationState.All;
                    }
                }
            }
            Forms.FormEntry {
                contentItem: QQC2.RadioButton {
                    icon.name: "im-user"
                    text: i18nc("As in 'notify when the user is mentioned or the message contains a set keyword'", "@Mentions and Keywords")
                    checked: root.room.pushNotificationState === PushNotificationState.MentionKeyword
                    enabled: root.room.pushNotificationState !== PushNotificationState.Unknown
                    onToggled: {
                        root.room.pushNotificationState = PushNotificationState.MentionKeyword;
                    }
                }
            }
            Forms.FormEntry {
                contentItem: QQC2.RadioButton {
                    icon.name: "notifications-disabled"
                    text: i18nc("As in 'do not notify for any messages'", "None")
                    checked: root.room.pushNotificationState === PushNotificationState.Mute
                    enabled: root.room.pushNotificationState !== PushNotificationState.Unknown
                    onToggled: {
                        root.room.pushNotificationState = PushNotificationState.Mute;
                    }
                }
            }
        }
        Forms.FormGroup {
            title: i18nc("@title:group", "Keywords")
            Repeater {
                model: KSortFilterProxyModel {
                    sourceModel: root.pushRuleModel

                    filterRowCallback: function (source_row, source_parent) {
                        let sectionRole = sourceModel.data(sourceModel.index(source_row, 0, source_parent), PushRuleModel.SectionRole);
                        let roomIdRole = sourceModel.data(sourceModel.index(source_row, 0, source_parent), PushRuleModel.RoomIdRole);
                        return sectionRole == PushRuleSection.RoomKeywords && roomIdRole == root.room.id;
                    }
                }
                delegate: NotificationRuleItem {
                    onDeleteRule: {
                        root.pushRuleModel.removeKeyword(id);
                    }
                    onNotificatonActionChanged: action => root.pushRuleModel.setPushRuleAction(id, action)
                }
            }
            Forms.FormEntry {
                contentItem: RowLayout {
                    KControls.ActionTextField {
                        id: keywordAddField
                        Layout.fillWidth: true

                        placeholderText: i18n("Keyword…")
                        enabled: NotificationsManager.keywordNotificationAction !== PushRuleAction.Unknown

                        rightActions: KControls.Action {
                            icon.name: "edit-clear"
                            visible: keywordAddField.text.length > 0
                            onTriggered: {
                                keywordAddField.text = "";
                            }
                        }

                        onAccepted: {
                            root.pushRuleModel.addKeyword(keywordAddField.text, root.room.id);
                            keywordAddField.text = "";
                        }
                    }
                    QQC2.Button {
                        id: addButton

                        text: i18n("Add keyword")
                        Accessible.name: text
                        icon.name: "list-add"
                        display: QQC2.AbstractButton.IconOnly
                        enabled: NotificationsManager.keywordNotificationAction !== PushRuleAction.Unknown && keywordAddField.text.length > 0

                        onClicked: {
                            root.pushRuleModel.addKeyword(keywordAddField.text, root.room.id);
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
    }
}
