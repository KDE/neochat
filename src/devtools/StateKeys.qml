// SPDX-FileCopyrightText: 2024 Tobias Fella <tobias.fella@kde.org>
// SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import QtQuick.Window

import org.kde.kirigami.platform as Platform
import org.kde.kirigami.primitives as Primitives
import org.kde.kirigami.controls as KirigamiControls
import org.kde.kirigami.layouts as KirigamiLayouts
import org.kde.kirigami.forms as Forms

import org.kde.neochat

KirigamiControls.ScrollablePage {
    id: root

    required property NeoChatRoom room
    required property string eventType

    title: root.eventType

    Forms.Form {
        Forms.FormGroup {
            title: i18nc("The name of one instance of a state of configuration. Unless you really know what you're doing, best leave this untranslated.", "State Keys")
            Repeater {
                model: StateKeysModel {
                    id: stateKeysModel
                    room: root.room
                    eventType: root.eventType
                }

                delegate: Forms.FormAction {
                    id: stateKeyDelegate
                    required property string stateKey
                    action: QQC2.Action {
                        text: stateKeyDelegate.stateKey
                        onTriggered: root.openEventSource(stateKey)
                    }
                }
            }
        }
    }

    function openEventSource(stateKey: string): void {
        (KirigamiLayouts.PageStack.pageStack as KirigamiControls.PageRow).pushDialogLayer(Qt.createComponent('org.kde.neochat', 'MessageSourceSheet'), {
            model: stateKeysModel,
            allowEdit: true,
            room: root.room,
            type: root.eventType,
            stateKey: stateKey
        }, {
            title: i18nc("@title:window", "Event Source"),
            width: Platform.Units.gridUnit * 25
        });
    }
}
