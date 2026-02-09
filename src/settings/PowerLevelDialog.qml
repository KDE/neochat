// SPDX-FileCopyrightText: 2023 James Graham <james.h.graham@protonmail.com>
// SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts

import org.kde.kirigami.platform as Platform
import org.kde.kirigami.forms as Forms
import org.kde.kirigami.dialogs as KDialog

import org.kde.neochat

KDialog.Dialog {
    id: root
    title: i18nc("@title", "Edit User Power Level")

    property NeoChatRoom room
    property var userId
    property int powerLevel

    width: Platform.Units.gridUnit * 24

    standardButtons: QQC2.Dialog.NoButton

    onOpened: {
        if (root.opened) {
            powerLevelComboBox.currentIndex = powerLevelComboBox.indexOfValue(root.powerLevel);
        }
    }

    contentItem: Forms.FormGroup {
        background: null
        Forms.FormEntry {
            contentItem: QQC2.ComboBox {
                id: powerLevelComboBox
                Layout.fillWidth: true
                textRole: "name"
                valueRole: "value"
                model: PowerLevelModel {}
            }
        }
    }
    customFooterActions: [
        QQC2.Action {
            text: i18n("Confirm")
            icon.name: "dialog-ok"
            onTriggered: {
                root.room.setUserPowerLevel(root.userId, powerLevelComboBox.currentValue);
                root.close();
                root.destroy();
            }
        }
    ]
}
