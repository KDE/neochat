// SPDX-FileCopyrightText: 2024 James Graham <james.h.graham@protonmail.com>
// SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL

import QtQuick
import QtQuick.Layouts


import org.kde.kirigami.platform as Platform
import org.kde.kirigami.forms as Forms

/**
 * @brief A base component for an itinerary reservation.
 */
Forms.FormGroup {
    id: root

    /**
     * @brief An item with the header content.
     */
    property alias headerItem: headerDelegate.contentItem

    /**
     * @brief An item with the main body content.
     */
    property alias contentItem: content.contentItem

    Layout.fillWidth: true
    implicitWidth: Math.max(headerDelegate.implicitWidth, content.implicitWidth)

    Component.onCompleted: children[0].radius = Platform.Units.cornerRadius

    Forms.FormEntry {
        id: headerDelegate
        hovered: true
    }
    Forms.FormEntry {
        id: content
    }
}

