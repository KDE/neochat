// SPDX-FileCopyrightText: 2022 Gary Wang <wzc782970009@gmail.com>
// SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts

import org.kde.kirigami.controls as KControls
import org.kde.kirigami.forms as Forms

import org.kde.neochat

KControls.ScrollablePage {
    id: root

    title: i18nc("@title:window", "Proxy")
    property int currentType
    property bool proxyConfigChanged: false

    Forms.Form {
        Forms.FormGroup {
            Forms.FormEntry {
                contentItem: QQC2.RadioButton {
                    text: i18n("System Default")
                    checked: root.currentType === 0
                    enabled: !NeoChatConfig.isProxyTypeImmutable
                    onToggled: {
                        root.currentType = 0
                    }
                }
            }
            Forms.FormEntry {
                contentItem: QQC2.RadioButton {
                    text: i18n("No Proxy")
                    checked: root.currentType === 3
                    enabled: !NeoChatConfig.isProxyTypeImmutable
                    onToggled: {
                        root.currentType = 3;
                    }
                }
            }
            Forms.FormEntry {
                contentItem: QQC2.RadioButton {
                    text: i18n("HTTP")
                    checked: root.currentType === 1
                    enabled: !NeoChatConfig.isProxyTypeImmutable
                    onToggled: {
                        root.currentType = 1
                    }
                }
            }
            Forms.FormEntry {
                contentItem: QQC2.RadioButton {
                    text: i18n("Socks5")
                    checked: root.currentType === 2
                    enabled: !NeoChatConfig.isProxyTypeImmutable
                    onToggled: {
                        root.currentType = 2
                    }
                }
            }
        }
        Forms.FormGroup {
            title: i18n("Proxy Settings")
            visible: root.currentType !== 0 && root.currentType !== 3
            Forms.FormEntry {
                title: i18n("Host:")
                contentItem: QQC2.TextField {
                    id: hostField
                    text: NeoChatConfig.proxyHost
                    inputMethodHints: Qt.ImhUrlCharactersOnly
                    onEditingFinished: {
                        root.proxyConfigChanged = true
                    }
                }
            }
            Forms.FormSeparator {}
            Forms.FormEntry {
                contentItem: RowLayout {
                    QQC2.Label {
                        text: i18n("Port")
                        Layout.fillWidth: true
                    }
                    QQC2.SpinBox {
                        id: portField
                        value: NeoChatConfig.proxyPort
                        from: 0
                        to: 65536
                        validator: IntValidator {bottom: portField.from; top: portField.to}
                        textFromValue: function(value, locale) {
                            return value // it will add a thousands separator if we don't do this, not sure why
                        }
                        onValueChanged: {
                            root.proxyConfigChanged = true
                        }
                    }
                }
            }
            Forms.FormSeparator {}
            Forms.FormEntry {
                title: i18n("User")
                contentItem: QQC2.TextField {
                    id: userField
                    text: NeoChatConfig.proxyUser
                    inputMethodHints: Qt.ImhUrlCharactersOnly
                    onEditingFinished: {
                        root.proxyConfigChanged = true
                    }
                }
            }
            Forms.FormSeparator {}
            Forms.FormEntry {
                title: i18n("Password:")
                contentItem: KControls.PasswordField {
                    id: passwordField
                    Layout.fillWidth: true
                    text: NeoChatConfig.proxyPassword
                    inputMethodHints: Qt.ImhUrlCharactersOnly
                    onEditingFinished: {
                        root.proxyConfigChanged = true
                    }
                }
            }
        }
    }

    footer: QQC2.ToolBar {
        height: visible ? implicitHeight : 0
        contentItem: RowLayout {
            Item {
                Layout.fillWidth: true
            }

            QQC2.Button  {
                text: i18n("Apply")
                icon.name: "dialog-ok-apply-symbolic"
                enabled: root.currentType !== NeoChatConfig.proxyType || root.proxyConfigChanged
                onClicked: {
                    NeoChatConfig.proxyType = root.currentType;
                    NeoChatConfig.proxyHost = hostField.text;
                    NeoChatConfig.proxyPort = portField.value;
                    NeoChatConfig.proxyUser = userField.text;
                    NeoChatConfig.proxyPassword = passwordField.text;
                    NeoChatConfig.save();
                    root.proxyConfigChanged = false;
                    ProxyController.setApplicationProxy();
                }
            }
        }
    }

    Component.onCompleted: {
        proxyConfigChanged = false; // Make doubly sure that stupid bindings haven't turned this on
        currentType = NeoChatConfig.proxyType;
    }
}
