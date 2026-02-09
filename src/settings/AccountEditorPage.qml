// SPDX-FileCopyrightText: 2020 Tobias Fella <tobias.fella@kde.org>
// SPDX-FileCopyrightText: 2022 Carl Schwan <carl@carlschwan.eu>
// SPDX-License-Identifier: GPL-2.0-or-later

import QtCore as Core
import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import QtQuick.Window

import org.kde.kirigami.platform as Platform
import org.kde.kirigami.controls as KControls
import org.kde.kirigami.dialogs as KDialogs
import org.kde.kirigami.forms as Forms
import org.kde.kirigamiaddons.components as KirigamiComponents

import org.kde.neochat

KControls.ScrollablePage {
    id: root

    title: i18nc("@title:window", "Edit Account")
    property NeoChatConnection connection
    readonly property bool hasUnsavedChanges: root.connection.localUser.displayName !== name.text
        || avatar.source !== avatar.findOriginalAvatarUrl()
        || timezoneField !== timezoneLabel.textValue;
    property string timezoneField: root.connection.profileField("m.tz")

    function resetChanges(): void {
        name.text = root.connection ? root.connection.localUser.displayName : "";
        avatar.source = avatar.findOriginalAvatarUrl();
        timezoneLabel.currentIndex = timezoneLabel.model.indexOfValue(root.connection.profileField("m.tz"));
        timezoneLabel.updateTextValue(timezoneLabel.currentIndex);
    }

    function saveChanges(): void {
        if (avatar.source !== avatar.findOriginalAvatarUrl() && !root.connection.setAvatar(avatar.source)) {
            (root.Window.window as KControls.ApplicationWindow).showPassiveNotification(i18nc("@info", "New avatar could not be set."));
        }
        if (root.connection.localUser.displayName !== name.text) {
            root.connection.localUser.rename(name.text);
        }
        if (root.connection.profileField("m.tz") !== timezoneLabel.textValue) {
            root.connection.setProfileField("m.tz", timezoneLabel.textValue);
            timezoneField = root.connection.profileField("m.tz"); // Update binding
        }
    }

    function checkForUnsavedChanges(): bool {
        if (root.hasUnsavedChanges) {
            resetChangesDialog.open();
            return true;
        }
        return false;
    }

    onBackRequested: event => {
        if (checkForUnsavedChanges(event)) {
            event.accepted = true; // Prevent the page from popping
        }
    }

    Connections {
        target: root.Window.window

        function onClosing(event): void {
            if (root.checkForUnsavedChanges(event)) {
                event.accepted = false; // Prevent the window from closing
            }
        }
    }

    actions: [
        QQC2.Action {
            text: i18nc("@action:button", "Reset Changes")
            icon.name: "edit-reset-symbolic"
            enabled: root.hasUnsavedChanges
            onTriggered: root.resetChanges()
        },
        QQC2.Action {
            text: i18nc("@action:button Save changes to user", "Save")
            icon.name: "document-save-symbolic"
            enabled: root.hasUnsavedChanges
            onTriggered: root.saveChanges()
        }
    ]

    KDialogs.PromptDialog {
        id: resetChangesDialog

        parent: root.QQC2.Overlay.overlay
        preferredWidth: Platform.Units.gridUnit * 24

        title: i18nc("@title:dialog Apply unsaved settings", "Apply Settings")
        subtitle: i18nc("@info", "There are unsaved changes to user information. Apply the changes or discard them?")

        standardButtons: QQC2.Dialog.Cancel

        footer: QQC2.DialogButtonBox {
            QQC2.Button {
                text: i18nc("@action:button As in 'Remove this device'", "Apply")
                icon.name: "dialog-ok-apply"

                onClicked: {
                    root.saveChanges();
                    resetChangesDialog.close();
                }

                QQC2.DialogButtonBox.buttonRole: QQC2.DialogButtonBox.ApplyRole
            }

            QQC2.Button {
                text: i18nc("@action:button As in 'Remove this device'", "Reset")
                icon.name: "edit-reset-symbolic"

                onClicked: {
                    root.resetChanges();
                    resetChangesDialog.close();
                }

                QQC2.DialogButtonBox.buttonRole: QQC2.DialogButtonBox.ResetRole
            }
        }
    }

    Component.onCompleted: resetChanges()

    Forms.Form {
        KirigamiComponents.AvatarButton {
            id: avatar

            property OpenFileDialog fileDialog: null

            Layout.alignment: Qt.AlignHCenter | Qt.AlignVCenter
            Layout.topMargin: Platform.Units.largeSpacing

            // Square button
            implicitWidth: Platform.Units.gridUnit * 5
            implicitHeight: implicitWidth

            padding: 0

            name: root.connection.localUser.displayName

            function findOriginalAvatarUrl(): string {
                return root.connection && (root.connection.localUser.avatarUrl.toString().length > 0 ? root.connection.makeMediaUrl(root.connection.localUser.avatarUrl) : "");
            }

            onClicked: {
                if (fileDialog) {
                    return;
                }
                fileDialog = openFileDialog.createObject(this);
                fileDialog.chosen.connect(receivedSource => {
                    if (!receivedSource) {
                        return;
                    }
                    source = receivedSource;
                });
                fileDialog.open();
            }

            QQC2.Button {
                anchors {
                    bottom: parent.bottom
                    right: parent.right
                }
                visible: avatar.source.toString().length === 0
                icon.name: "cloud-upload"
                text: i18n("Upload new avatar")
                display: QQC2.AbstractButton.IconOnly

                onClicked: parent.clicked()

                QQC2.ToolTip.text: text
                QQC2.ToolTip.visible: hovered
                QQC2.ToolTip.delay: Platform.Units.toolTipDelay
            }

            QQC2.Button {
                anchors {
                    bottom: parent.bottom
                    right: parent.right
                }
                visible: avatar.source.toString().length !== 0
                icon.name: "edit-clear"
                text: i18n("Remove current avatar")
                display: QQC2.AbstractButton.IconOnly

                onClicked: avatar.source = ""

                QQC2.ToolTip.text: text
                QQC2.ToolTip.visible: hovered
                QQC2.ToolTip.delay: Platform.Units.toolTipDelay
            }
            Component {
                id: openFileDialog

                OpenFileDialog {
                    currentFolder: Core.StandardPaths.standardLocations(Core.StandardPaths.PicturesLocation)[0]
                    parentWindow: root.Window.window

                    onAccepted: destroy()
                    onRejected: destroy()
                }
            }
        }
        Forms.FormGroup {
            title: i18nc("@title:group", "User Information")
            Forms.FormEntry {
                id: nameField
                title: i18n("Display Name:")
                clickEnabled: false
                fullWidth: true
                contentItem: QQC2.TextField {
                    id: name
                    Layout.fillWidth: true
                    Accessible.name: nameField.title
                }
            }
            Forms.FormSeparator {}
            Forms.FormEntry {
                subtitle: root.connection.localUserId
                contentItem: QQC2.Label {
                    Layout.fillWidth: true
                    text: i18nc("@info:label", "User ID")
                }
                trailingItems: QQC2.Button {
                    text: i18nc("@action:button", "Copy user ID to clipboard")
                    icon.name: "edit-copy"
                    display: QQC2.AbstractButton.IconOnly

                    onClicked: {
                        Clipboard.saveText(root.connection.localUserId);
                    }

                    QQC2.ToolTip.text: text
                    QQC2.ToolTip.delay: Platform.Units.toolTipDelay
                    QQC2.ToolTip.visible: hovered
                }
            }
            Forms.FormSeparator {}
            Forms.FormEntry {
                visible: root.connection.supportsProfileFields
                enabled: root.connection.profileFieldWritable("m.tz")
                title: i18nc("@label:combobox", "Timezone:")
                fullWidth: true
                clickEnabled: Platform.Settings.isMobile
                contentItem: QQC2.ComboBox {
                    id: timezoneLabel
                    property string textValue: root.connection ? root.connection.profileField("m.tz") : ""
                    Layout.fillWidth: true
                    textRole: "display"
                    valueRole: "display"
                    model: TimeZoneModel {}
                    onActivated: index => updateTextValue(index)

                    function updateTextValue(index: int): void {
                        // "Prefer not to say" choice clears it.
                        if (index === 0) {
                            textValue = "";
                            return;
                        }

                        // Otherwise, set it to the text value which is the IANA identifier
                        textValue = timezoneLabel.currentValue;
                    }
                }
            }
        }
        Forms.FormGroup {
            visible: root.connection.accountManagementUri.length === 0
            title: i18nc("@title:group", "Password")
            Forms.FormEntry {
                visible: root.connection !== undefined && root.connection.canChangePassword === false
                contentItem: QQC2.Label {
                    Layout.fillWidth: true
                    text: i18nc("@info", "Your server doesn't support changing your password")
                }
            }
            Forms.FormSeparator {
                visible: root.connection !== undefined && root.connection.canChangePassword === false
            }
            Forms.FormEntry {
                enabled: root.connection !== undefined && root.connection.canChangePassword !== false
                title: i18nc("@label:textbox", "Current Password:")
                clickEnabled: false
                fullWidth: true
                contentItem: KControls.PasswordField {
                    id: currentPassword
                    Layout.fillWidth: true
                }
            }
            Forms.FormSeparator {}
            Forms.FormEntry {
                enabled: root.connection !== undefined && root.connection.canChangePassword !== false
                title: i18nc("@label:textbox", "New Password:")
                clickEnabled: false
                fullWidth: true
                contentItem: KControls.PasswordField {
                    id: newPassword
                    Layout.fillWidth: true
                }
            }
            Forms.FormSeparator {}
            Forms.FormEntry {
                enabled: root.connection !== undefined && root.connection.canChangePassword !== false
                title: i18nc("@label:textbox", "Confirm New Password:")
                clickEnabled: false
                fullWidth: true
                contentItem: KControls.PasswordField {
                    id: confirmPassword
                    Layout.fillWidth: true
                    onTextChanged: if (newPassword.text !== confirmPassword.text && confirmPassword.text.length > 0) {
                        confirmPassword.status = KControls.MessageType.Error;
                        confirmPassword.statusMessage = i18nc("@info", "Passwords don't match");
                    } else {
                        confirmPassword.status = KControls.MessageType.Information;
                        confirmPassword.statusMessage = '';
                    }
                }
            }
            Forms.FormSeparator {}
            Forms.FormAction {
                enabled: currentPassword.text.length > 0 && newPassword.text.length > 0 && confirmPassword.text.length > 0 && newPassword.text === confirmPassword.text
                action: QQC2.Action {
                    text: i18n("Save")
                    icon.name: "document-save-symbolic"
                    onTriggered: {
                        if (newPassword.text === confirmPassword.text) {
                            root.connection.changePassword(currentPassword.text, newPassword.text);
                        }
                    }
                }
            }
        }
        ThreePIdCard {
            visible: root.connection.accountManagementUri.length === 0
            connection: root.connection
            title: i18nc("@title:group", "Email Addresses")
            medium: "email"
        }
        Forms.FormGroup {
            visible: root.connection.accountManagementUri.length === 0
            title: i18nc("@title:group", "Identity Server")
            IdentityServerDelegate {
                connection: root.connection
            }
        }
        Forms.FormGroup {
            visible: root.connection.accountManagementUri.length > 0
            title: i18nc("@title:group", "Account Management")
            Forms.FormAction {
                triggerIcon.name: LayoutMirroring.enabled ? "open-link-symbolic-rtl" : "open-link-symbolic"
                action: QQC2.Action {
                    text: i18nc("@info", "Manage Account")
                    onTriggered: Qt.openUrlExternally(root.connection.accountManagementUri)
                }
            }
        }
        Forms.FormGroup {
            visible: root.connection.accountManagementUri.length === 0
            Forms.FormAction {
                action: QQC2.Action {
                    text: i18nc("@action:button", "Deactivate Account…")
                    icon.name: "trash-empty-symbolic"
                    onTriggered: {
                        const component = Qt.createComponent('org.kde.neochat', 'ConfirmDeactivateAccountDialog');
                        const dialog = component.createObject(QQC2.ApplicationWindow.window, {
                            connection: root.connection,
                        });
                        dialog.open();
                    }
                }
            }
        }
        Forms.FormGroup {
            title: i18nc("@title:group", "Server Information")
            Forms.FormEntry {
                subtitle: root.connection.homeserver
                contentItem: QQC2.Label {
                    Layout.fillWidth: true
                    text: i18n("Homeserver url")
                }
            }
            /* TODO but needs first some api in Quotient
            Forms.FormEntry {
                subtitle: root.connection.homeserver
                contentItem: QQC2.Label {
                    Layout.fillWidth: true
                    text: i18n("Server file upload limit")
                }
            }
            Forms.FormEntry {
                subtitle: root.connection.homeserver
                contentItem: QQC2.Label {
                    Layout.fillWidth: true
                    text: i18n("Server name")
                }
            }
            Forms.FormEntry {
                subtitle: root.connection.homeserver
                contentItem: QQC2.Label {
                    Layout.fillWidth: true
                    text: i18n("Server version")
                }
            }
            */
        }
    }

    data: Connections {
        target: root.connection
        function onPasswordStatus(status) {
            if (status === NeoChatConnection.Success) {
                confirmPassword.status = KControls.MessageType.Positive
                confirmPassword.statusMessage = i18nc("@info", "Password changed successfully");
            } else if (status === NeoChatConnection.Wrong) {
                confirmPassword.status = KControls.MessageType.Error
                confirmPassword.statusMessage = i18nc("@info", "Invalid password");
            } else {
                confirmPassword.status = KControls.MessageType.Error
                confirmPassword.statusMessage = i18nc("@info", "Unknown problem while trying to change password");
            }
        }
    }
}
