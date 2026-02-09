// SPDX-FileCopyrightText: 2023 Tobias Fella <tobias.fella@kde.org>
// SPDX-License-Identifier: GPL-2.0-or-later

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import QtWebView

import org.kde.kirigami.platform as Platform
import org.kde.kirigami.forms as Forms

import org.kde.neochat.login

LoginStep {
    id: root
    Forms.FormEntry {
        WebView {
            id: webview
            Layout.fillWidth: true
            url: "http://localhost:20847"
            implicitHeight: 500
            onLoadingChanged: {
                webview.runJavaScript("document.body.style.background = '" + Platform.Theme.backgroundColor + "'");
            }

            Timer {
                id: timer
                repeat: true
                running: true
                interval: 300
                onTriggered: {
                    if (!webview.visible) {
                        return;
                    }
                    webview.runJavaScript("!!grecaptcha ? grecaptcha.getResponse() : \"\"", function (response) {
                        if (!webview.visible || !response)
                            return;
                        timer.running = false;
                        Registration.recaptchaResponse = response;
                    });
                }
            }
        }
    }

    previousAction: QQC2.Action {
        onTriggered: root.processed("Username")
    }
}
