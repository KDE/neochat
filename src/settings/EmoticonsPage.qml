// SPDX-FileCopyrightText: 2023 Tobias Fella <tobias.fella@kde.org>
// SPDX-License-Identifier: GPL-2.0-or-later

import QtQuick
import QtQuick.Layouts

import org.kde.kirigami.controls as KirigamiControls
import org.kde.kirigami.forms as Forms

import org.kde.neochat

KirigamiControls.ScrollablePage {
    id: root

    required property NeoChatConnection connection

    title: i18nc("@title:window", "Stickers & Emojis")

    Forms.Form {
        EmoticonFormGroup {
            title: i18nc("@title:group", "Emojis")
            emoticonType: EmoticonFormGroup.Emojis
            connection: root.connection
        }
        EmoticonFormGroup {
            title: i18nc("@title:group", "Stickers")
            emoticonType: EmoticonFormGroup.Stickers
            connection: root.connection
        }
    }
}
