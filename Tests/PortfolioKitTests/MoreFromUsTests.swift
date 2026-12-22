import Testing
import Foundation
@testable import PortfolioKit

private func resolve(_ resource: LocalizedStringResource, _ locale: String) -> String {
    var r = resource
    r.locale = Locale(identifier: locale)
    return String(localized: r)
}

@Suite struct PortfolioAppCatalogTests {
    @Test func catalogHasTheOutdoorFamilyInOrder() {
        #expect(PortfolioApp.all.map(\.id) == ["lunker", "sextant", "otta", "equinox"])
        #expect(Set(PortfolioApp.all.map(\.id)).count == PortfolioApp.all.count)
        #expect(Set(PortfolioApp.all.map(\.appStoreID)).count == PortfolioApp.all.count)
    }

    @Test func appStoreIDsMatchTheRegistry() {
        #expect(PortfolioApp.lunker.appStoreID == 6768325136)
        #expect(PortfolioApp.sextant.appStoreID == 6809163955)
        #expect(PortfolioApp.otta.appStoreID == 6769559084)
        #expect(PortfolioApp.equinox.appStoreID == 6758296851)
    }

    @Test func siblingsLeaveOutTheCurrentAppAndKeepOrder() {
        #expect(PortfolioApp.siblings(of: "sextant").map(\.id) == ["lunker", "otta", "equinox"])
        #expect(PortfolioApp.siblings(of: "lunker").map(\.id) == ["sextant", "otta", "equinox"])
        #expect(PortfolioApp.siblings(of: "equinox").map(\.id) == ["lunker", "sextant", "otta"])
    }

    @Test func siblingsMatchCaseInsensitively() {
        #expect(PortfolioApp.siblings(of: "Sextant").map(\.id) == ["lunker", "otta", "equinox"])
    }

    @Test func unknownCurrentAppKeepsEveryApp() {
        #expect(PortfolioApp.siblings(of: "nassau") == PortfolioApp.all)
        #expect(PortfolioApp.siblings(of: "") == PortfolioApp.all)
    }

    @Test func siblingsOfACustomCatalog() {
        let apps: [PortfolioApp] = [.otta, .lunker]
        #expect(PortfolioApp.siblings(of: "otta", in: apps) == [.lunker])
        #expect(PortfolioApp.siblings(of: "lunker", in: [.lunker]).isEmpty)
    }

    @MainActor
    @Test func sectionFiltersAtInit() {
        // Smoke test: building the section with the current app excluded doesn't trap.
        _ = MoreFromUsSection(excluding: "sextant") { _ in }
        _ = MoreFromUsSection(excluding: "lunker", apps: [.lunker], presentation: .storeLink)
    }
}

@Suite struct PortfolioAppURLTests {
    @Test func appStoreURLUsesTheItmsAppsScheme() {
        #expect(PortfolioApp.sextant.appStoreURL.absoluteString == "itms-apps://apps.apple.com/app/id6809163955")
        #expect(PortfolioApp.appStoreURL(appStoreID: 123).absoluteString == "itms-apps://apps.apple.com/app/id123")
    }

    @Test func webURLIsTheHTTPSProductPage() {
        #expect(PortfolioApp.lunker.webURL.absoluteString == "https://apps.apple.com/app/id6768325136")
        #expect(PortfolioApp.webURL(appStoreID: 6758296851).absoluteString == "https://apps.apple.com/app/id6758296851")
    }

    @Test func storeURLDependsOnPlatform() {
        #if os(iOS) || os(visionOS)
        #expect(PortfolioApp.otta.storeURL == PortfolioApp.otta.appStoreURL)
        #else
        #expect(PortfolioApp.otta.storeURL == PortfolioApp.otta.webURL)
        #endif
    }

    @Test func everyCatalogURLHasHostAndNumericID() {
        for app in PortfolioApp.all {
            #expect(app.appStoreURL.host == "apps.apple.com")
            #expect(app.webURL.lastPathComponent == "id\(app.appStoreID)")
        }
    }
}

@Suite struct MoreFromUsLocalizationTests {
    @Test func titleIsLocalized() {
        let title: LocalizedStringResource = .portfolioKit("More from us")
        #expect(resolve(title, "en") == "More from us")
        #expect(resolve(title, "sv") == "Mer från oss")
        #expect(resolve(title, "de") == "Mehr von uns")
        #expect(resolve(title, "fr") == "Nos autres apps")
        #expect(resolve(title, "es") == "Más apps nuestras")
    }

    @Test func pitchesAreLocalized() {
        #expect(resolve(PortfolioApp.sextant.pitch, "en") == "Wind, tides and a logbook for sailors")
        #expect(resolve(PortfolioApp.sextant.pitch, "sv") == "Vind, tidvatten och loggbok för seglare")
        #expect(resolve(PortfolioApp.lunker.pitch, "de") == "Solunare Angelzeiten für deine Spots")
        #expect(resolve(PortfolioApp.otta.pitch, "fr") == "Horaires de chasse et carnet de chasse privé")
        #expect(resolve(PortfolioApp.equinox.pitch, "es") == "Amanecer, atardecer y fases lunares en cualquier lugar")
    }

    @Test func everyPitchHasTheFiveMainLanguages() {
        for app in PortfolioApp.all {
            let en = resolve(app.pitch, "en")
            for locale in ["sv", "de", "fr", "es"] {
                #expect(resolve(app.pitch, locale) != en, "\(app.id) \(locale)")
            }
        }
    }
}
