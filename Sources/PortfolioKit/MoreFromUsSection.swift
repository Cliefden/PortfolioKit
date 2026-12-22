import SwiftUI
#if os(iOS) && canImport(StoreKit)
import StoreKit
#endif

/// How a ``MoreFromUsSection`` row shows the App Store page.
public enum MoreFromUsPresentation: Sendable, Hashable {
    /// An `SKOverlay` banner on iOS (the user stays in the app); the store URL
    /// everywhere else.
    case automatic
    /// Always open ``PortfolioApp/storeURL`` (leaves the app).
    case storeLink
}

/// A native `Section` listing the portfolio's other apps — "More from us" —
/// one plain row per app (icon tile, name, pitch). Made for a `Form`/`List`:
/// unlike ``AboutSection`` it draws no card surface.
///
/// ```swift
/// Form {
///     MoreFromUsSection(excluding: "sextant") { app in
///         Telemetry.signal("moreFromUs.opened", ["app": app.id])
///     }
/// }
/// ```
///
/// A tap calls `onOpen` (for the app's own telemetry — PortfolioKit has none),
/// then shows the App Store page per `presentation`. Renders nothing when no
/// app is left after excluding the current one.
public struct MoreFromUsSection: View {
    private let title: LocalizedStringResource
    private let apps: [PortfolioApp]
    private let presentation: MoreFromUsPresentation
    private let onOpen: (@MainActor (PortfolioApp) -> Void)?

    /// - Parameters:
    ///   - currentAppID: the running app's ``PortfolioApp/id`` ("sextant"); left out of the list.
    ///   - apps: the catalog to list; defaults to ``PortfolioApp/all``.
    ///   - title: section header; defaults to the package's localized "More from us".
    ///   - presentation: overlay (iOS) or store link; see ``MoreFromUsPresentation``.
    ///   - onOpen: called on every tap, before the store page is shown.
    public init(
        excluding currentAppID: String,
        apps: [PortfolioApp] = PortfolioApp.all,
        title: LocalizedStringResource = .portfolioKit("More from us",
                                                       comment: "Settings section listing the developer's other apps"),
        presentation: MoreFromUsPresentation = .automatic,
        onOpen: (@MainActor (PortfolioApp) -> Void)? = nil
    ) {
        self.title = title
        self.apps = PortfolioApp.siblings(of: currentAppID, in: apps)
        self.presentation = presentation
        self.onOpen = onOpen
    }

    public var body: some View {
        if !apps.isEmpty {
            Section {
                MoreFromUsRows(apps: apps, presentation: presentation, onOpen: onOpen)
            } header: {
                Text(title)
            }
        }
    }
}

/// The rows alone, for apps that want them inside a section of their own.
public struct MoreFromUsRows: View {
    @Environment(\.openURL) private var openURL

    private let apps: [PortfolioApp]
    private let presentation: MoreFromUsPresentation
    private let onOpen: (@MainActor (PortfolioApp) -> Void)?

    #if os(iOS) && canImport(StoreKit)
    @State private var overlayApp: PortfolioApp?
    #endif

    public init(
        apps: [PortfolioApp],
        presentation: MoreFromUsPresentation = .automatic,
        onOpen: (@MainActor (PortfolioApp) -> Void)? = nil
    ) {
        self.apps = apps
        self.presentation = presentation
        self.onOpen = onOpen
    }

    public var body: some View {
        rows
        #if os(iOS) && canImport(StoreKit)
            .appStoreOverlay(isPresented: overlayBinding) {
                SKOverlay.AppConfiguration(
                    appIdentifier: String(overlayApp?.appStoreID ?? 0),
                    position: .bottom
                )
            }
        #endif
    }

    private var rows: some View {
        ForEach(apps) { app in
            Button {
                open(app)
            } label: {
                MoreFromUsRowLabel(app: app)
            }
            .accessibilityHint(Text(.portfolioKit("Opens the App Store.",
                                                  comment: "Accessibility hint on a More from us row")))
        }
    }

    private func open(_ app: PortfolioApp) {
        onOpen?(app)
        #if os(iOS) && canImport(StoreKit)
        if presentation == .automatic {
            showOverlay(for: app)
            return
        }
        #endif
        openURL(app.storeURL)
    }

    #if os(iOS) && canImport(StoreKit)
    private var overlayBinding: Binding<Bool> {
        Binding(
            get: { overlayApp != nil },
            set: { if !$0 { overlayApp = nil } }
        )
    }

    private func showOverlay(for app: PortfolioApp) {
        guard let shown = overlayApp, shown != app else {
            overlayApp = app
            return
        }
        // Another app's overlay is up: the configuration is read on
        // presentation, so dismiss it first and present the new one after.
        overlayApp = nil
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(350))
            overlayApp = app
        }
    }
    #endif
}

/// Icon tile + name + pitch, the label of one row.
struct MoreFromUsRowLabel: View {
    let app: PortfolioApp
    @ScaledMetric(relativeTo: .body) private var iconSize: CGFloat = 36

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: app.systemImage)
                .font(.system(size: iconSize * 0.5, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: iconSize, height: iconSize)
                .background(app.tint.gradient, in: RoundedRectangle(cornerRadius: iconSize * 0.225, style: .continuous))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(verbatim: app.name)
                    .foregroundStyle(.primary)
                Text(app.pitch)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
            Image(systemName: "arrow.up.right")
                .font(.caption)
                .foregroundStyle(.secondary)
                .accessibilityHidden(true)
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}
