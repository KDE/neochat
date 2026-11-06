// SPDX-FileCopyrightText: 2023 Tobias Fella <tobias.fella@kde.org>
// SPDX-License-Identifier: GPL-2.0-or-later

#pragma once

#include <KSharedConfig>

#include <QCoroTask>
#include <Quotient/connection.h>

#include <Quotient/keyimport.h>

#include "enums/messagetype.h"
#include "enums/pushrule.h"
#include "linkpreviewer.h"

#ifdef HAVE_KUNIFIEDPUSH
namespace KUnifiedPush
{
class Connector;
}
#endif

class NeoChatConnection : public Quotient::Connection
{
    Q_OBJECT
    QML_ELEMENT
    QML_UNCREATABLE("")

    /**
     * @brief Whether an identity server is configured.
     */
    Q_PROPERTY(bool hasIdentityServer READ hasIdentityServer NOTIFY identityServerChanged)

    /**
     * @brief The identity server URL as a string for showing in a UI.
     *
     * Will return the string "No identity server configured" if no identity
     * server configured. Otherwise it returns the URL as a string.
     */
    Q_PROPERTY(QString identityServer READ identityServerUIString NOTIFY identityServerChanged)

    /**
     * @brief The total number of notifications for all direct chats.
     */
    Q_PROPERTY(qsizetype directChatNotifications READ directChatNotifications NOTIFY directChatNotificationsChanged)

    /**
     * @brief Whether any direct chats have highlight notifications.
     */
    Q_PROPERTY(bool directChatsHaveHighlightNotifications READ directChatsHaveHighlightNotifications NOTIFY directChatsHaveHighlightNotificationsChanged)

    /**
     * @brief The total number of notifications for all rooms in the home tab.
     */
    Q_PROPERTY(qsizetype homeNotifications READ homeNotifications NOTIFY homeNotificationsChanged)

    /**
     * @brief Whether any of the rooms in the home tab have highlight notifications.
     */
    Q_PROPERTY(bool homeHaveHighlightNotifications READ homeHaveHighlightNotifications NOTIFY homeHaveHighlightNotificationsChanged)

    /**
     * @brief The number of invites to 1-on-1 direct chats.
     */
    Q_PROPERTY(qsizetype directChatInvites READ directChatInvites NOTIFY directChatInvitesChanged)

    /**
     * @brief The number of pending, normal room invites.
     */
    Q_PROPERTY(qsizetype roomInvites READ roomInvites NOTIFY roomInvitesChanged)

    /**
     * @brief Whether the server supports querying a user's mutual rooms.
     */
    Q_PROPERTY(bool canCheckMutualRooms READ canCheckMutualRooms NOTIFY canCheckMutualRoomsChanged)

    /**
     * @brief Whether the server supports erasing user data when deactivating the account. This checks for MSC4025.
     */
    Q_PROPERTY(bool canEraseData READ canEraseData NOTIFY canEraseDataChanged)

    /**
     * @brief Whether this build of NeoChat supports push notifications via KUnifiedPush.
     */
    Q_PROPERTY(bool pushNotificationsAvailable READ pushNotificationsAvailable NOTIFY pushNotificationsAvailableChanged)

    /**
     * @brief If the user enabled background/push notifications.
     */
    Q_PROPERTY(bool enablePushNotifications READ enablePushNotifications WRITE setEnablePushNotifications NOTIFY enablePushNotificationsChanged)

    /**
     * @brief Whether the configured push provider endpoint has a gateway.
     */
    Q_PROPERTY(bool pushNotificationsMissingGateway READ pushNotificationsMissingGateway NOTIFY pushNotificationsMissingGatewayChanged)

    /**
     * @brief True if this connection is a verified session.
     */
    Q_PROPERTY(bool isVerifiedSession READ isVerifiedSession NOTIFY ownSessionVerified)

    /**
     * @brief True if this account is blocking invites for all users.
     */
    Q_PROPERTY(bool blockAllInvites READ blockAllInvites WRITE setBlockAllInvites NOTIFY blockAllInvitesChanged)

    Q_PROPERTY(QString accountManagementUri READ accountManagementUri NOTIFY accountManagementUriChanged)

    /**
     * @brief If the server supports profile fields (MSC4133)
     */
    Q_PROPERTY(bool supportsProfileFields READ supportsProfileFields NOTIFY supportsProfileFieldsChanged)

    Q_PROPERTY(bool initialSyncDone MEMBER m_syncDone NOTIFY initialSyncDoneChanged)

    /**
     * @brief Whether this device should process and display notifications.
     */
    Q_PROPERTY(bool enableDeviceNotifications READ enableDeviceNotifications WRITE setEnableDeviceNotifications NOTIFY enableDeviceNotificationsChanged)

public:
    /**
     * @brief Defines the status after an attempt to change the password on an account.
     */
    enum PasswordStatus {
        Success, /**< The password was successfully changed. */
        Wrong, /**< The current password entered was wrong. */
        Other, /**< An unknown problem occurred. */
    };
    Q_ENUM(PasswordStatus)

    NeoChatConnection(QObject *parent = nullptr);
    NeoChatConnection(const QUrl &server, QObject *parent = nullptr);

    Q_INVOKABLE void logout(bool serverSideLogout);
    Q_INVOKABLE QVariantList getSupportedRoomVersions() const;
    bool canCheckMutualRooms() const;
    bool canEraseData() const;

    /**
     * @brief Change the password for an account.
     *
     * The function emits a passwordStatus signal with a PasswordStatus value when
     * complete.
     *
     * @sa PasswordStatus, passwordStatus
     */
    Q_INVOKABLE void changePassword(const QString &currentPassword, const QString &newPassword);

    /**
     * @brief Change the avatar for an account.
     */
    Q_INVOKABLE bool setAvatar(const QUrl &avatarSource);

    Q_INVOKABLE void deactivateAccount(const QString &password, bool erase);

    bool hasIdentityServer() const;

    /**
     * @brief The identity server URL.
     *
     * Empty if no identity server configured.
     */
    QUrl identityServer() const;

    QString identityServerUIString() const;

    /**
     * @brief Create new room for a group chat.
     */
    Q_INVOKABLE void createRoom(const QString &name, const QString &topic, const QString &parent = {}, bool isPrivate = true, const QString &address = {});

    /**
     * @brief Create new space.
     */
    Q_INVOKABLE void createSpace(const QString &name, const QString &topic, const QString &parent = {});

    /**
     * @brief Send /forget to the server and delete room locally.
     *
     * @note This wraps around the Quotient::Connection::forgetRoom() to allow
     *       roomAboutToBeLeft() to be emitted.
     */
    Quotient::ForgetRoomJob *forgetRoom(const QString &id);

    /**
     * @brief Whether a direct chat with the user exists.
     */
    Q_INVOKABLE bool directChatExists(Quotient::User *user);

    /**
     * @brief Get the account data with \param type as a formatted JSON string.
     */
    Q_INVOKABLE QString accountDataJsonString(const QString &type) const;

    /**
     * @brief Get the account's pusher data formatted as a JSON string.
     */
    Q_INVOKABLE void requestPusherData();

    Q_INVOKABLE Quotient::KeyImport::Error exportMegolmSessions(const QString &passphrase, const QString &path);

    qsizetype directChatNotifications() const;
    bool directChatsHaveHighlightNotifications() const;
    qsizetype homeNotifications() const;
    bool homeHaveHighlightNotifications() const;

    int badgeNotificationCount() const;
    void refreshBadgeNotificationCount();

    bool globalUrlPreviewEnabled();

    /**
     * @brief Whether URL previews are enabled globally by default for all connections.
     */
    static void setGlobalUrlPreviewDefault(bool useByDefault);

    /**
     * @brief The current default PushRuleAction for keyword rules.
     */
    PushRuleAction::Action keywordPushRuleDefault() const;

    /**
     * @brief Set the current default PushRuleAction for keyword rules.
     */
    static void setKeywordPushRuleDefault(PushRuleAction::Action defaultAction);

    qsizetype directChatInvites() const;
    qsizetype roomInvites() const;

    /**
     * @brief If supported, creates the KUnifiedPush connector.
     */
    void createPushConnector();

    /**
     * @brief If supported, handles setting up/tearing down registration for push notifications.
     */
    void setupPushNotifications();

    bool pushNotificationsAvailable() const;
    bool enablePushNotifications() const;
    void setEnablePushNotifications(bool enabled);
    bool pushNotificationsMissingGateway() const;

    bool supportsProfileFields() const;

    LinkPreviewer *previewerForLink(const QUrl &link);

    /**
     * @return True if this connection is a verified session.
     */
    bool isVerifiedSession() const;

    Q_INVOKABLE void unlockSSSS(const QString &secret);

    /**
      * @brief Report a user.
      */
    Q_INVOKABLE void reportUser(const QString &userId, const QString &reason);

    /**
     * @return True if this connection supports the given spec version (e.g. "v1.11").
     */
    Q_INVOKABLE bool supportsMatrixSpecVersion(const QString &version);

    /**
     * @return The private note for this user, if set.
     */
    Q_INVOKABLE QString noteForUser(const QString &userId);

    /**
     * @brief Sets the private note for this user.
     */
    Q_INVOKABLE void setNoteForUser(const QString &userId, const QString &note);

    bool blockAllInvites() const;
    void setBlockAllInvites(bool block);

    QString accountManagementUri() const;

    /**
     * @brief Whether the user is allowed to set a profile field named @p key.
     */
    Q_INVOKABLE bool profileFieldWritable(const QString &key) const;

    /**
     * @brief Returns the set value of the profile field named @p key.
     */
    Q_INVOKABLE QString profileField(const QString &key);

    /**
     * @brief Sets the value of a profile field named @p key.
     */
    Q_INVOKABLE void setProfileField(const QString &key, const QString &value);

    [[nodiscard]] bool enableDeviceNotifications() const;
    void setEnableDeviceNotifications(bool enable);

    [[nodiscard]] Q_INVOKABLE bool inKDESession() const;

Q_SIGNALS:
    void globalUrlPreviewEnabledChanged();
    void identityServerChanged();
    void directChatNotificationsChanged();
    void directChatsHaveHighlightNotificationsChanged();
    void homeNotificationsChanged();
    void homeHaveHighlightNotificationsChanged();
    void directChatInvitesChanged();
    void roomInvitesChanged();
    void passwordStatus(NeoChatConnection::PasswordStatus status);
    void userConsentRequired(QUrl url);
    void badgeNotificationCountChanged(int count);
    void canCheckMutualRoomsChanged();
    void canEraseDataChanged();
    void enablePushNotificationsChanged();
    void pushNotificationsMissingGatewayChanged();
    void accountManagementUriChanged();
    void supportsProfileFieldsChanged();
    void pusherDataAvailable(const QString &json);
    void pushNotificationsAvailableChanged();

    /**
     * @brief Request a message be shown to the user of the given type.
     */
    void showMessage(MessageType::Type messageType, const QString &message);

    /**
     * @brief Request a error message be shown to the user.
     */
    void errorOccurred(const QString &error);

    /**
     * @brief The given room ID is about to be forgotten.
     */
    void roomAboutToBeLeft(const QString &id);

#if Quotient_VERSION_MINOR < 10
    /**
     * @brief When the connection's own verification state changes.
     */
    void ownSessionVerified();
#endif

    void keyBackupUnlocked();
    void keyBackupError();
    void blockAllInvitesChanged();
    void initialSyncDoneChanged();
    void enableDeviceNotificationsChanged();

private:
    static bool m_globalUrlPreviewDefault;
    static PushRuleAction::Action m_defaultAction;

    void connectSignals();
    void setAccountManagementUri(const QString &uri);

    int m_badgeNotificationCount = 0;
    QString m_accountManagementUri;

    QMap<QUrl, LinkPreviewer *> m_linkPreviewers;

    bool m_canCheckMutualRooms = false;
    bool m_canEraseData = false;
    bool m_pushNotificationsEnabled = false;
    bool m_supportsProfileFields = false;
    QHash<QString, QString> m_profileFields;
    bool m_profileFieldsWriteable = false;
    QStringList m_allowedFields;
    QStringList m_disallowedFields;
    bool m_syncDone = false;
#ifdef HAVE_KUNIFIEDPUSH
    KUnifiedPush::Connector *m_connector = nullptr;
#endif
    KSharedConfig::Ptr m_config;
    bool m_pushNotificationsMissingGateway = false;
};
