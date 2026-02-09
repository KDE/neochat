// SPDX-FileCopyrightText: 2023 Tobias Fella <tobias.fella@kde.org>
// SPDX-License-Identifier: GPL-2.0-or-later

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts

import org.kde.kirigami.forms as Forms

import org.kde.neochat

LoginStep {
    id: root

    noControls: true

    Forms.FormEntry {
        subtitle: i18n("By continuing with the registration, you agree to the following terms and conditions:")
        contentItem: QQC2.Label {
            Layout.fillWidth: true
            text: i18n("Terms & Conditions")
        }
    }
    Repeater {
        model: Registration.terms
        delegate: Forms.FormEntry {
            id: termDelegate
            required property string url
            required property string name
            contentItem: QQC2.Label {
                Layout.fillWidth: true
                text: "<a href=\"" + termDelegate.url + "\">" + termDelegate.name + "</a>"
                onLinkActivated: Qt.openUrlExternally(termDelegate.url)
            }
        }
    }

    nextAction: QQC2.Action {
        onTriggered: {
            Registration.registerAccount();
        }
    }
    previousAction: QQC2.Action {
        onTriggered: root.processed("Username")
    }
}
