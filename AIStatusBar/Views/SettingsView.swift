import AppKit
import SwiftUI

enum SettingsTab: String, CaseIterable, Identifiable {
    case providers
    case general
    case notifications

    var id: Self { self }

    var title: String {
        switch self {
        case .providers: "Providers"
        case .general: "General"
        case .notifications: "Notifications"
        }
    }
}

struct SettingsView: View {
    @Bindable var store: UsageStore
    @Bindable var preferences: AppPreferences
    @Bindable var launchAtLogin: LaunchAtLoginController
    var sharing: UsageSharingController?
    var notifications: UsageNotificationController?
    var showDashboard: @MainActor () -> Void = {}

    @State private var tab: SettingsTab
    @State private var rowFrames: [ProviderID: CGRect] = [:]
    @State private var draggingProvider: ProviderID?

    init(
        store: UsageStore,
        preferences: AppPreferences,
        launchAtLogin: LaunchAtLoginController,
        sharing: UsageSharingController? = nil,
        notifications: UsageNotificationController? = nil,
        initialTab: SettingsTab = .providers,
        showDashboard: @escaping @MainActor () -> Void = {}
    ) {
        self.store = store
        self.preferences = preferences
        self.launchAtLogin = launchAtLogin
        self.sharing = sharing
        self.notifications = notifications
        self.showDashboard = showDashboard
        _tab = State(initialValue: initialTab)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            header
            tabPicker

            switch tab {
            case .providers: providersTab
            case .general: generalTab
            case .notifications: notificationsTab
            }

            footer
        }
        .padding(12)
        .frame(width: MenuBarPanelRoute.settings.width, alignment: .top)
        .onAppear {
            store.setTrackedProviders(preferences.trackedProviderIDs)
            store.setRefreshInterval(preferences.refreshInterval)
            launchAtLogin.synchronize()
            notifications?.refreshAuthorizationStatus()
        }
        .onChange(of: preferences.refreshInterval) { _, interval in
            store.setRefreshInterval(interval)
        }
        .onChange(of: preferences.isExpiringResetNotificationEnabled) { _, enabled in
            if enabled { notifications?.requestAuthorizationIfNeeded() }
        }
        .onChange(of: preferences.isWeeklyQuotaRenewalNotificationEnabled) { _, enabled in
            if enabled { notifications?.requestAuthorizationIfNeeded() }
        }
        .onChange(of: preferences.isSessionQuotaRenewalNotificationEnabled) { _, enabled in
            if enabled { notifications?.requestAuthorizationIfNeeded() }
        }
    }

    private var header: some View {
        HStack(spacing: 10) {
            Button(action: showDashboard) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 12, weight: .semibold))
                    .frame(width: 16, height: 16)
            }
            .buttonStyle(.glass)
            .buttonBorderShape(.circle)
            .controlSize(.small)
            .help("Back to usage")
            .accessibilityLabel("Back to usage")

            Text("Settings")
                .font(.headline.weight(.semibold))

            Spacer()
        }
        .frame(height: 28)
    }

    private var tabPicker: some View {
        Picker("Settings section", selection: $tab) {
            ForEach(SettingsTab.allCases) { tab in
                Text(tab.title).tag(tab)
            }
        }
        .pickerStyle(.segmented)
        .labelsHidden()
        .frame(maxWidth: .infinity)
    }

    // MARK: Providers

    private var providersTab: some View {
        VStack(alignment: .leading, spacing: 6) {
            SettingsCard { providerRows }

            Text("Highlighted limits appear in the menu bar.")
                .font(.caption)
                .foregroundStyle(.secondary)
                .padding(.horizontal, 12)
        }
    }

    /// Tools that aren't installed are left out, which keeps the panel short.
    /// With nearly every tool installed the list scrolls instead of pushing
    /// the panel past the bottom of a small display.
    @ViewBuilder
    private var providerRows: some View {
        let descriptors = preferences.providerOrder
            .filter { store.states[$0]?.isToolInstalled != false }
            .map(\.descriptor)

        if descriptors.isEmpty {
            Text("None of the supported tools are installed on this Mac.")
                .font(.callout)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
        } else {
            ScrollView {
                providerRowsContent(descriptors)
            }
            .scrollBounceBehavior(.basedOnSize)
            // Shrinks to the rows when they fit, and scrolls past the cap.
            .frame(maxHeight: Self.providerRowsMaxHeight)
            .fixedSize(horizontal: false, vertical: true)
        }
    }

    static let providerRowsMaxHeight: CGFloat = 420

    private func providerRowsContent(
        _ descriptors: [ProviderDescriptor]
    ) -> some View {
        let listedIDs = descriptors.map(\.id)
        return VStack(spacing: 0) {
            ForEach(descriptors) { descriptor in
                let availableItems = store.availableMenuBarItems(
                    for: descriptor.id
                )
                ProviderSettingsRow(
                    descriptor: descriptor,
                    state: store.states[descriptor.id],
                    isTracking: preferences.isTracking(descriptor.id),
                    shownMetrics:
                        preferences.isProviderShownInMenuBar(descriptor.id)
                            ? Set(preferences.selectedMenuBarMetrics(
                                for: descriptor.id
                            ))
                            : [],
                    availableItems: availableItems,
                    setTracking: { enabled in
                        preferences.setTracking(
                            enabled,
                            for: descriptor.id
                        )
                        store.setTrackedProviders(
                            preferences.trackedProviderIDs
                        )
                    },
                    setMetric: { item, enabled in
                        preferences.setMenuBarMetric(
                            enabled,
                            item: item,
                            availableItems: availableItems
                        )
                    },
                    isDragging: draggingProvider == descriptor.id,
                    reportFrame: { rowFrames[descriptor.id] = $0 },
                    dragChanged: {
                        handleDrag(of: descriptor.id, at: $0, order: listedIDs)
                    },
                    dragEnded: { draggingProvider = nil },
                    move: { offset in
                        withAnimation(.snappy(duration: 0.2)) {
                            preferences.moveProvider(
                                descriptor.id,
                                by: offset,
                                within: listedIDs
                            )
                        }
                    },
                    rowsSpace: Self.rowsSpace
                )

                if descriptor.id != descriptors.last?.id {
                    Divider()
                }
            }
        }
        .coordinateSpace(.named(Self.rowsSpace))
    }

    private static let rowsSpace = "providerRows"

    /// Live reorder: the dragged provider takes the place of the row the
    /// pointer has moved past.
    private func handleDrag(
        of provider: ProviderID,
        at point: CGPoint,
        order: [ProviderID]
    ) {
        draggingProvider = provider
        guard let target = ProviderRowDrag.target(
            of: provider,
            at: point.y,
            order: order,
            frames: rowFrames
        ) else { return }
        withAnimation(.snappy(duration: 0.2)) {
            preferences.moveProvider(provider, to: target)
        }
    }

    // MARK: General

    private var generalTab: some View {
        SettingsCard {
            VStack(spacing: 0) {
                SettingsRow("Numbers") {
                    Picker("Numbers", selection: $preferences.usageDisplayMode) {
                        ForEach(UsageDisplayMode.allCases) { mode in
                            Text(mode.title).tag(mode)
                        }
                    }
                    .pickerStyle(.segmented)
                    .labelsHidden()
                    .controlSize(.small)
                    .frame(width: 112)
                }
                Divider()
                SettingsRow("Refresh") {
                    Picker("Refresh", selection: $preferences.refreshInterval) {
                        ForEach(RefreshIntervalOption.allCases) { option in
                            Text(option.title).tag(option)
                        }
                    }
                    .labelsHidden()
                    .controlSize(.small)
                    .fixedSize()
                }
                Divider()
                SettingsRow("Launch at Login") {
                    SettingsSwitch(
                        "Launch at Login",
                        isOn: Binding(
                            get: { launchAtLogin.isEnabled },
                            set: { launchAtLogin.setEnabled($0) }
                        )
                    )
                } detail: {
                    if launchAtLogin.requiresApproval {
                        Text("Approval needed in System Settings")
                            .foregroundStyle(.orange)
                    } else if let error = launchAtLogin.errorMessage {
                        Text(error)
                            .foregroundStyle(.red)
                    }
                }
                Divider()
                SettingsRow("Share with other apps") {
                    SettingsSwitch(
                        "Share with other apps",
                        isOn: $preferences.isUsageSharingEnabled
                    )
                } detail: {
                    sharingDetail
                }
                .help("Saves your limits to a file that terminals and widgets can read. It never holds a sign-in token.")
                Divider()
                SettingsRow("Version") {
                    Text(Self.version)
                        .font(.callout.monospacedDigit())
                        .foregroundStyle(.secondary)
                }
            }
        }
    }

    private static let version =
        Bundle.main.object(
            forInfoDictionaryKey: "CFBundleShortVersionString"
        ) as? String ?? "–"

    @ViewBuilder
    private var sharingDetail: some View {
        if let failure = sharing?.failure {
            Label(failure.summary, systemImage: "exclamationmark.triangle.fill")
                .foregroundStyle(.orange)
                .lineLimit(1)
                .help(failure.reason)
        } else {
            HStack(spacing: 10) {
                Link("Learn More", destination: AppLinks.sharingGuide)

                if preferences.isUsageSharingEnabled, let sharing {
                    Button("Show File") {
                        Self.reveal(sharing.fileURL)
                    }
                    .buttonStyle(.link)
                    .help(sharing.fileURL.path)
                }
            }
        }
    }

    // MARK: Notifications

    private var notificationsTab: some View {
        VStack(alignment: .leading, spacing: 10) {
            if notifications?.isDenied == true,
               preferences.hasAnyNotificationEnabled {
                NotificationsOffBanner(openSettings: Self.openNotificationSettings)
            }

            SettingsCard {
                VStack(spacing: 0) {
                    SettingsRow("Expiring resets") {
                        SettingsSwitch(
                            "Expiring resets",
                            isOn: $preferences.isExpiringResetNotificationEnabled
                        )
                    }
                    .help("Notify before banked usage-limit resets expire.")
                    Divider()
                    SettingsRow("Warn me") {
                        Picker(
                            "Reset warning lead time",
                            selection: $preferences.resetWarningLeadTime
                        ) {
                            ForEach(ResetWarningLeadTime.allCases) { option in
                                Text(option.title).tag(option)
                            }
                        }
                        .labelsHidden()
                        .controlSize(.small)
                        .fixedSize()
                    }
                    .help("Warn this far ahead of an expiring reset in the panel and with a notification.")
                    Divider()
                    SettingsRow("Weekly quota renewed") {
                        SettingsSwitch(
                            "Weekly quota renewed",
                            isOn: $preferences.isWeeklyQuotaRenewalNotificationEnabled
                        )
                    }
                    .help("Notify when a weekly quota window resets after use.")
                    Divider()
                    SettingsRow("Session quota renewed") {
                        SettingsSwitch(
                            "Session quota renewed",
                            isOn: $preferences.isSessionQuotaRenewalNotificationEnabled
                        )
                    }
                    .help("Notify when a short session quota window resets after use.")
                }
            }
        }
    }

    private static func reveal(_ url: URL) {
        if FileManager.default.fileExists(atPath: url.path) {
            NSWorkspace.shared.activateFileViewerSelecting([url])
        } else {
            let folder = url.deletingLastPathComponent()
            if FileManager.default.fileExists(atPath: folder.path) {
                NSWorkspace.shared.open(folder)
            }
        }
    }

    private static func openNotificationSettings() {
        if let url = URL(
            string: "x-apple.systempreferences:com.apple.Notifications-Settings.extension"
        ) {
            NSWorkspace.shared.open(url)
        }
    }

    private var footer: some View {
        HStack {
            Link("GitHub", destination: AppLinks.repository)
                .font(.caption)

            Spacer()

            Button("Quit") {
                NSApplication.shared.terminate(nil)
            }
            .controlSize(.small)
            .help("Quit AI Status Bar")
        }
        .padding(.horizontal, 12)
    }
}

// MARK: - Building blocks

private struct SettingsCard<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        content
            .padding(.horizontal, 12)
            .padding(.vertical, 2)
            .frame(maxWidth: .infinity)
            .glassEffect(.regular, in: .rect(cornerRadius: 14))
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .strokeBorder(.primary.opacity(0.08), lineWidth: 0.75)
            )
    }
}

/// A label on the left and its control on the card's right edge.
private struct SettingsRow<Control: View, Detail: View>: View {
    let title: String
    let control: Control
    let detail: Detail

    init(
        _ title: String,
        @ViewBuilder control: () -> Control,
        @ViewBuilder detail: () -> Detail = { EmptyView() }
    ) {
        self.title = title
        self.control = control()
        self.detail = detail()
    }

    var body: some View {
        HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .accessibilityHidden(true)
                detail
                    .font(.caption)
            }
            Spacer(minLength: 8)
            control
        }
        .padding(.vertical, 6)
        .frame(maxWidth: .infinity, minHeight: 38)
        .contentShape(Rectangle())
    }
}

private struct SettingsSwitch: View {
    let title: String
    @Binding var isOn: Bool

    init(_ title: String, isOn: Binding<Bool>) {
        self.title = title
        _isOn = isOn
    }

    var body: some View {
        Toggle(title, isOn: $isOn)
            .labelsHidden()
            .toggleStyle(.switch)
            .controlSize(.small)
    }
}

private struct NotificationsOffBanner: View {
    let openSettings: () -> Void

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "bell.slash.fill")
                .foregroundStyle(UsagePalette.warning)
            Text("Off in System Settings")
            Spacer(minLength: 8)
            Button("Open Settings", action: openSettings)
                .controlSize(.small)
        }
        .font(.callout)
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(
            UsagePalette.warning.opacity(0.14),
            in: .rect(cornerRadius: 14)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .strokeBorder(UsagePalette.warning.opacity(0.4), lineWidth: 0.75)
        )
        .accessibilityElement(children: .contain)
    }
}

/// A toggle drawn as a pill, filled while it is on.
private struct ChipToggleStyle: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        Button {
            configuration.isOn.toggle()
        } label: {
            configuration.label
                .font(.caption.weight(.medium))
                .foregroundStyle(
                    configuration.isOn
                        ? AnyShapeStyle(.white) : AnyShapeStyle(.secondary)
                )
                .padding(.horizontal, 9)
                .padding(.vertical, 3)
                .background(
                    configuration.isOn
                        ? AnyShapeStyle(UsagePalette.accent)
                        : AnyShapeStyle(.fill.tertiary),
                    in: .capsule
                )
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(configuration.isOn ? [.isToggle, .isSelected] : .isToggle)
    }
}

private struct ProviderSettingsRow: View {
    let descriptor: ProviderDescriptor
    let state: ProviderState?
    let isTracking: Bool
    let shownMetrics: Set<MenuBarMetricID>
    let availableItems: [MenuBarItemID]
    let setTracking: (Bool) -> Void
    let setMetric: (MenuBarItemID, Bool) -> Void
    let isDragging: Bool
    let reportFrame: (CGRect) -> Void
    let dragChanged: (CGPoint) -> Void
    let dragEnded: () -> Void
    let move: (Int) -> Void
    let rowsSpace: String

    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            HStack(spacing: 8) {
                dragHandle

                ProviderIcon(provider: descriptor.id, size: 16)
                    .frame(width: 16, height: 16)

                Text(descriptor.displayName)
                    .fontWeight(.medium)
                    .lineLimit(1)

                if isTracking {
                    ProviderStatusView(state: state)
                }

                Spacer(minLength: 8)

                SettingsSwitch(
                    "Track \(descriptor.displayName)",
                    isOn: Binding(
                        get: { isTracking },
                        set: { enabled in setTracking(enabled) }
                    )
                )
            }

            if isTracking {
                menuBarMetrics
                    // Lines up with the provider's name.
                    .padding(.leading, 46)
            }
        }
        .padding(.vertical, 9)
        .background(
            isDragging ? Color.accentColor.opacity(0.12) : .clear,
            in: .rect(cornerRadius: 8)
        )
        .onGeometryChange(for: CGRect.self) {
            $0.frame(in: .named(rowsSpace))
        } action: {
            reportFrame($0)
        }
        .accessibilityElement(children: .contain)
    }

    private var dragHandle: some View {
        Image(systemName: "line.3.horizontal")
            .font(.caption)
            .foregroundStyle(.tertiary)
            .frame(width: 14, height: 22)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(
                    minimumDistance: 2,
                    coordinateSpace: .named(rowsSpace)
                )
                .onChanged { dragChanged($0.location) }
                .onEnded { _ in dragEnded() }
            )
            .pointerStyle(isDragging ? .grabActive : .grabIdle)
            .help("Drag to reorder \(descriptor.displayName)")
            .accessibilityLabel("Reorder \(descriptor.displayName)")
            .accessibilityAction(named: "Move Up") { move(-1) }
            .accessibilityAction(named: "Move Down") { move(1) }
    }

    @ViewBuilder
    private var menuBarMetrics: some View {
        if availableItems.isEmpty {
            Text(emptyMetricsMessage)
                .font(.caption)
                .foregroundStyle(.tertiary)
        } else {
            WrappingHStack(spacing: 6, lineSpacing: 6) {
                ForEach(availableItems) { item in
                    Toggle(
                        item.metric.title,
                        isOn: Binding(
                            get: { shownMetrics.contains(item.metric) },
                            set: { enabled in setMetric(item, enabled) }
                        )
                    )
                    .toggleStyle(ChipToggleStyle())
                    .help(
                        shownMetrics.contains(item.metric)
                            ? "Hide \(item.metric.title) from the menu bar"
                            : "Show \(item.metric.title) in the menu bar"
                    )
                }
            }
        }
    }

    private var emptyMetricsMessage: String {
        if state?.isRefreshing == true {
            return "Loading available metrics…"
        }
        if state?.failure?.kind == .authentication {
            return "Log in to choose metrics"
        }
        return "No usage metrics returned"
    }
}

/// Where a dragged provider row belongs.
enum ProviderRowDrag {
    /// The provider whose place the dragged row takes, or `nil` to stay.
    ///
    /// A row is passed only once the pointer crosses its middle. Rows differ
    /// in height, so swapping as soon as the pointer entered one would leave
    /// the pointer over the row it had just swapped with, and the two would
    /// trade places on every move. Direction comes from the order rather than
    /// the frames, which still describe the old layout until it is redrawn.
    static func target(
        of provider: ProviderID,
        at y: CGFloat,
        order: [ProviderID],
        frames: [ProviderID: CGRect]
    ) -> ProviderID? {
        guard let index = order.firstIndex(of: provider) else { return nil }
        let passedBelow = order[(index + 1)...].last { below in
            frames[below].map { y > $0.midY } ?? false
        }
        let passedAbove = order[..<index].first { above in
            frames[above].map { y < $0.midY } ?? false
        }
        return passedBelow ?? passedAbove
    }
}

/// Lays out its views in a row and continues on the next line when the
/// row is full, so a provider with many metrics never truncates one.
struct WrappingHStack: Layout {
    var spacing: CGFloat = 8
    var lineSpacing: CGFloat = 4

    private struct Line {
        var indices: [Int] = []
        var width: CGFloat = 0
        var height: CGFloat = 0
    }

    func sizeThatFits(
        proposal: ProposedViewSize,
        subviews: Subviews,
        cache: inout ()
    ) -> CGSize {
        let lines = lines(for: subviews, maxWidth: proposal.width ?? .infinity)
        let height = lines.map(\.height).reduce(0, +) +
            lineSpacing * CGFloat(max(lines.count - 1, 0))
        return CGSize(width: lines.map(\.width).max() ?? 0, height: height)
    }

    func placeSubviews(
        in bounds: CGRect,
        proposal: ProposedViewSize,
        subviews: Subviews,
        cache: inout ()
    ) {
        var y = bounds.minY
        for line in lines(for: subviews, maxWidth: bounds.width) {
            var x = bounds.minX
            for index in line.indices {
                let size = subviews[index].sizeThatFits(.unspecified)
                subviews[index].place(
                    at: CGPoint(x: x, y: y + (line.height - size.height) / 2),
                    proposal: ProposedViewSize(size)
                )
                x += size.width + spacing
            }
            y += line.height + lineSpacing
        }
    }

    private func lines(for subviews: Subviews, maxWidth: CGFloat) -> [Line] {
        var lines: [Line] = []
        var current = Line()
        for index in subviews.indices {
            let size = subviews[index].sizeThatFits(.unspecified)
            if !current.indices.isEmpty,
               current.width + spacing + size.width > maxWidth {
                lines.append(current)
                current = Line()
            }
            current.width += (current.indices.isEmpty ? 0 : spacing) + size.width
            current.height = max(current.height, size.height)
            current.indices.append(index)
        }
        if !current.indices.isEmpty {
            lines.append(current)
        }
        return lines
    }
}

private struct ProviderStatusView: View {
    let state: ProviderState?

    var body: some View {
        let presentation = ProviderStatusPresentation(state: state)

        // A working connection is the norm, so only VoiceOver hears about it.
        if presentation.isConnected {
            Color.clear
                .frame(width: 1, height: 1)
                .accessibilityElement()
                .accessibilityLabel(presentation.text)
        } else {
            Label(presentation.text, systemImage: presentation.systemImage)
                .font(.caption)
                .foregroundStyle(presentation.color)
                .labelStyle(.titleAndIcon)
                .lineLimit(1)
                .accessibilityLabel(presentation.text)
        }
    }
}

private struct ProviderStatusPresentation {
    let text: String
    let systemImage: String
    let color: Color
    var isConnected: Bool { text == Self.connected }

    private static let connected = "Connected"

    init(state: ProviderState?) {
        guard let state else {
            text = "Checking…"
            systemImage = "clock"
            color = .secondary
            return
        }

        if let failure = state.failure {
            switch failure.kind {
            case .authentication:
                text = "Not logged in"
                systemImage = "person.crop.circle.badge.exclamationmark"
                color = .orange
            case .rateLimited:
                text = "Rate limited"
                systemImage = "hourglass"
                color = .orange
            case .transient, .invalidResponse, .storage:
                text = state.snapshot == nil
                    ? "Temporarily unavailable"
                    : "Showing last update"
                systemImage = "exclamationmark.triangle"
                color = .orange
            }
            return
        }

        if state.snapshot != nil {
            text = Self.connected
            systemImage = "checkmark.circle.fill"
            color = .green
        } else {
            text = state.isRefreshing ? "Checking…" : "Waiting for usage"
            systemImage = "clock"
            color = .secondary
        }
    }
}
