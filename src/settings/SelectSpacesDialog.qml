// SPDX-FileCopyrightText: 2023 James Graham <james.h.graham@protonmail.com>
// SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts

import org.kde.kirigami.platform as Platform
import org.kde.kirigami.dialogs as KDialogs
import org.kde.kirigami.forms as Forms
import org.kde.kirigamiaddons.labs.components as Components

import org.kde.neochat

KDialogs.Dialog {
    id: root

    /**
     * @brief The current room this dialog is opened for.
     */
    required property NeoChatRoom room

    /**
     * @brief The current list of space IDs that members of can join this room.
     */
    property list<string> allowIds: room.allowIds

    leftPadding: 0
    rightPadding: 0
    topPadding: 0
    bottomPadding: 0

    width: Math.min(QQC2.ApplicationWindow.window.width, Platform.Units.gridUnit * 24)
    title: i18nc("@title", "Select Spaces")

    standardButtons: KDialogs.Dialog.Ok | KDialogs.Dialog.Cancel
    onAccepted: {
        let ids = [];
        for (let i in spaceGroup.buttons) {
            if (spaceGroup.buttons[i].checked) {
                ids.push(spaceGroup.buttons[i].modelData.id);
            }
        }
        root.room.setJoinRuleString("restricted", ids);
    }

    QQC2.ButtonGroup {
        id: spaceGroup
        exclusive: false
    }

    contentItem: Forms.FormGroup {
        background: null
        Repeater {
            model: root.room.parentObjects(true)

            delegate: Forms.FormEntry {
                id: parentDelegate
                required property var modelData
                subtitle: modelData.canonicalAlias
                leadingItems: Components.Avatar {
                    implicitWidth: Platform.Units.iconSizes.medium
                    implicitHeight: Platform.Units.iconSizes.medium

                    source: parentDelegate.modelData.avatarUrl.toString().length > 0 ? root.room.connection.makeMediaUrl(parentDelegate.modelData.avatarUrl) : ""
                    name: parentDelegate.modelData.displayName
                }
                contentItem: QQC2.CheckBox {
                    text: parentDelegate.modelData.displayName
                    checked: root.allowIds.includes(parentDelegate.modelData.id)
                    QQC2.ButtonGroup.group: spaceGroup
                }
            }
        }
    }
}
