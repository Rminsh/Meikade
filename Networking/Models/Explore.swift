//
//  Explore.swift
//  Meikade
//
//  Created by Armin on 12/20/23.
//

import Foundation

enum MeikadeMedia {
    static let baseURL = "https://api.meikade.com/api/v4"
    static let assetBaseURL = "https://app.meikade.com"
    
    static func url(for path: String) -> String {
        guard !path.isEmpty else { return "" }
        if path.contains("://") { return path }
        if path.hasPrefix("/") {
            return baseURL + path
        }
        return baseURL + "/" + path
    }
}

// MARK: - View model

enum ExploreSectionKind: Int, Comparable, Sendable {
    case shortcuts
    case poets
    case poems
    case books
    
    static func < (lhs: Self, rhs: Self) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
    
    static func resolve(apiTitle: String, isMainMenu: Bool) -> ExploreSectionKind {
        if isMainMenu { return .shortcuts }
        switch apiTitle {
        case "top_users":
            return .poets
        case "top_rated_contents", "top_viewed_contents":
            return .poems
        case "top_rated_books", "top_viewed_books":
            return .books
        default:
            return .poems
        }
    }
}

public struct ExploreSection: Identifiable, Sendable {
    public let id: String
    let kind: ExploreSectionKind
    let section: String
    let modelData: [ExploreSectionItem]
    
    var showsHeader: Bool {
        kind != .shortcuts
    }
}

public struct ExploreSectionItem: Identifiable, Hashable, Sendable {
    public let id: String
    let title: String
    let subtitle: String
    let caption: String
    let image: String
    let link: String
    
    var imageURL: URL? {
        URL(string: image)
    }
    
    var systemImage: String {
        switch id {
        case "static-poets": return "person.3.fill"
        case "static-random": return "shuffle"
        case "static-faal": return "sparkles"
        default: return "text.book.closed"
        }
    }
}

// MARK: - v4 API

struct V4ExploreResponse: Codable {
    let result: V4ExploreResult
}

struct V4ExploreResult: Codable {
    let rows: [V4ExploreRow]
    
    func sections(excludingNames: Set<String> = ["روح‌الله خمینی"]) -> [ExploreSection] {
        rows
            .compactMap { $0.asSection(excludingNames: excludingNames) }
            .sorted { $0.kind < $1.kind }
    }
}

struct V4ExploreRow: Codable {
    let title: String
    let mainMenu: Bool
    let users: [V4User]?
    let books: [V4Book]?
    let contents: [V4Content]?
    
    enum CodingKeys: String, CodingKey {
        case title
        case mainMenu = "main_menu"
        case users, books, contents
    }
    
    func asSection(excludingNames: Set<String>) -> ExploreSection? {
        if mainMenu {
            return ExploreSection(
                id: title,
                kind: .shortcuts,
                section: Self.localizedTitle(for: title),
                modelData: Self.mainMenuItems
            )
        }
        
        let items: [ExploreSectionItem]
        if let users, !users.isEmpty {
            items = users.compactMap { $0.asExploreItem() }
        } else if let contents, !contents.isEmpty {
            items = contents.compactMap { $0.asExploreItem() }
        } else if let books, !books.isEmpty {
            items = books.compactMap { $0.asExploreItem() }
        } else {
            return nil
        }
        
        let visibleItems = items.filter { !excludingNames.contains($0.title) }
        guard !visibleItems.isEmpty else { return nil }
        
        return ExploreSection(
            id: title,
            kind: ExploreSectionKind.resolve(apiTitle: title, isMainMenu: mainMenu),
            section: Self.localizedTitle(for: title),
            modelData: visibleItems
        )
    }
    
    static func localizedTitle(for key: String) -> String {
        switch key {
        case "top_users": return "Featured poets"
        case "main_menu": return "Main menu"
        case "top_rated_contents": return "Top rated poems"
        case "top_viewed_contents": return "Most viewed poems"
        case "top_rated_books": return "Top rated books"
        case "top_viewed_books": return "Most viewed books"
        default: return key
        }
    }
    
    static let mainMenuItems: [ExploreSectionItem] = [
        ExploreSectionItem(
            id: "static-poets",
            title: "All Poets",
            subtitle: "",
            caption: "",
            image: MeikadeMedia.assetBaseURL + "/assets/images/poets.jpg",
            link: "page:/poets"
        ),
        ExploreSectionItem(
            id: "static-random",
            title: "Random Poem",
            subtitle: "",
            caption: "",
            image: MeikadeMedia.assetBaseURL + "/assets/images/random.jpg",
            link: "page:/poem/random"
        ),
        ExploreSectionItem(
            id: "static-faal",
            title: "Hafez Divination",
            subtitle: "",
            caption: "",
            image: MeikadeMedia.assetBaseURL + "/assets/images/faal.jpg",
            link: "page:/poem/hafiz_faal"
        )
    ]
}

// MARK: - Explore items from the shared v4 payloads

extension V4User {
    func asExploreItem() -> ExploreSectionItem? {
        let name = displayName
        guard !name.isEmpty else { return nil }
        return ExploreSectionItem(
            id: "user-\(id)",
            title: name,
            subtitle: "",
            caption: "",
            image: MeikadeMedia.url(for: avatar ?? ""),
            link: "page:/poet?id=\(id)"
        )
    }
}

extension V4Book {
    func asExploreItem() -> ExploreSectionItem? {
        guard let poetID else { return nil }
        return ExploreSectionItem(
            id: "book-\(id)",
            title: title,
            subtitle: author?.displayName ?? "",
            caption: "",
            image: MeikadeMedia.url(for: author?.avatar ?? ""),
            link: "page:/poet?id=\(poetID)&catId=\(id)"
        )
    }
}

extension V4Content {
    func asExploreItem() -> ExploreSectionItem? {
        guard let poetID else { return nil }
        return ExploreSectionItem(
            id: "content-\(id)",
            title: title,
            subtitle: excerpt(lines: 2),
            caption: owner?.displayName ?? "",
            image: MeikadeMedia.url(for: owner?.avatar ?? ""),
            link: "page:/poet?id=\(poetID)&poemId=\(id)"
        )
    }
}

struct ExploreFeed: Sendable {
    var shortcuts: [ExploreSectionItem]
    var featuredPoem: ExploreSectionItem?
    var sections: [ExploreSection]
    
    init(sections: [ExploreSection]) {
        var shortcuts: [ExploreSectionItem] = []
        var featuredPoem: ExploreSectionItem?
        var remaining: [ExploreSection] = []
        
        for section in sections {
            switch section.kind {
            case .shortcuts:
                shortcuts = section.modelData
            case .poems where featuredPoem == nil:
                featuredPoem = section.modelData.first
                let rest = Array(section.modelData.dropFirst())
                if !rest.isEmpty {
                    remaining.append(
                        ExploreSection(
                            id: section.id,
                            kind: section.kind,
                            section: section.section,
                            modelData: rest
                        )
                    )
                }
            default:
                remaining.append(section)
            }
        }
        
        self.shortcuts = shortcuts
        self.featuredPoem = featuredPoem
        self.sections = remaining
    }
    
    init(
        shortcuts: [ExploreSectionItem],
        featuredPoem: ExploreSectionItem?,
        sections: [ExploreSection]
    ) {
        self.shortcuts = shortcuts
        self.featuredPoem = featuredPoem
        self.sections = sections
    }
    
    func forWatch() -> ExploreFeed {
        var seen: Set<ExploreSectionKind> = []
        let trimmed = sections.compactMap { section -> ExploreSection? in
            guard seen.insert(section.kind).inserted else { return nil }
            let limit = section.kind == .poets ? 8 : 5
            let items = Array(section.modelData.prefix(limit))
            guard !items.isEmpty else { return nil }
            return ExploreSection(
                id: section.id,
                kind: section.kind,
                section: section.section,
                modelData: items
            )
        }
        return ExploreFeed(
            shortcuts: shortcuts,
            featuredPoem: featuredPoem,
            sections: trimmed
        )
    }
}

extension ExploreSection {
    static let samples: [ExploreSection] = [
        ExploreSection(
            id: "main_menu",
            kind: .shortcuts,
            section: "Main menu",
            modelData: V4ExploreRow.mainMenuItems
        ),
        ExploreSection(
            id: "top_users",
            kind: .poets,
            section: "Featured poets",
            modelData: [
                ExploreSectionItem(id: "user-2", title: "حافظ", subtitle: "", caption: "", image: "", link: "page:/poet?id=2"),
                ExploreSectionItem(id: "user-7", title: "سعدی", subtitle: "", caption: "", image: "", link: "page:/poet?id=7"),
                ExploreSectionItem(id: "user-5", title: "مولوی", subtitle: "", caption: "", image: "", link: "page:/poet?id=5"),
                ExploreSectionItem(id: "user-3", title: "خیام", subtitle: "", caption: "", image: "", link: "page:/poet?id=3")
            ]
        ),
        ExploreSection(
            id: "top_rated_contents",
            kind: .poems,
            section: "Top rated poems",
            modelData: [
                ExploreSectionItem(
                    id: "content-2130",
                    title: "غزل شمارهٔ ۱",
                    subtitle: "الا یا ایها الساقی ادر کاسا و ناولها\nکه عشق آسان نمود اول ولی افتاد مشکل‌ها",
                    caption: "حافظ",
                    image: "",
                    link: "page:/poet?id=2&poemId=2130"
                ),
                ExploreSectionItem(
                    id: "content-2132",
                    title: "غزل شمارهٔ ۳",
                    subtitle: "اگر آن ترک شیرازی به دست آرد دل ما را\nبه خال هندویش بخشم سمرقند و بخارا را",
                    caption: "حافظ",
                    image: "",
                    link: "page:/poet?id=2&poemId=2132"
                )
            ]
        ),
        ExploreSection(
            id: "top_rated_books",
            kind: .books,
            section: "Top rated books",
            modelData: [
                ExploreSectionItem(id: "book-24", title: "غزلیات", subtitle: "حافظ", caption: "", image: "", link: "page:/poet?id=2&catId=24"),
                ExploreSectionItem(id: "book-120", title: "غزلیات", subtitle: "سعدی", caption: "", image: "", link: "page:/poet?id=7&catId=120")
            ]
        )
    ]
    
    static let placeholders: [ExploreSection] = samples
}
