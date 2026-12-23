import Testing
import Foundation
@testable import PortfolioKit

private func resolve(_ resource: LocalizedStringResource, _ locale: String) -> String {
    var r = resource
    r.locale = Locale(identifier: locale)
    return String(localized: r)
}

private let privacy = URL(string: "https://example.com/privacy")!
private let support = URL(string: "https://example.com/support")!
private let terms = URL(string: "https://example.com/terms")!

@Suite struct LegalLinkTests {
    @Test func allCasesAreInRowOrder() {
        #expect(LegalLink.allCases == [.support, .privacyPolicy, .termsOfUse])
    }

    @Test func urlForEachLink() {
        let legal = LegalLinks(privacyPolicy: privacy, termsOfUse: terms, support: support)
        #expect(legal.url(for: .support) == support)
        #expect(legal.url(for: .privacyPolicy) == privacy)
        #expect(legal.url(for: .termsOfUse) == terms)
    }

    @Test func missingSupportHasNoURL() {
        let legal = LegalLinks(privacyPolicy: privacy)
        #expect(legal.url(for: .support) == nil)
        #expect(legal.url(for: .termsOfUse) == LegalLinks.appleStandardEULA)
    }

    @Test func symbolsAreDistinct() {
        #expect(Set(LegalLink.allCases.map(\.systemImage)).count == LegalLink.allCases.count)
    }

    @Test func titlesComeFromThePackageCatalog() {
        #expect(resolve(LegalLink.support.title, "en") == "Support")
        #expect(resolve(LegalLink.privacyPolicy.title, "en") == "Privacy Policy")
        #expect(resolve(LegalLink.termsOfUse.title, "en") == "Terms of Use")
        #expect(resolve(LegalLink.support.title, "fr") == "Assistance")
        #expect(resolve(LegalLink.privacyPolicy.title, "sv") == "Integritetspolicy")
        #expect(resolve(LegalLink.termsOfUse.title, "de") == "Nutzungsbedingungen")
        #expect(resolve(LegalLink.support.title, "ja") == "サポート")
    }
}

@Suite @MainActor struct LegalLinkFormRowsTests {
    @Test func defaultShowsAllThreeInOrder() {
        let rows = LegalLinkFormRows(LegalLinks(privacyPolicy: privacy, termsOfUse: terms, support: support))
        #expect(rows.shownLinks.map(\.link) == [.support, .privacyPolicy, .termsOfUse])
        #expect(rows.shownLinks.map(\.url) == [support, privacy, terms])
    }

    @Test func leavesOutSupportWithoutAURL() {
        let rows = LegalLinkFormRows(LegalLinks(privacyPolicy: privacy))
        #expect(rows.shownLinks.map(\.link) == [.privacyPolicy, .termsOfUse])
    }

    @Test func keepsTheCallersSelectionAndOrder() {
        let legal = LegalLinks(privacyPolicy: privacy, support: support)
        let rows = LegalLinkFormRows(legal, links: [.privacyPolicy, .support], showsIcons: false)
        #expect(rows.shownLinks.map(\.link) == [.privacyPolicy, .support])
    }

    @Test func versionRowBuilds() {
        // Smoke test: both initializers build without trapping.
        _ = VersionFormRow()
        _ = VersionFormRow("Build", systemImage: "info.circle", bundle: .main)
    }
}
