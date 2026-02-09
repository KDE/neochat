// SPDX-FileCopyrightText: 2024 James Graham <james.h.graham@protonmail.com>
// SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts

import org.kde.kirigami.platform as Platform
import org.kde.kirigami.forms as Forms

import org.kde.neochat

Forms.Form{
    id: root
    Forms.FormGroup {
        Forms.FormEntry {
            contentItem: QQC2.CheckBox {
                text: i18nc("@option:check Enable the matrix feature for audio and video calling", "Calls")
                checked: NeoChatConfig.calls
                onToggled: {
                    NeoChatConfig.calls = checked;
                    NeoChatConfig.save();
                }
            }
        }
        Forms.FormEntry {
            contentItem: QQC2.CheckBox {
                text: i18nc("@option:check Enable the rich text chat bar", "Rich Chat Bar")
                checked: NeoChatConfig.richChatBar
                onToggled: {
                    NeoChatConfig.richChatBar = checked;
                    NeoChatConfig.save();
                }
            }
        }
    }
}
