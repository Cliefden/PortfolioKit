import SwiftUI

// Native `Form`/`List` rows for the About and legal links.
//
// ``AboutSection``, ``InfoRow`` and ``LegalLinkRow`` draw their own card
// surfaces for a `ScrollView` settings screen; inside a `Form` those surfaces
// double-inset. The rows below draw no surface: put them in the app's own
// `Section`, next to its own rows, and they look like every other Form row.

/// One of the links a ``LegalLinks`` holds, with its built-in title and symbol.
public enum LegalLink: String, CaseIterable, Sendable, Hashable, Identifiable {
    case support
    case privacyPolicy
    case termsOfUse

    public var id: Self { self }

    /// The row title, localized from PortfolioKit's own string catalog.
    public var title: LocalizedStringResource {
        switch self {
        case .support: .portfolioKit("Support")
        case .privacyPolicy: .portfolioKit("Privacy Policy")
        case .termsOfUse: .portfolioKit("Terms of Use")
        }
    }

    /// The SF Symbol shown when ``LegalLinkFormRows`` shows icons.
    public var systemImage: String {
        switch self {
        case .support: "questionmark.circle"
        case .privacyPolicy: "hand.raised"
        case .termsOfUse: "doc.text"
        }
    }
}

extension LegalLinks {
    /// The URL for `link`; `nil` only for ``LegalLink/support`` when the app
    /// has no support page.
    public func url(for link: LegalLink) -> URL? {
        switch link {
        case .support: support
        case .privacyPolicy: privacyPolicy
        case .termsOfUse: termsOfUse
        }
    }
}

/// Plain `Link` rows for a ``LegalLinks``, made for a `Form`/`List`: no card
/// surface, so they sit in the app's own `Section`. One row per entry of
/// `links`, in that order; a link without a URL (no support page) is left out.
///
/// ```swift
/// Section("Help & Legal") {
///     LegalLinkFormRows(.lunker, links: [.support, .privacyPolicy])
///     ReportIssueRow()
/// }
/// ```
///
/// The titles ("Support", "Privacy Policy", "Terms of Use") come from the
/// package catalog. Rows are SwiftUI `Link`s, so they take the Form's tint and
/// open the URL through the environment's `openURL`.
public struct LegalLinkFormRows: View {
    private let legal: LegalLinks
    private let links: [LegalLink]
    private let showsIcons: Bool

    /// - Parameters:
    ///   - legal: the app's URLs.
    ///   - links: which rows to show, in order. Defaults to Support, Privacy
    ///     Policy, Terms of Use.
    ///   - showsIcons: a `Label` with ``LegalLink/systemImage`` (default), or
    ///     the title alone.
    public init(_ legal: LegalLinks, links: [LegalLink] = LegalLink.allCases, showsIcons: Bool = true) {
        self.legal = legal
        self.links = links
        self.showsIcons = showsIcons
    }

    /// The rows that will show: `links` minus any without a URL.
    var shownLinks: [(link: LegalLink, url: URL)] {
        links.compactMap { link in legal.url(for: link).map { (link, $0) } }
    }

    public var body: some View {
        ForEach(shownLinks, id: \.link) { row in
            Link(destination: row.url) {
                if showsIcons {
                    Label { Text(row.link.title) } icon: { Image(systemName: row.link.systemImage) }
                } else {
                    Text(row.link.title)
                }
            }
        }
    }
}

/// The app's version and build ("1.4 (212)") as a native `LabeledContent`
/// row, for a `Form`/`List`. The ``InfoRow``-free counterpart of the version
/// row in ``AboutSection``.
///
/// ```swift
/// Section("About") {
///     VersionFormRow()
///     // the app's own rows
/// }
/// ```
public struct VersionFormRow: View {
    private let title: LocalizedStringResource
    private let systemImage: String?
    private let bundle: Bundle

    /// - Parameters:
    ///   - title: defaults to the package's localized "Version".
    ///   - systemImage: an optional SF Symbol for the label.
    ///   - bundle: the bundle whose ``Foundation/Bundle/versionAndBuild`` is shown.
    public init(
        _ title: LocalizedStringResource = .portfolioKit("Version"),
        systemImage: String? = nil,
        bundle: Bundle = .main
    ) {
        self.title = title
        self.systemImage = systemImage
        self.bundle = bundle
    }

    public var body: some View {
        LabeledContent {
            Text(verbatim: bundle.versionAndBuild)
        } label: {
            if let systemImage {
                Label { Text(title) } icon: { Image(systemName: systemImage) }
            } else {
                Text(title)
            }
        }
    }
}
