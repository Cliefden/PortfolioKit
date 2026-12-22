import SwiftUI

/// One app of the portfolio, as listed in another app's "More from us" section
/// (``MoreFromUsSection``).
///
/// The built-in catalog (``all``) holds the outdoor family — Lunker, Sextant,
/// Otta and Equinox — with their real App Store IDs (from the crawik.com app
/// registry and App Store Connect). Names are brands and shown verbatim; pitches
/// are localized from PortfolioKit's own string catalog.
public struct PortfolioApp: Identifiable, Sendable, Hashable {
    /// Stable, lowercase slug ("lunker", "sextant", …) — the crawik.com slug.
    /// Pass it as `excluding:` and use it in telemetry.
    public let id: String
    /// Brand name, shown verbatim (never translated).
    public let name: String
    /// One-line pitch shown under the name.
    public let pitch: LocalizedStringResource
    /// Numeric App Store ID (the `id…` in an apps.apple.com link).
    public let appStoreID: UInt64
    /// SF Symbol drawn on the icon tile. (PortfolioKit does no networking, so
    /// there are no remote icon images.)
    public let systemImage: String
    /// Background colour of the icon tile.
    public let tint: Color

    public init(
        id: String,
        name: String,
        pitch: LocalizedStringResource,
        appStoreID: UInt64,
        systemImage: String,
        tint: Color
    ) {
        self.id = id
        self.name = name
        self.pitch = pitch
        self.appStoreID = appStoreID
        self.systemImage = systemImage
        self.tint = tint
    }

    // `LocalizedStringResource` isn't Hashable: an app is identified by its
    // slug and App Store ID.
    public static func == (lhs: PortfolioApp, rhs: PortfolioApp) -> Bool {
        lhs.id == rhs.id && lhs.appStoreID == rhs.appStoreID
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(id)
        hasher.combine(appStoreID)
    }
}

// MARK: - Catalog

extension PortfolioApp {
    /// Solunar fishing times. App Store ID from crawik.com `apps.ts` (also
    /// Lunker's `CatchShare.appStoreID`).
    public static let lunker = PortfolioApp(
        id: "lunker",
        name: "Lunker",
        pitch: .portfolioKit("Solunar fishing times for your spots",
                             comment: "More from us: one-line pitch for Lunker, a fishing app"),
        appStoreID: 6_768_325_136,
        systemImage: "fish.fill",
        tint: Color(hex: 0x1F6F5C)
    )

    /// Sailing companion. App Store ID from App Store Connect (bundle
    /// `com.sextant.crawik`; not yet in crawik.com `apps.ts`).
    public static let sextant = PortfolioApp(
        id: "sextant",
        name: "Sextant",
        pitch: .portfolioKit("Wind, tides and a logbook for sailors",
                             comment: "More from us: one-line pitch for Sextant, a sailing app"),
        appStoreID: 6_809_163_955,
        systemImage: "sailboat.fill",
        tint: Color(hex: 0x1B3A5C)
    )

    /// Hunting log. App Store ID from crawik.com `apps.ts` (also Otta's join page).
    public static let otta = PortfolioApp(
        id: "otta",
        name: "Otta",
        pitch: .portfolioKit("Hunting times and a private hunting log",
                             comment: "More from us: one-line pitch for Otta, a hunting app"),
        appStoreID: 6_769_559_084,
        systemImage: "scope",
        tint: Color(hex: 0x8A5A2B)
    )

    /// Sun & moon almanac. App Store ID from crawik.com `apps.ts`.
    public static let equinox = PortfolioApp(
        id: "equinox",
        name: "Equinox",
        pitch: .portfolioKit("Sunrise, sunset and moon phases for any place",
                             comment: "More from us: one-line pitch for Equinox, a sun and moon app"),
        appStoreID: 6_758_296_851,
        systemImage: "sun.horizon.fill",
        tint: Color(hex: 0xD9822B)
    )

    /// The outdoor family, in display order.
    public static let all: [PortfolioApp] = [.lunker, .sextant, .otta, .equinox]

    /// `apps` without the current app (matched on ``id``, case-insensitively),
    /// order kept. An unknown `currentAppID` returns every app.
    public static func siblings(of currentAppID: String, in apps: [PortfolioApp] = all) -> [PortfolioApp] {
        let current = currentAppID.lowercased()
        return apps.filter { $0.id.lowercased() != current }
    }
}

// MARK: - URLs

extension PortfolioApp {
    /// `itms-apps://apps.apple.com/app/id<ID>` — opens the App Store app directly
    /// (iOS, iPadOS, visionOS).
    public var appStoreURL: URL { Self.appStoreURL(appStoreID: appStoreID) }

    /// `https://apps.apple.com/app/id<ID>` — the web product page, for platforms
    /// without the `itms-apps` scheme and for sharing.
    public var webURL: URL { Self.webURL(appStoreID: appStoreID) }

    /// The URL ``MoreFromUsSection`` opens on this platform when it doesn't use
    /// an App Store overlay: ``appStoreURL`` on iOS/visionOS, ``webURL``
    /// elsewhere.
    public var storeURL: URL {
        #if os(iOS) || os(visionOS)
        appStoreURL
        #else
        webURL
        #endif
    }

    public static func appStoreURL(appStoreID: UInt64) -> URL {
        URL(string: "itms-apps://apps.apple.com/app/id\(appStoreID)")!
    }

    public static func webURL(appStoreID: UInt64) -> URL {
        URL(string: "https://apps.apple.com/app/id\(appStoreID)")!
    }
}
