// SPDX-FileCopyrightText: 2026 Joshua Goins <josh@redstrate.com>
// SPDX-License-Identifier: GPL-3.0-only

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts

import org.kde.kirigami.platform as Platform
import org.kde.kirigami.primitives as Primitives
import org.kde.kirigami.controls as KirigamiControls
import org.kde.kirigami.dialogs as KDialog
import org.kde.kirigami.forms as Forms
import org.kde.kirigamiaddons.components as Components

import org.kde.neochat

KDialog.Dialog {
    id: root

    required property NeoChatConnection connection

    readonly property SupportController supportController: SupportController {
        connection: root.connection
    }
    readonly property bool hasSupportResources: supportController.supportPage.length > 0 || supportController.contacts.length > 0

    title: i18nc("@title Support information", "Support")
    width: Math.min(Platform.Units.gridUnit * 30, QQC2.ApplicationWindow.window.width)

    ColumnLayout {
        spacing: 0

        Forms.FormEntry {
            title: root.hasSupportResources ?
                i18nc("@info:label %1 is the domain of the server", "Official support resources provided by %1:", root.connection.domain)
                : i18nc("@info:label %1 is the domain of the server", "%1 has no support resources.", root.connection.domain)
        }
        Forms.FormSeparator {
            visible: openSupportPageDelegate.visible
        }
        Forms.FormAction {
            id: openSupportPageDelegate
            visible: root.supportController.supportPage.length > 0
            action: QQC2.Action {
                text: i18nc("@action:button Open support webpage", "Open Support")
                icon.name: "help-contents-symbolic"
                onTriggered: Qt.openUrlExternally(root.supportController.supportPage)
            }

            TapHandler {
                acceptedButtons: Qt.RightButton
                onTapped: {
                    const menuItem = menu.createObject(root) as Components.ConvergentContextMenu;
                    menuItem.popup(root.QQC2.Overlay.overlay);
                }
            }
            Component {
                id: menu
                Components.ConvergentContextMenu {
                    parent: root.QQC2.Overlay.overlay

                    QQC2.Action {
                        text: i18nc("@action:inmnenu", "Open Link")
                        icon.name: "edit-copy-symbolic"
                        onTriggered: Qt.openUrlExternally(root.supportController.supportPage);
                    }

                    QQC2.Action {
                        text: i18nc("@action:inmnenu", "Copy Link to Clipboard")
                        icon.name: "edit-copy-symbolic"
                        onTriggered: {
                            Clipboard.saveText()
                            const application = root.QQC2.ApplicationWindow.window as KirigamiControls.AbstractApplicationWindow;
                            if (application) {
                                application.showPassiveNotification(i18nc("@info:status", "Url copied to clipboard."))
                            }
                        }
                    }
                }
            }
        }
        Forms.FormSeparator {
            visible: root.supportController.contacts.length > 0
        }
        Repeater {
            model: root.supportController.contacts

            delegate: Forms.FormEntry {
                id: contactDelegate
                required property string role
                required property string matrixId
                required property string emailAddress
                Layout.fillWidth: true

                contentItem: RowLayout {
                    spacing: Platform.Units.largeSpacing
                    Primitives.Icon {
                        source: "user"
                    }
                    QQC2.Label {
                        text: {
                            // Translate known keys
                            if (contactDelegate.role === "m.role.admin") {
                                return i18nc("@info:label Adminstrator contact", "Admin")
                            } else if (contactDelegate.role === "m.role.security") {
                                return i18nc("@info:label Security contact", "Security")
                            }
                            return contactDelegate.role;
                        }
                        elide: Text.ElideRight

                        Layout.fillWidth: true
                    }
                    QQC2.ToolButton {
                        visible: contactDelegate.matrixId.length > 0
                        icon.name: "document-send-symbolic"

                        onClicked: {
                            root.close();
                            root.connection.requestDirectChat(contactDelegate.matrixId);
                        }

                        QQC2.ToolTip.delay: Platform.Units.toolTipDelay
                        QQC2.ToolTip.visible: hovered
                        QQC2.ToolTip.text: i18nc("@info:tooltip %1 is a Matrix ID", "Contact via Matrix (%1)", contactDelegate.matrixId)
                    }
                    QQC2.ToolButton {
                        visible: contactDelegate.emailAddress.length > 0
                        icon.name: "mail-sent-symbolic"

                        onClicked: Qt.openUrlExternally("mailto:%1".arg(contactDelegate.emailAddress))

                        QQC2.ToolTip.delay: Platform.Units.toolTipDelay
                        QQC2.ToolTip.visible: hovered
                        QQC2.ToolTip.text: i18nc("@info:tooltip %1 is an e-mail address", "Contact via e-mail (%1)", contactDelegate.emailAddress)
                    }
                }
            }
        }
    }
}
