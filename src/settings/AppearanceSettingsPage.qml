// SPDX-FileCopyrightText: 2020 Tobias Fella <tobias.fella@kde.org>
// SPDX-FileCopyrightText: 2021 Carl Schwan <carl@carlschwan.eu>
// SPDX-License-Identifier: GPL-2.0-or-later

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts

import org.kde.kirigami as Kirigami
import org.kde.kirigamiaddons.labs.components as KirigamiComponents

import org.kde.neochat

Kirigami.ScrollablePage {
    id: root

    title: i18nc("@title:window", "Appearance")

    Kirigami.Form {
        Kirigami.FormGroup {
            title: i18nc("@title:group", "General")
            Kirigami.FormEntry {
                title: i18n("Color theme:")
                fullWidth: true
                clickEnabled: Kirigami.Settings.isMobile
                contentItem: QQC2.ComboBox {
                    Layout.fillWidth: true
                    textRole: "display"
                    valueRole: "display"
                    model: ColorSchemer.model
                    Component.onCompleted: currentIndex = ColorSchemer.indexForCurrentScheme()
                    onCurrentValueChanged: ColorSchemer.apply(currentIndex);
                }
            }
            Kirigami.FormSeparator {}
            Kirigami.FormEntry {
                contentItem: QQC2.CheckBox {
                    text: i18n("Use compact room list")
                    checked: NeoChatConfig.compactRoomList
                    onToggled: {
                        NeoChatConfig.compactRoomList = checked;
                        NeoChatConfig.save();
                    }
                }
            }
            Kirigami.FormSeparator {}
            Kirigami.FormEntry {
                title: i18nc("@label Font size for text in the chat pane", "Chat font scaling")
                contentItem: ColumnLayout {
                    QQC2.Slider {
                        from: 0.5
                        to: 3.0
                        stepSize: 0.1
                        value: NeoChatConfig.fontScale
                        onMoved: {
                            NeoChatConfig.fontScale = value;
                            NeoChatConfig.save();
                        }
                        Layout.fillWidth: true
                    }
                    QQC2.Label {
                        text: i18nc("@label:slider Current font scale percentage. %1 is the numeric percentage value, the second % is the symbol e.g. 120%", "%1%", Math.round(NeoChatConfig.fontScale * 100))
                        Layout.fillWidth: true
                    }
                }
            }
        }
        Kirigami.FormGroup {
            title: i18nc("@title:group", "Message Layout")
            Kirigami.FormEntry {
                id: timelineModeSetting
                contentItem: RowLayout {
                    Layout.alignment: Qt.AlignCenter
                    spacing: Kirigami.Units.largeSpacing
                    Item {
                        Layout.fillWidth: true
                    }
                    QQC2.ButtonGroup {
                        id: themeGroup
                    }
                    ThemeRadioButton {
                        thin: timelineModeSetting.width < Kirigami.Units.gridUnit * 22
                        innerObject: [
                            RowLayout {
                                Layout.fillWidth: true
                                KirigamiComponents.Avatar {
                                    color: "#4a5bcc"
                                    Layout.alignment: Qt.AlignTop
                                    visible: NeoChatConfig.showAvatarInTimeline
                                    Layout.preferredWidth: NeoChatConfig.showAvatarInTimeline ? Kirigami.Units.largeSpacing * 2 : 0
                                    Layout.preferredHeight: Kirigami.Units.largeSpacing * 2
                                }
                                QQC2.Control {
                                    Layout.fillWidth: true
                                    contentItem: ColumnLayout {
                                        QQC2.Label {
                                            Layout.fillWidth: true
                                            font.weight: Font.Bold
                                            font.pixelSize: 7
                                            text: "Paul Müller"
                                            color: "#4a5bcc"
                                            wrapMode: Text.Wrap
                                        }
                                        QQC2.Label {
                                            Layout.fillWidth: true
                                            text: "Lorem ipsum dolor sit amet, consectetur adipiscing elit. Vivamus facilisis porta mauris, quis finibus sem suscipit tincidunt."
                                            wrapMode: Text.Wrap
                                            font.pixelSize: 7
                                        }
                                    }
                                    background: Kirigami.ShadowedRectangle {
                                        color: Kirigami.Theme.backgroundColor
                                        radius: Kirigami.Units.cornerRadius
                                        shadow.size: Kirigami.Units.smallSpacing
                                        shadow.color: Qt.rgba(0.0, 0.0, 0.0, 0.10)
                                        border.color: Kirigami.ColorUtils.tintWithAlpha(color, Kirigami.Theme.textColor, 0.15)
                                        border.width: 1
                                    }
                                }
                            },
                            RowLayout {
                                Layout.fillWidth: true
                                KirigamiComponents.Avatar {
                                    color: "#9f244b"
                                    Layout.alignment: Qt.AlignTop
                                    visible: NeoChatConfig.showAvatarInTimeline
                                    Layout.preferredWidth: NeoChatConfig.showAvatarInTimeline ? Kirigami.Units.largeSpacing * 2 : 0
                                    Layout.preferredHeight: Kirigami.Units.largeSpacing * 2
                                }
                                QQC2.Control {
                                    Layout.fillWidth: true
                                    contentItem: ColumnLayout {
                                        QQC2.Label {
                                            Layout.fillWidth: true
                                            font.weight: Font.Bold
                                            font.pixelSize: 7
                                            text: "Jean Paul"
                                            color: "#9f244b"
                                            wrapMode: Text.Wrap
                                        }
                                        QQC2.Label {
                                            Layout.fillWidth: true
                                            text: "Lorem ipsum dolor sit amet, consectetur adipiscing elit. Vivamus facilisis porta , quis sem suscipit tincidunt."
                                            wrapMode: Text.Wrap
                                            font.pixelSize: 7
                                        }
                                    }
                                    background: Kirigami.ShadowedRectangle {
                                        color: Kirigami.Theme.backgroundColor
                                        radius: Kirigami.Units.cornerRadius
                                        shadow.size: Kirigami.Units.smallSpacing
                                        shadow.color: Qt.rgba(0.0, 0.0, 0.0, 0.10)
                                        border.color: Kirigami.ColorUtils.tintWithAlpha(color, Kirigami.Theme.textColor, 0.15)
                                        border.width: 1
                                    }
                                }
                            }
                        ]

                        text: i18n("Bubbles")
                        checked: !NeoChatConfig.compactLayout
                        QQC2.ButtonGroup.group: themeGroup
                        enabled: !NeoChatConfig.isCompactLayoutImmutable

                        onToggled: {
                            NeoChatConfig.compactLayout = !checked;
                            NeoChatConfig.save();
                        }
                    }
                    ThemeRadioButton {
                        // Layout.alignment: Qt.AlignRight
                        thin: timelineModeSetting.width < Kirigami.Units.gridUnit * 22
                        innerObject: [
                            RowLayout {
                                Layout.fillWidth: true
                                KirigamiComponents.Avatar {
                                    color: "#4a5bcc"
                                    Layout.alignment: Qt.AlignTop
                                    visible: NeoChatConfig.showAvatarInTimeline
                                    Layout.preferredWidth: NeoChatConfig.showAvatarInTimeline ? Kirigami.Units.largeSpacing * 2 : 0
                                    Layout.preferredHeight: Kirigami.Units.largeSpacing * 2
                                }
                                ColumnLayout {
                                    Layout.fillWidth: true
                                    QQC2.Label {
                                        Layout.fillWidth: true
                                        font.weight: Font.Bold
                                        font.pixelSize: 7
                                        text: "Paul Müller"
                                        color: "#4a5bcc"
                                        wrapMode: Text.Wrap
                                    }
                                    QQC2.Label {
                                        Layout.fillWidth: true
                                        text: "Lorem ipsum dolor sit amet, consectetur elit. Vivamus facilisis porta mauris, finibus sem suscipit tincidunt."
                                        wrapMode: Text.Wrap
                                        font.pixelSize: 7
                                    }
                                }
                            },
                            RowLayout {
                                Layout.fillWidth: true
                                KirigamiComponents.Avatar {
                                    color: "#9f244b"
                                    Layout.alignment: Qt.AlignTop
                                    visible: NeoChatConfig.showAvatarInTimeline
                                    Layout.preferredWidth: NeoChatConfig.showAvatarInTimeline ? Kirigami.Units.largeSpacing * 2 : 0
                                    Layout.preferredHeight: Kirigami.Units.largeSpacing * 2
                                }
                                ColumnLayout {
                                    Layout.fillWidth: true
                                    QQC2.Label {
                                        Layout.fillWidth: true
                                        font.weight: Font.Bold
                                        font.pixelSize: 7
                                        text: "Jean Paul"
                                        color: "#9f244b"
                                        wrapMode: Text.Wrap
                                    }
                                    QQC2.Label {
                                        Layout.fillWidth: true
                                        text: "Lorem ipsum dolor sit amet, consectetur adipiscing elit. Vivamus facilisis porta mauris, quis finibus sem suscipit tincidunt."
                                        wrapMode: Text.Wrap
                                        font.pixelSize: 7
                                    }
                                }
                            }
                        ]
                        text: i18n("Compact")
                        checked: NeoChatConfig.compactLayout
                        QQC2.ButtonGroup.group: themeGroup
                        enabled: !NeoChatConfig.isCompactLayoutImmutable

                        onToggled: {
                            NeoChatConfig.compactLayout = checked;
                            NeoChatConfig.save();
                        }
                    }
                    Item {
                        Layout.fillWidth: true
                    }
                }
            }
            Kirigami.FormSeparator {}
            Kirigami.FormEntry {
                visible: WindowController.hasWindowSystem && !NeoChatConfig.compactLayout
                contentItem: QQC2.CheckBox {
                    text: i18n("Use transparent chat page")
                    enabled: !NeoChatConfig.compactLayout && !NeoChatConfig.isBlurImmutable
                    checked: NeoChatConfig.blur
                    onToggled: {
                        NeoChatConfig.blur = checked;
                        NeoChatConfig.save();
                    }
                }
            }
            Kirigami.FormSeparator {}
            Kirigami.FormEntry {
                visible: WindowController.hasWindowSystem && NeoChatConfig.blur
                enabled: !NeoChatConfig.isTransparencyImmutable
                title: i18n("Transparency")
                contentItem: ColumnLayout {
                    QQC2.Slider {
                        enabled: !NeoChatConfig.compactLayout && NeoChatConfig.blur
                        from: 0
                        to: 1
                        stepSize: 0.05
                        value: NeoChatConfig.transparency
                        onMoved: {
                            NeoChatConfig.transparency = value;
                            NeoChatConfig.save();
                        }
                        Layout.fillWidth: true

                        HoverHandler {
                            id: sliderHover
                        }
                        QQC2.ToolTip.visible: sliderHover.hovered && !enabled
                        QQC2.ToolTip.text: i18n("Only enabled if the transparent chat page is enabled.")
                    }
                    QQC2.Label {
                        text: Math.round(NeoChatConfig.transparency * 100) + "%"
                        Layout.fillWidth: true
                    }
                }
            }
            Kirigami.FormSeparator {}
            Kirigami.FormEntry {
                visible: !NeoChatConfig.compactLayout
                contentItem: QQC2.CheckBox {
                    text: i18n("Show your messages on the right")
                    enabled: !NeoChatConfig.isShowLocalMessagesOnRightImmutable && !NeoChatConfig.compactLayout
                    checked: NeoChatConfig.showLocalMessagesOnRight
                    onToggled: {
                        NeoChatConfig.showLocalMessagesOnRight = checked;
                        NeoChatConfig.save();
                    }
                }
            }
        }
        Kirigami.FormGroup {
            title: i18nc("@title", "Show Avatars")
            Kirigami.FormEntry {
                contentItem: QQC2.CheckBox {
                    text: i18n("In chat")
                    enabled: !NeoChatConfig.isShowAvatarInTimelineImmutable
                    checked: NeoChatConfig.showAvatarInTimeline
                    onToggled: {
                        NeoChatConfig.showAvatarInTimeline = checked;
                        NeoChatConfig.save();
                    }
                }
            }
            Kirigami.FormEntry {
                contentItem: QQC2.CheckBox {
                    text: i18n("In sidebar")
                    enabled: !NeoChatConfig.isShowAvatarInRoomDrawerImmutable
                    checked: NeoChatConfig.showAvatarInRoomDrawer
                    onToggled: {
                        NeoChatConfig.showAvatarInRoomDrawer = checked;
                        NeoChatConfig.save();
                    }
                }
            }
            Kirigami.FormEntry {
                contentItem: QQC2.CheckBox {
                    text: i18nc("@label:checkbox", "In room information")
                    enabled: !NeoChatConfig.isShowAvatarInRoomInfoImmutable
                    checked: NeoChatConfig.showAvatarInRoomInfo
                    onToggled: {
                        NeoChatConfig.showAvatarInRoomInfo = checked;
                        NeoChatConfig.save();
                    }
                }
            }
        }
    }
}
