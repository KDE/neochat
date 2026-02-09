// SPDX-FileCopyrightText: 2022 James Graham <james.h.graham@protonmail.com>
// SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts

import org.kde.kirigami.platform as Platform
import org.kde.kirigami.primitives as Primitives
import org.kde.kirigami.controls as KControls
import org.kde.kirigami.forms as Forms
import org.kde.kirigamiaddons.components as KirigamiComponents
import org.kde.kirigamiaddons.delegates as Delegates
import org.kde.kitemmodels

import org.kde.neochat

KControls.ScrollablePage {
    id: root

    property NeoChatRoom room

    title: i18nc("@title:window", "Members")

    readonly property bool loading: permissions.count === 0 && !root.room.roomCreatorHasUltimatePowerLevel()

    readonly property PowerLevelModel powerLevelModel: PowerLevelModel {
        showMute: false
    }

    Forms.Form {
        Forms.FormGroup {
            visible: !root.loading
            title: i18nc("@title", "Privileged Members")

            Forms.FormEntry {
                id: userListSearchEntry
                visible: root.room.canSendState("m.room.power_levels")
                contentItem: KControls.SearchField {
                    id: userListSearchField
                    Layout.fillWidth: true
                    autoAccept: false

                    Keys.onUpPressed: userListView.decrementCurrentIndex()
                    Keys.onDownPressed: userListView.incrementCurrentIndex()

                    onAccepted: (userListView.itemAtIndex(userListView.currentIndex) as Delegates.RoundedItemDelegate).action.trigger()
                }
                QQC2.Popup {
                    id: userListSearchPopup

                    x: userListSearchEntry.x
                    y: userListSearchEntry.y - height
                    width: userListSearchEntry.width
                    height: {
                        let maxHeight = userListSearchEntry.mapToGlobal(userListSearchEntry.x, userListSearchEntry.y).y - Platform.Units.largeSpacing * 3;
                        let minHeight = Platform.Units.gridUnit * 2 + userListSearchPopup.padding * 2;
                        let filterContentHeight = userListView.contentHeight + userListSearchPopup.padding * 2;
                        return Math.max(Math.min(filterContentHeight, maxHeight), minHeight);
                    }
                    padding: Platform.Units.smallSpacing
                    leftPadding: Platform.Units.smallSpacing / 2
                    rightPadding: Platform.Units.smallSpacing / 2
                    modal: false
                    onClosed: userListSearchField.text = ""

                    background: Primitives.ShadowedRectangle {
                        property color borderColor: Platform.Theme.textColor

                        Platform.Theme.colorSet: Platform.Theme.View
                        Platform.Theme.inherit: false

                        radius: Platform.Units.cornerRadius
                        color: Platform.Theme.backgroundColor

                        border {
                            color: Qt.rgba(borderColor.r, borderColor.g, borderColor.b, 0.3)
                            width: 1
                        }

                        shadow {
                            xOffset: 0
                            yOffset: 4
                            color: Qt.rgba(0, 0, 0, 0.3)
                            size: 8
                        }
                    }

                    contentItem: QQC2.ScrollView {
                        ListView {
                            id: userListView
                            clip: true

                            model: UserFilterModel {
                                id: userListFilterModel
                                sourceModel: RoomManager.userListModel
                                filterText: userListSearchField.text

                                onFilterTextChanged: {
                                    if (filterText.length > 0 && !userListSearchPopup.visible) {
                                        userListSearchPopup.open();
                                    } else if (filterText.length <= 0 && userListSearchPopup.visible) {
                                        userListSearchPopup.close();
                                    }
                                }
                            }

                            delegate: Delegates.RoundedItemDelegate {
                                id: userListItem

                                required property string userId
                                required property url avatar
                                required property string name
                                required property int powerLevel
                                required property string powerLevelString

                                text: name

                                contentItem: RowLayout {
                                    KirigamiComponents.Avatar {
                                        Layout.preferredWidth: Platform.Units.iconSizes.medium
                                        Layout.preferredHeight: Platform.Units.iconSizes.medium
                                        source: userListItem.avatar
                                        name: userListItem.name
                                    }

                                    Delegates.SubtitleContentItem {
                                        itemDelegate: userListItem
                                        subtitle: userListItem.userId
                                        labelItem.textFormat: Text.PlainText
                                        subtitleItem.textFormat: Text.PlainText
                                        Layout.fillWidth: true
                                    }

                                    QQC2.Label {
                                        visible: userListItem.powerLevel > 0
                                        text: userListItem.powerLevelString
                                        color: Platform.Theme.disabledTextColor
                                        textFormat: Text.PlainText
                                        wrapMode: Text.NoWrap
                                    }
                                }

                                onClicked: {
                                    userListSearchPopup.close();
                                    (powerLevelDialog.createObject(root.QQC2.Overlay.overlay, {
                                        room: root.room,
                                        userId: userListItem.userId,
                                        powerLevel: userListItem.powerLevel
                                    }) as PowerLevelDialog).open();
                                }

                                Component {
                                    id: powerLevelDialog
                                    PowerLevelDialog {}
                                }
                            }

                            QQC2.Label {
                                text: i18nc("@info", "No users found.")
                                visible: userListView.count === 0

                                anchors {
                                    left: parent.left
                                    leftMargin: Platform.Units.mediumSpacing
                                    verticalCenter: parent.verticalCenter
                                }
                            }
                        }
                    }
                }
            }
            Forms.FormSeparator {
                visible: root.room.canSendState("m.room.power_levels")
            }
            Repeater {
                id: permissions
                model: KSortFilterProxyModel {
                    sourceModel: RoomManager.userListModel
                    sortRoleName: "powerLevel"
                    sortOrder: Qt.DescendingOrder
                    filterRowCallback: function (source_row, source_parent) {
                        let powerLevelRole = sourceModel.data(sourceModel.index(source_row, 0, source_parent), UserListModel.PowerLevelRole);
                        return powerLevelRole != 0;
                    }
                }
                delegate: Forms.FormEntry {
                    id: privilegedUserDelegate
                    required property string userId
                    required property string name
                    required property int powerLevel
                    required property string powerLevelString
                    required property bool isCreator

                    subtitle: userId
                    contentItem: QQC2.Label {
                        text: privilegedUserDelegate.name
                        textFormat: Text.PlainText
                    }
                    trailingItems: RowLayout {
                        spacing: Platform.Units.largeSpacing
                        QQC2.Label {
                            id: powerLevelLabel
                            text: privilegedUserDelegate.powerLevelString
                            visible: (!root.room.canSendState("m.room.power_levels") || (root.room.memberEffectivePowerLevel(root.room.localMember.id) <= privilegedUserDelegate.powerLevel && privilegedUserDelegate.userId != root.room.localMember.id)) || privilegedUserDelegate.isCreator
                            color: Platform.Theme.disabledTextColor
                        }
                        QQC2.ComboBox {
                            focusPolicy: Qt.NoFocus // provided by parent
                            model: PowerLevelModel {}
                            textRole: "name"
                            valueRole: "value"
                            visible: !powerLevelLabel.visible
                            Component.onCompleted: {
                                let index = indexOfValue(privilegedUserDelegate.powerLevel)
                                if (index === -1) {
                                    displayText = privilegedUserDelegate.powerLevelString;
                                } else {
                                    currentIndex = index;
                                }
                            }
                            onActivated: {
                                root.room.setUserPowerLevel(privilegedUserDelegate.userId, currentValue);
                            }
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
