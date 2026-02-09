// SPDX-FileCopyrightText: 2023 Tobias Fella <tobias.fella@kde.org>
// SPDX-License-Identifier: GPL-2.0-or-later

pragma ComponentBehavior: Bound

import QtCore as Core
import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import QtQuick.Window

import org.kde.kirigami.platform as Platform
import org.kde.kirigami.primitives as Primitives
import org.kde.kirigami.controls as KControls
import org.kde.kirigami.forms as Forms

import org.kde.neochat

KControls.ScrollablePage {
    id: root

    required property string description
    required property string index
    required property string url
    required property string shortcode
    required property var model
    required property var proxyModel
    property bool newEmoticon: false
    required property var emoticonType

    title: emoticonType === EmoticonFormGroup.Stickers ? (newEmoticon ? i18nc("@title:window", "Add Sticker") : i18nc("@title:window", "Edit Sticker")) : (newEmoticon ? i18nc("@title:window", "Add Emoji") : i18nc("@title:window", "Edit Emoji"))

    Forms.Form {
        Forms.FormGroup {
            title: root.emoticonType === EmoticonFormGroup.Stickers ? i18nc("@info:group", "Sticker") : i18nc("@info:group", "Emoji")

            Forms.FormEntry {
                contentItem: Item {
                    Layout.fillWidth: true
                    implicitWidth: Math.max(image.implicitWidth, Platform.Units.gridUnit * 4)
                    implicitHeight: Math.max(image.implicitHeight, Platform.Units.gridUnit * 4)
                    Image {
                        id: image
                        anchors.top: parent.top
                        anchors.bottom: parent.bottom
                        anchors.horizontalCenter: parent.horizontalCenter
                        source: root.url
                        sourceSize.width: Platform.Units.gridUnit * 4
                        sourceSize.height: Platform.Units.gridUnit * 4
                    }
                    Primitives.Icon {
                        id: defaultIcon
                        anchors.top: parent.top
                        anchors.bottom: parent.bottom
                        anchors.horizontalCenter: parent.horizontalCenter
                        implicitWidth: Platform.Units.gridUnit * 4
                        implicitHeight: Platform.Units.gridUnit * 4
                        source: root.emoticonType === EmoticonFormGroup.Stickers ? "stickers" : "preferences-desktop-emoticons"
                        visible: image.status !== Image.Ready
                    }
                    QQC2.Button {
                        icon.name: "edit-entry"
                        anchors.right: defaultIcon.visible ? defaultIcon.right : image.right
                        anchors.bottom: defaultIcon.visible ? defaultIcon.bottom : image.bottom
                        onClicked: mouseArea.clicked()
                        text: image.source !== "" ? i18n("Change Image") : i18n("Set Image")
                        QQC2.ToolTip.text: text
                        QQC2.ToolTip.visible: hovered
                        QQC2.ToolTip.delay: Platform.Units.toolTipDelay
                        display: QQC2.Button.IconOnly
                    }
                    MouseArea {
                        id: mouseArea
                        anchors.fill: parent
                        property var fileDialog: null
                        cursorShape: Qt.PointingHandCursor

                        onClicked: {
                            if (fileDialog != null) {
                                return;
                            }
                            fileDialog = root.openFileDialog.createObject(QQC2.Overlay.overlay);
                            fileDialog.chosen.connect(function (receivedSource) {
                                mouseArea.fileDialog = null;
                                if (!receivedSource) {
                                    return;
                                }
                                parent.source = receivedSource;
                            });
                            fileDialog.onRejected.connect(function () {
                                mouseArea.fileDialog = null;
                            });
                            fileDialog.open();
                        }
                    }
                }
            }
            Forms.FormEntry {
                id: shortcodeField
                title: i18n("Shortcode:")
                clickEnabled: false
                fullWidth: true
                contentItem: QQC2.TextField {
                    Layout.fillWidth: true
                    Accessible.name: shortcodeField.title
                    onTextChanged: root.shortcode = text
                }
            }
            Forms.FormEntry {
                id: descriptionField
                title: i18n("Description:")
                clickEnabled: false
                fullWidth: true
                contentItem: QQC2.TextField {
                    Layout.fillWidth: true
                    Accessible.name: descriptionField.title
                    onTextChanged: root.description = text
                }
            }
            Forms.FormSeparator {}
            Forms.FormAction {
                enabled: !root.newEmoticon || (image.source.toString().length > 0 && root.shortcode && root.description)
                action: QQC2.Action {
                    text: i18n("Save")
                    icon.name: "document-save"
                    onTriggered: {
                        if (root.newEmoticon) {
                            root.model.addEmoticon(image.source, root.shortcode, root.description, root.emoticonType === EmoticonFormGroup.Stickers ? "sticker" : "emoticon");
                        } else {
                            if (root.description !== root.description) {
                                root.model.setEmoticonBody(root.proxyModel.mapToSource(root.proxyModel.index(root.model.index, 0)).row, root.description);
                            }
                            if (root.shortcode !== root.shortcode) {
                                root.model.setEmoticonShortcode(root.proxyModel.mapToSource(root.proxyModel.index(root.model.index, 0)).row, root.shortcode);
                            }
                            if (image.source + "" !== root.url) {
                                root.model.setEmoticonImage(root.proxyModel.mapToSource(root.proxyModel.index(root.model.index, 0)).row, image.source);
                            }
                        }
                        root.closeDialog();
                    }
                }
            }
        }
    }

    property Component openFileDialog: Component {
        OpenFileDialog {
            currentFolder: Core.StandardPaths.standardLocations(Core.StandardPaths.PicturesLocation)[0]
            parentWindow: root.Window.window
        }
    }
}
