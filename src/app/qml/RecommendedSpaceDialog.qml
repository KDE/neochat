// SPDX-FileCopyrightText: 2024 Tobias Fella <tobias.fella@kde.org>
// SPDX-License-Identifier: GPL-2.0-or-later

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts

import org.kde.kirigami.platform as Platform
import org.kde.kirigami.controls as KirigamiControls
import org.kde.kirigami.dialogs as KDialog
import org.kde.kirigami.forms as Forms
import org.kde.kirigamiaddons.labs.components as KirigamiComponents

import org.kde.neochat

KDialog.Dialog {
    id: root

    property var connection

    title: i18nc("@title Join <name of a space>", "Join %1", SpaceHierarchyCache.recommendedSpaceDisplayName)

    width: Math.min(QQC2.ApplicationWindow.window.width, Platform.Units.gridUnit * 24)

    contentItem: ColumnLayout {
        spacing: 0
        RowLayout {
            Layout.leftMargin: Platform.Units.largeSpacing
            Layout.rightMargin: Platform.Units.largeSpacing
            Layout.bottomMargin: Platform.Units.largeSpacing
            spacing: Platform.Units.largeSpacing
            KirigamiComponents.Avatar {
                source: SpaceHierarchyCache.recommendedSpaceAvatar.toString().length > 0 ? root.connection.makeMediaUrl(SpaceHierarchyCache.recommendedSpaceAvatar) : 0
                name: SpaceHierarchyCache.recommendedSpaceDisplayName
            }
            ColumnLayout {
                Layout.fillWidth: true
                KirigamiControls.Heading {
                    Layout.fillWidth: true
                    text: SpaceHierarchyCache.recommendedSpaceDisplayName
                }
                QQC2.Label {
                    Layout.fillWidth: true
                    text: SpaceHierarchyCache.recommendedSpaceDescription
                }
            }
        }
        Forms.FormSeparator {}
        Forms.FormAction {
            id: joinButton
            action: QQC2.Action {
                text: i18nc("@action:button", "Join")
                icon.name: "list-add-symbolic"
                onTriggered: {
                    SpaceHierarchyCache.recommendedSpaceHidden = true;
                    RoomManager.resolveResource(SpaceHierarchyCache.recommendedSpaceId, "join");
                    root.close();
                }
            }
        }
        Forms.FormAction {
            action: QQC2.Action {
                text: i18nc("@action:button", "Ignore")
                icon.name: "mail-thread-ignored-symbolic"
                onTriggered: {
                    SpaceHierarchyCache.recommendedSpaceHidden = true;
                    root.close();
                }
            }
        }
    }
}
