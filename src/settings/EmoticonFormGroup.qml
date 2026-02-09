// SPDX-FileCopyrightText: 2023 Tobias Fella <tobias.fella@kde.org>
// SPDX-License-Identifier: GPL-2.0-or-later

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts

import org.kde.kirigami.platform as Platform
import org.kde.kirigami.controls as KirigamiControls
import org.kde.kirigami.primitives as Primitives
import org.kde.kirigami.layouts as KirigamiLayouts
import org.kde.kirigami.forms as Forms

import org.kde.neochat

Forms.FormGroup {
    id: root

    enum EmoticonType {
        Emojis,
        Stickers
    }

    property var emoticonType
    required property NeoChatConnection connection

    Forms.FormEntry {
        contentItem: Flow {
            id: stickerFlow
            Layout.fillWidth: true
            Repeater {
                model: EmoticonFilterModel {
                    id: emoticonFilterModel
                    sourceModel: AccountEmoticonModel {
                        id: stickerModel
                        connection: root.connection
                    }
                    showStickers: root.emoticonType === EmoticonFormGroup.Stickers
                    showEmojis: root.emoticonType === EmoticonFormGroup.Emojis
                }

                delegate: QQC2.ItemDelegate {
                    id: stickerDelegate

                    required property string body
                    required property string url
                    required property string shortcode
                    required property int index

                    width: stickerFlow.width / 4
                    height: width
                    leftInset: 0
                    rightInset: 0
                    topInset: 0
                    bottomInset: 0

                    onClicked: (root.KirigamiLayouts.PageStack.pageStack as KirigamiControls.PageRow).pushDialogLayer(emoticonEditorPage, {
                        description: stickerDelegate.body ?? "",
                        index: stickerDelegate.index,
                        url: stickerDelegate.url,
                        shortcode: stickerDelegate.shortcode,
                        model: stickerModel,
                        proxyModel: emoticonFilterModel,
                        emoticonType: root.emoticonType
                    }, {
                        title: root.emoticonType === EmoticonFormGroup.Emojis ? i18nc("@title", "Edit Emoji") : i18nc("@title", "Edit Sticker")
                    })

                    contentItem: ColumnLayout {
                        Image {
                            source: stickerDelegate.url
                            Layout.fillWidth: true
                            sourceSize.height: parent.width * 0.8
                            fillMode: Image.PreserveAspectFit
                            autoTransform: true
                            Primitives.Icon {
                                source: root.emoticonType === EmoticonFormGroup.Emojis ? "preferences-desktop-emoticons" : "stickers"
                                anchors.fill: parent
                                visible: parent.status !== Image.Ready
                            }
                        }
                        QQC2.Label {
                            id: descriptionLabel
                            text: stickerDelegate.body ?? i18nc("As in 'This sticker/emoji has no description'", "No Description")
                            horizontalAlignment: Qt.AlignHCenter
                            Layout.fillWidth: true
                            wrapMode: Text.Wrap
                            maximumLineCount: 2
                            elide: Text.ElideRight
                        }
                    }
                    QQC2.Button {
                        icon.name: "edit-delete"
                        anchors.top: parent.top
                        anchors.right: parent.right
                        anchors.margins: Platform.Units.smallSpacing
                        z: 2
                        onClicked: stickerModel.deleteEmoticon(emoticonFilterModel.mapToSource(emoticonFilterModel.index(stickerDelegate.index, 0)).row)
                    }

                    background: Rectangle {
                        color: Platform.Theme.textColor
                        opacity: stickerDelegate.hovered || stickerDelegate.down ? (stickerDelegate.down ? 0.1 : 0.05) : 0
                        readonly property bool first: stickerDelegate.index = 0
                        readonly property bool last: root.parent.children[root.parent.children.length - 1] === root
                        radius: Platform.Units.cornerRadius
                        Behavior on opacity {
                            OpacityAnimator {
                                duration: Platform.Units.longDuration
                                easing.type: Easing.InOutQuad
                            }
                        }
                    }
                }
            }
            QQC2.ItemDelegate {
                id: addDelegate
                width: stickerFlow.width / 4
                height: width
                leftInset: 0
                rightInset: 0
                topInset: 0
                bottomInset: 0
                onClicked: (root.KirigamiLayouts.PageStack.pageStack as KirigamiControls.PageRow).pushDialogLayer(emoticonEditorPage, {
                    description: "",
                    index: -1,
                    url: "",
                    shortcode: "",
                    model: stickerModel,
                    proxyModel: emoticonFilterModel,
                    newEmoticon: true,
                    emoticonType: root.emoticonType
                }, {
                    title: root.emoticonType === EmoticonFormGroup.Emojis ? i18nc("@title", "Add Emoji") : i18nc("@title", "Add Sticker")
                })
                contentItem: ColumnLayout {
                    spacing: 0
                    Primitives.Icon {
                        source: "list-add"
                        Layout.fillWidth: true
                    }
                    QQC2.Label {
                        text: root.emoticonType === EmoticonFormGroup.Emojis ? i18n("Add Emoji") : i18n("Add Sticker")
                        horizontalAlignment: Qt.AlignHCenter
                        Layout.fillWidth: true
                    }
                }
                background: Rectangle {
                    color: Platform.Theme.textColor
                    opacity: addDelegate.hovered || addDelegate.down ? (addDelegate.down ? 0.1 : 0.05) : 0
                    readonly property bool first: addDelegate.index = 0
                    readonly property bool last: root.parent.children[root.parent.children.length - 1] === root
                    radius: Platform.Units.cornerRadius
                    Behavior on opacity {
                        OpacityAnimator {
                            duration: Platform.Units.longDuration
                            easing.type: Easing.InOutQuad
                        }
                    }
                }
            }
        }
    }

    Component {
        id: emoticonEditorPage
        EmoticonEditorPage {}
    }
}
