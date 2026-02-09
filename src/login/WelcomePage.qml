// SPDX-FileCopyrightText: 2020 Tobias Fella <tobias.fella@kde.org>
// SPDX-License-Identifier: GPL-2.0-or-later

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts

import org.kde.kirigami.platform as Platform
import org.kde.kirigami.primitives as Primitives
import org.kde.kirigami.controls as KirigamiControls
import org.kde.kirigami.layouts as KirigamiLayouts
import org.kde.kirigami.forms as Forms
import org.kde.kirigamiaddons.labs.components as KirigamiComponents

import org.kde.neochat
import org.kde.neochat.settings

KirigamiControls.Page {
    id: root

    property bool showExisting: false
    property bool _showExisting: showExisting && root.currentStepString === root.initialStep
    property bool showSettings: _showExisting
    property alias currentStep: module.item
    property string currentStepString: initialStep
    property string initialStep: "LoginRegister"

    signal connectionChosen

    title: i18n("Welcome")
    globalToolBarStyle: KirigamiControls.ApplicationHeaderStyle.None

    header: QQC2.Control {
        topPadding: 0
        bottomPadding: 0
        leftPadding: 0
        rightPadding: 0

        contentItem: ColumnLayout {
            spacing: 0

            Primitives.Separator {
                Layout.fillWidth: true
            }

            KirigamiControls.InlineMessage {
                id: headerMessage
                type: KirigamiControls.MessageType.Error
                showCloseButton: true
                visible: false

                Layout.fillWidth: true
                Layout.margins: Platform.Units.largeSpacing
            }
        }
    }

    contentItem: Item {
        Forms.Form {
            anchors {
                left: parent.left
                right: parent.right
                verticalCenter: parent.verticalCenter
            }

            Primitives.Icon {
                Layout.alignment: Qt.AlignHCenter
                source: "org.kde.neochat"
                implicitWidth: Math.round(Platform.Units.iconSizes.huge * 1.5)
                implicitHeight: Math.round(Platform.Units.iconSizes.huge * 1.5)
            }
            KirigamiControls.Heading {
                Layout.alignment: Qt.AlignHCenter
                text: i18n("NeoChat")
            }
            Forms.FormGroup {
                visible: (loadedAccounts.count > 0 || loadingAccounts.count > 0) && root._showExisting
                title: i18nc("@title", "Continue with an existing account")
                Repeater {
                    id: loadedAccounts
                    model: AccountRegistry
                    delegate: Forms.FormEntry {
                        id: accountDelegate
                        required property string userId
                        required property NeoChatConnection connection
                        subtitle: connection.localUser.id
                        clickEnabled: true
                        leadingItems: KirigamiComponents.Avatar {
                            name: accountLabel.text
                            // Note: User::avatarUrl does not set user_id, and thus cannot be used directly here. Hence the makeMediaUrl.
                            source: accountDelegate.connection.localUser.avatarUrl.toString().length > 0 ? accountDelegate.connection.makeMediaUrl(accountDelegate.connection.localUser.avatarUrl) : ""
                            implicitWidth: Platform.Units.iconSizes.medium
                            implicitHeight: Platform.Units.iconSizes.medium
                            onColorChanged: console.warn(name, color)
                        }
                        contentItem: QQC2.Label {
                            id: accountLabel
                            Layout.fillWidth: true
                            text: QmlUtils.escapeString(accountDelegate.connection.localUser.displayName)
                        }
                        trailingItems: RowLayout {
                            Primitives.Icon {
                                implicitWidth: Platform.Units.iconSizes.smallMedium
                                implicitHeight: Platform.Units.iconSizes.smallMedium
                                source: LayoutMirroring.enabled === Qt.RightToLeft ? "arrow-left-symbolic" : "arrow-right-symbolic";
                            }
                            QQC2.ToolButton {
                                Layout.preferredHeight: Platform.Units.gridUnit * 2
                                text: i18nc("@action:button", "Log out of this account")
                                icon.name: "im-kick-user"
                                display: QQC2.Button.IconOnly

                                onClicked: (Qt.createComponent("org.kde.neochat", "ConfirmLogoutDialog").createObject(root.QQC2.Overlay.overlay, {connection: accountDelegate.connection}) as ConfirmLogoutDialog).open()

                                QQC2.ToolTip.text: text
                                QQC2.ToolTip.visible: hovered
                                QQC2.ToolTip.delay: Platform.Units.toolTipDelay
                            }
                        }
                        onClicked: {
                            Controller.activeConnection = accountDelegate.connection;
                            root.connectionChosen();
                        }
                    }
                }
                Repeater {
                    id: loadingAccounts
                    model: Controller.accountsLoading
                    delegate: Forms.FormEntry {
                        id: loadingAccountDelegate
                        required property string modelData
                        clickEnabled: true
                        leadingItems: QQC2.BusyIndicator {
                            implicitWidth: Platform.Units.iconSizes.medium
                            implicitHeight: Platform.Units.iconSizes.medium
                        }
                        contentItem: QQC2.Label {
                            Layout.fillWidth: true
                            text: i18nc("As in 'this account is still loading'", "%1 (loading)", loadingAccountDelegate.modelData)
                        }
                        trailingItems: RowLayout {
                            Primitives.Icon {
                                implicitWidth: Platform.Units.iconSizes.smallMedium
                                implicitHeight: Platform.Units.iconSizes.smallMedium
                                source: LayoutMirroring.enabled === Qt.RightToLeft ? "arrow-left-symbolic" : "arrow-right-symbolic";
                            }
                            QQC2.ToolButton {
                                Layout.preferredHeight: Platform.Units.gridUnit * 2
                                text: i18nc("@action:button", "Log out of this account")
                                icon.name: "im-kick-user"
                                display: QQC2.Button.IconOnly

                                onClicked: Controller.removeConnection(loadingAccountDelegate.modelData)

                                QQC2.ToolTip.text: text
                                QQC2.ToolTip.visible: hovered
                                QQC2.ToolTip.delay: Platform.Units.toolTipDelay
                            }
                        }
                    }
                    onCountChanged: {
                        if (loadingAccounts.count === 0 && loadedAccounts.count === 1 && root.showExisting) {
                            Controller.activeConnection = AccountRegistry.data(AccountRegistry.index(0, 0), 257);
                            root.connectionChosen();
                        }
                    }
                }
            }
            Loader {
                id: module
                Layout.fillWidth: true
                sourceComponent: Qt.createComponent('org.kde.neochat.login', root.initialStep)

                Connections {
                    id: stepConnections
                    target: root.currentStep

                    function onProcessed(nextStep: string): void {
                        module.source = nextStep + ".qml";
                        root.currentStepString = nextStep;
                        headerMessage.text = "";
                        headerMessage.visible = false;
                        if (!(root.currentStep as LoginStep).noControls) {
                            (root.currentStep as LoginStep).forceActiveFocus();
                        } else {
                            continueEntry.forceActiveFocus();
                        }
                    }

                    function onShowMessage(message: string): void {
                        headerMessage.text = message;
                        headerMessage.visible = true;
                        headerMessage.type = KirigamiControls.MessageType.Information;
                    }

                    function onClearError(): void {
                        headerMessage.text = "";
                        headerMessage.visible = false;
                    }

                    function onCloseDialog(): void {
                        root.KirigamiLayouts.PageStack.closeDialog();
                    }
                }

                Connections {
                    target: Registration

                    function onNextStepChanged() {
                        if (Registration.nextStep === "m.login.recaptcha") {
                            stepConnections.onProcessed("Captcha");
                        }
                        if (Registration.nextStep === "m.login.registration_token") {
                            stepConnections.onProcessed("RegistrationToken");
                        }
                        if (Registration.nextStep === "m.login.terms") {
                            stepConnections.onProcessed("Terms");
                        }
                        if (Registration.nextStep === "m.login.email.identity") {
                            stepConnections.onProcessed("Email");
                        }
                    }
                }
                Connections {
                    target: LoginHelper

                    function onLoginErrorOccurred(message) {
                        headerMessage.text = message;
                        headerMessage.visible = message.length > 0;
                        headerMessage.type = KirigamiControls.MessageType.Error;
                    }
                }
            }
            Forms.FormGroup {
                id: bottomGroup
                readonly property bool continueVisible: (root.currentStep as LoginStep).nextAction
                readonly property bool previousVisible: (root.currentStep as LoginStep).previousAction
                visible: continueVisible || previousVisible || root.showSettings
                Forms.FormAction {
                    id: continueEntry
                    visible: bottomGroup.continueVisible
                    enabled: (root.currentStep as LoginStep).nextAction ? (root.currentStep as LoginStep).nextAction.enabled : false
                    action: QQC2.Action {
                        text: (root.currentStep as LoginStep).nextAction && (root.currentStep as LoginStep).nextAction.text ? (root.currentStep as LoginStep).nextAction.text : i18nc("@action:button", "Continue")
                        onTriggered: (root.currentStep as LoginStep).nextAction.trigger()
                    }
                }
                Forms.FormSeparator {
                    id: continueSeparator
                    visible: continueEntry.visible && (previousEntry.visible || settingEntry.visible)
                }
                Forms.FormAction {
                    id: previousEntry
                    visible: bottomGroup.previousVisible
                    enabled: (root.currentStep as LoginStep).previousAction ? (root.currentStep as LoginStep).previousAction.enabled : false
                    action: QQC2.Action {
                        text: i18nc("@action:button", "Go Back")
                        onTriggered: (root.currentStep as LoginStep).previousAction.trigger()
                    }
                    triggerIcon.name: "go-previous-symbolic"
                }
                Forms.FormSeparator {
                    visible: settingEntry.visible && previousEntry.visible
                }
                Forms.FormAction {
                    id: settingEntry
                    visible: root.showSettings
                    action: QQC2.Action {
                        text: i18nc("@action:button", "Settings")
                        icon.name: "settings-configure"
                        onTriggered: NeoChatSettingsView.open()
                    }
                }
            }
        }
    }

    Component.onCompleted: {
        LoginHelper.init();
        (root.currentStep as LoginStep).forceActiveFocus();
        Registration.username = "";
        Registration.password = "";
        Registration.email = "";
    }
}
