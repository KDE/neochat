// SPDX-FileCopyrightText: 2023 James Graham <james.h.graham@protonmail.com>
// SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2

import org.kde.kirigami.platform as Platform
import org.kde.kirigami.primitives as Primitives
import org.kde.kirigami.controls as KControls
import org.kde.kirigami.dialogs as KDialogs
import org.kde.kirigami.forms as Forms

import org.kde.neochat.libneochat

KDialogs.Dialog {
    id: root

    required property NeoChatRoom parentRoom

    required property string roomId

    required property string displayName

    required property string parentDisplayName

    required property bool canSetParent

    required property bool isDeclaredParent

    title: i18nc("@title", "Remove Child")

    width: Math.min(QQC2.ApplicationWindow.window.width, Platform.Units.gridUnit * 24)

    standardButtons: KDialogs.Dialog.Ok | KDialogs.Dialog.Cancel

    onAccepted: parentRoom.removeChild(root.roomId, removeOfficalCheck.checked)

    contentItem: Forms.FormGroup {
        background: null
        Forms.FormEntry {
            contentItem: QQC2.Label {
                Layout.fillWidth: true
                text: i18n("The child %1 will be removed from the space %2", root.displayName, root.parentDisplayName)
                wrapMode: Text.Wrap
            }
        }
        Forms.FormEntry {
            visible: root.isDeclaredParent
            enabled: root.canSetParent
            contentItem: QQC2.CheckBox {
                Layout.fillWidth: true
                text: i18n("The current space is the official parent of this room, should this be cleared?")
                checked: root.canSetParent
            }
        }
    }
}
