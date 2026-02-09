// SPDX-FileCopyrightText: 2022 James Graham <james.h.graham@protonmail.com>
// SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts

import org.kde.kirigami.platform as Platform
import org.kde.kirigami.forms as Forms

import org.kde.neochat

Forms.Form {
    id: root

    required property NeoChatConnection connection

    Forms.FormGroup {
        title: i18n("Server Capabilities")
        Forms.FormEntry {
            subtitle: root.connection.canChangePassword
            contentItem: QQC2.Label {
                Layout.fillWidth: true
                text: i18n("Can change password")
            }
        }
    }
    Forms.FormGroup {
        title: i18n("Default Room Version")
        Forms.FormEntry {
            contentItem: QQC2.Label {
                Layout.fillWidth: true
                text: root.connection.defaultRoomVersion
            }
        }
    }
    Forms.FormGroup {
        title: i18n("Available Room Versions")
        Repeater {
            model: root.connection.getSupportedRoomVersions()

            delegate: Forms.FormEntry {
                id: versionDelegate
                required property var modelData
                contentItem: RowLayout {
                    QQC2.Label {
                        Layout.fillWidth: true
                        text: versionDelegate.modelData.id
                    }
                    QQC2.Label {
                        text: versionDelegate.modelData.status
                        color: Platform.Theme.disabledTextColor
                    }
                }
            }
        }
    }
}
