import Foundation

@MainActor
final class AppServices {
    let preferences: AppPreferences
    let store: UsageStore
    let launchAtLogin: LaunchAtLoginController
    let sharing: UsageSharingController
    let notifications: UsageNotificationController

    init(deliversNotifications: Bool = true, defaults: UserDefaults = .standard) {
        let preferences = AppPreferences(defaults: defaults)
        self.preferences = preferences
        store = UsageStore(
            refreshInterval: preferences.refreshInterval,
            trackedProviderIDs: preferences.trackedProviderIDs
        )
        sharing = UsageSharingController(store: store, preferences: preferences)
        notifications = UsageNotificationController(
            store: store,
            preferences: preferences,
            deliverer: deliversNotifications
                ? SystemNotificationDeliverer()
                : NoOpNotificationDeliverer(),
            defaults: defaults
        )
        launchAtLogin = LaunchAtLoginController()
    }
}
