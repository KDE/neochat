// SPDX-FileCopyrightText: 2020 - 2023 Tobias Fella <tobias.fella@kde.org>
// SPDX-FileCopyrightText: 2022 James Graham <james.h.graham@protonmail.com>
// SPDX-License-Identifier: GPL-2.0-or-later

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts

import org.kde.kirigami as Kirigami

import org.kde.neochat

Kirigami.ScrollablePage {
    id: root

    title: i18nc("@title:window", "Devices")

    background: Kirigami.PlaceholderMessage {
        text: i18n("Loading…")
        visible: !thisDeviceCard.visible
    }

    readonly property NeoChatConnection connection: Controller.activeConnection

    property DevicesModel devicesModel: DevicesModel {
        connection: root.connection
    }

    Kirigami.Form {
        DevicesCard {
            id: thisDeviceCard
            title: i18nc("@info:group", "This Device")
            type: DevicesModel.This
            showVerifyButton: false
            devicesModel: root.devicesModel

            Kirigami.FormSeparator {}
            Kirigami.FormEntry {
                visible: !root.connection.isVerifiedSession || NeoChatConfig.alwaysVerifyDevice
                clickEnabled: true
                leadingItems: Kirigami.Icon {
                    implicitWidth: Kirigami.Units.iconSizes.smallMedium
                    implicitHeight: Kirigami.Units.iconSizes.smallMedium
                    source: !root.connection.isVerifiedSession ? "security-low" : "security-high"
                }
                contentItem: QQC2.Label {
                    Layout.fillWidth: true
                    text: i18nc("@action:button", "Verify This Device")
                }
                onClicked: root.connection.startSelfVerification()
            }
        }
        DevicesCard {
            title: i18nc("@info:group", "Verified Devices")
            type: DevicesModel.Verified
            showVerifyButton: true
            devicesModel: root.devicesModel
        }
        DevicesCard {
            title: i18nc("@info:group", "Unverified Devices")
            type: DevicesModel.Unverified
            showVerifyButton: true
            devicesModel: root.devicesModel
        }
        DevicesCard {
            title: i18nc("@info:group", "Devices without Encryption Support")
            type: DevicesModel.Unencrypted
            showVerifyButton: false
            devicesModel: root.devicesModel
        }
        Kirigami.FormGroup {
            visible: root.connection && root.devicesModel.count === 0 // We can assume 0 means loading since there is at least one device
            Kirigami.FormEntry {
                contentItem: Kirigami.LoadingPlaceholder {}
            }
        }
        Kirigami.InlineMessage {
            Layout.fillWidth: true
            Layout.maximumWidth: Kirigami.Units.gridUnit * 30
            Layout.alignment: Qt.AlignHCenter
            text: i18n("Please login to view the signed-in devices for your account.")
            type: Kirigami.MessageType.Information
            visible: !root.connection
        }
    }
}
