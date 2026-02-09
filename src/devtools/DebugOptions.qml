// SPDX-FileCopyrightText: 2024 James Graham <james.h.graham@protonmail.com>
// SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts

import org.kde.kirigami.platform as Platform
import org.kde.kirigami.primitives as Primitives
import org.kde.kirigami.forms as Forms

import org.kde.neochat

Forms.Form{
    id: root
    Forms.FormGroup {
        Forms.FormEntry {
            contentItem: QQC2.CheckBox {
                text: i18nc("@option:check", "Show hidden events in the timeline")
                checked: NeoChatConfig.showAllEvents
                onToggled: NeoChatConfig.showAllEvents = checked
            }
        }
        Forms.FormEntry {
            subtitle: i18nc("@info", "This includes state events")
            contentItem: QQC2.CheckBox {
                text: i18nc("@option:check", "Allow sending relations to any event in the timeline")
                checked: NeoChatConfig.relateAnyEvent
                onToggled: NeoChatConfig.relateAnyEvent = checked
            }
        }
        Forms.FormEntry {
            subtitle: i18n("Allow the user to start a verification session with devices that were already verified")
            contentItem: QQC2.CheckBox {
                text: i18nc("@option:check", "Always allow device verification")
                checked: NeoChatConfig.alwaysVerifyDevice
                onToggled: NeoChatConfig.alwaysVerifyDevice = checked
            }
        }
        Forms.FormEntry {
            contentItem: QQC2.CheckBox {
                text: i18nc("@option:check", "Show focus in window header")
                checked: NeoChatConfig.windowTitleFocus
                onToggled: {
                    NeoChatConfig.windowTitleFocus = checked
                    NeoChatConfig.save();
                }
            }
        }
        Forms.FormSeparator {}
        Forms.FormAction {
            subtitle: i18nc("@action:button", "Crash the application")
            action: QQC2.Action {
                text: i18nc("@action:button", "Crash")
                onTriggered: Controller.crash()
            }
        }
    }
}
