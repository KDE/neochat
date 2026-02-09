// SPDX-FileCopyrightText: 2020 Tobias Fella <tobias.fella@kde.org>
// SPDX-License-Identifier: GPL-2.0-or-later

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import QtQuick.Window

import org.kde.kirigami.platform as Platform
import org.kde.kirigami.controls as KControls
import org.kde.kirigami.layouts as KLayouts
import org.kde.kirigami.forms as Forms
import org.kde.kirigamiaddons.labs.components as KirigamiComponents

import org.kde.neochat

KControls.ScrollablePage {
    id: root

    property NeoChatConnection initialAccount

    title: i18nc("@title:window", "Accounts")

    Component.onCompleted: if (initialAccount) {
        intialAccountTimer.restart()
    }

    Timer {
        id: intialAccountTimer
        interval: 10
        running: false
        onTriggered: (root.KLayouts.PageStack.pageStack as KControls.PageRow).layers.push(Qt.createComponent('org.kde.neochat.settings', 'AccountEditorPage'), {
            connection: root.initialAccount
        }, {
            title: i18n("Account editor")
        })
    }

    Forms.Form{
        Forms.FormGroup {
            title: i18nc("@title:group", "Accounts")
            Repeater {
                model: AccountRegistry
                delegate: Forms.FormAction {
                    id: accountDelegate
                    required property NeoChatConnection connection
                    action: QQC2.Action {
                        text: i18nc("@action:button", "Ignore")
                        onTriggered: (root.KLayouts.PageStack.pageStack as KControls.PageRow).layers.push(Qt.createComponent('org.kde.neochat.settings', 'AccountEditorPage'), {
                            connection: accountDelegate.connection
                        }, {
                            title: i18n("Account editor")
                        })
                    }
                    contentItem: RowLayout {
                        Layout.fillWidth: true
                        KirigamiComponents.Avatar {
                            name: accountDelegate.connection.localUser.displayName
                            // Note: User::avatarUrl does not set user_id, and thus cannot be used directly here. Hence the makeMediaUrl.
                            source: accountDelegate.connection.localUser.avatarUrl.toString().length > 0 ? accountDelegate.connection.makeMediaUrl(accountDelegate.connection.localUser.avatarUrl) : ""

                            Layout.rightMargin: Platform.Units.largeSpacing
                            implicitWidth: Platform.Units.iconSizes.medium
                            implicitHeight: Platform.Units.iconSizes.medium
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: Platform.Units.smallSpacing

                            QQC2.Label {
                                Layout.fillWidth: true
                                text: accountDelegate.connection.localUser.displayName
                                textFormat: Text.PlainText
                                elide: Text.ElideRight
                                wrapMode: Text.Wrap
                                maximumLineCount: 2
                                color: Platform.Theme.textColor
                            }

                            QQC2.Label {
                                Layout.fillWidth: true
                                text: accountDelegate.connection.localUserId
                                color: Platform.Theme.disabledTextColor
                                font: Platform.Theme.smallFont
                                elide: Text.ElideRight
                            }
                        }

                        QQC2.ToolButton {
                            text: i18n("Logout…")
                            icon.name: "im-kick-user"
                            onClicked: (confirmLogoutDialogComponent.createObject(root.QQC2.Overlay.overlay) as ConfirmLogoutDialog).open()
                        }

                        Component {
                            id: confirmLogoutDialogComponent
                            ConfirmLogoutDialog {
                                connection: accountDelegate.connection
                                onAccepted: {
                                    if (AccountRegistry.accountCount === 1) {
                                        root.Window.window.close();
                                    }
                                }
                            }
                        }
                    }
                }
            }
            Forms.FormSeparator {}
            Forms.FormAction {
                visible: root.initialAccount.inKDESession()
                action: QQC2.Action {
                    text: i18n("Add Account")
                    icon.name: "list-add"
                    onTriggered: (root.KLayouts.PageStack.pageStack as KControls.PageRow).pushDialogLayer(Qt.createComponent('org.kde.neochat.login', 'WelcomePage'), { showSettings: false })
                }
            }
        }
    }

    property Connections connections: Connections {
        target: Controller
        function onConnectionAdded() {
            if ((root.KLayouts.PageStack.pageStack as KControls.PageRow).layers.depth > 2) {
                (root.KLayouts.PageStack.pageStack as KControls.PageRow).layers.pop();
            }
        }
    }
}
