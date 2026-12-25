//
//  V4.swift
//  Meikade
//
//  Created by Armin on 12/20/26.
//

import Foundation

struct V4Response<Result: Decodable>: Decodable {
    let result: Result
}

// MARK: - User (a poet)

struct V4User: Codable {
    let id: Int
    let firstname: String?
    let lastname: String?
    let username: String?
    let avatar: String?
    let about: String?
    let home: String?
    let type: String?
    let totalContents: Int?
    let totalViews: Int?
    let books: [V4Book]?

    enum CodingKeys: String, CodingKey {
        case id, firstname, lastname, username, avatar, about, home, type, books
        case totalContents = "total_contents"
        case totalViews = "total_views"
    }

    init(
        id: Int,
        firstname: String?,
        lastname: String? = nil,
        username: String? = nil,
        avatar: String? = nil,
        about: String? = nil,
        home: String? = nil,
        type: String? = nil,
        totalContents: Int? = nil,
        totalViews: Int? = nil,
        books: [V4Book]? = nil
    ) {
        self.id = id
        self.firstname = firstname
        self.lastname = lastname
        self.username = username
        self.avatar = avatar
        self.about = about
        self.home = home
        self.type = type
        self.totalContents = totalContents
        self.totalViews = totalViews
        self.books = books
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decodeIntOrString(forKey: .id)
        firstname = try container.decodeIfPresent(String.self, forKey: .firstname)
        lastname = try container.decodeIfPresent(String.self, forKey: .lastname)
        username = try container.decodeIfPresent(String.self, forKey: .username)
        avatar = try container.decodeIfPresent(String.self, forKey: .avatar)
        about = try container.decodeIfPresent(String.self, forKey: .about)
        home = try container.decodeIfPresent(String.self, forKey: .home)
        type = try container.decodeIfPresent(String.self, forKey: .type)
        totalContents = try container.decodeIntOrStringIfPresent(forKey: .totalContents)
        totalViews = try container.decodeIntOrStringIfPresent(forKey: .totalViews)
        books = try container.decodeIfPresent([V4Book].self, forKey: .books)
    }

    var displayName: String {
        let parts = [firstname, lastname]
            .compactMap { $0?.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        if !parts.isEmpty { return parts.joined(separator: " ") }
        return username ?? ""
    }

    var isPoet: Bool {
        type == "poet"
    }
}

// MARK: - Book

struct V4Book: Codable {
    let id: Int
    let title: String
    let authorID: Int?
    let parentID: Int?
    let author: V4User?
    let totalContents: Int?
    let books: [V4Book]?
    let contents: [V4Content]?

    enum CodingKeys: String, CodingKey {
        case id, title, author, books, contents
        case authorID = "author_id"
        case parentID = "parent_id"
        case totalContents = "total_contents"
    }

    init(
        id: Int,
        title: String,
        authorID: Int?,
        parentID: Int? = nil,
        author: V4User? = nil,
        totalContents: Int? = nil,
        books: [V4Book]? = nil,
        contents: [V4Content]? = nil
    ) {
        self.id = id
        self.title = title
        self.authorID = authorID
        self.parentID = parentID
        self.author = author
        self.totalContents = totalContents
        self.books = books
        self.contents = contents
    }

    var poetID: Int? {
        authorID ?? author?.id
    }
}

// MARK: - Content (a poem)

struct V4Content: Codable {
    let id: Int
    let title: String
    let description: String?
    let ownerID: Int?
    let owner: V4User?
    let bookID: Int?
    let book: V4Book?
    let previousContentID: Int?
    let nextContentID: Int?
    let aiAnalize: V4Analysis?
    let poem: V4PoemBody?

    enum CodingKeys: String, CodingKey {
        case id, title, description, owner, book, poem
        case ownerID = "owner_id"
        case bookID = "book_id"
        case previousContentID = "previous_content_id"
        case nextContentID = "next_content_id"
        case aiAnalize = "ai_analize"
    }

    init(
        id: Int,
        title: String,
        description: String?,
        ownerID: Int?,
        owner: V4User? = nil,
        bookID: Int? = nil,
        book: V4Book? = nil,
        previousContentID: Int? = nil,
        nextContentID: Int? = nil,
        aiAnalize: V4Analysis? = nil,
        poem: V4PoemBody? = nil
    ) {
        self.id = id
        self.title = title
        self.description = description
        self.ownerID = ownerID
        self.owner = owner
        self.bookID = bookID
        self.book = book
        self.previousContentID = previousContentID
        self.nextContentID = nextContentID
        self.aiAnalize = aiAnalize
        self.poem = poem
    }

    var poetID: Int? {
        ownerID ?? owner?.id
    }

    func excerpt(lines: Int) -> String {
        description?
            .split(whereSeparator: \.isNewline)
            .prefix(lines)
            .joined(separator: "\n") ?? ""
    }
}

struct V4PoemBody: Codable {
    let phrase: String?
    let verses: [V4Verse]?
}

struct V4Analysis: Codable {
    let ganjoorAnalysis: String?

    enum CodingKeys: String, CodingKey {
        case ganjoorAnalysis = "ganjoor_analysis"
    }

    var text: String? {
        guard let value = ganjoorAnalysis?.trimmingCharacters(in: .whitespacesAndNewlines),
              !value.isEmpty
        else { return nil }
        return value
            .components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
            .joined(separator: " ")
    }
}

struct V4Verse: Codable {
    let id: Int
    let order: Int
    let position: Int
    let text: String?
    let aiAnalize: V4Analysis?

    enum CodingKeys: String, CodingKey {
        case id, order, position, text
        case aiAnalize = "ai_analize"
    }
}

struct V4VersesPage: Codable {
    let offset: Int?
    let verses: [V4Verse]
}

struct V4VerseMatch: Codable {
    let id: Int
    let text: String
    let content: V4Content
}

// MARK: - Mapping into app models

extension V4User {
    func asPoet() -> Poet {
        Poet(
            id: id,
            name: displayName,
            about: about ?? "",
            image: MeikadeMedia.url(for: avatar ?? ""),
            wikipedia: home ?? "",
            poemCount: totalContents ?? 0,
            views: totalViews ?? 0,
            books: (books ?? []).map { $0.asSummary(fallbackPoetID: id) }
        )
    }
}

extension V4Book {
    func asSummary(fallbackPoetID: Int? = nil) -> BookSummary {
        BookSummary(
            id: id,
            title: title,
            poetID: poetID ?? fallbackPoetID,
            poemCount: totalContents
        )
    }

    func asBook() -> Book {
        Book(
            id: id,
            title: title,
            poetID: poetID,
            poetName: author?.displayName ?? "",
            parentID: parentID,
            books: (books ?? []).map { $0.asSummary(fallbackPoetID: poetID) },
            poems: (contents ?? []).map { $0.asSummary(fallbackPoetID: poetID) }
        )
    }
}

extension V4Content {
    func asSummary(fallbackPoetID: Int? = nil) -> PoemSummary {
        PoemSummary(
            id: id,
            title: title,
            excerpt: excerpt(lines: 1),
            poetID: poetID ?? fallbackPoetID
        )
    }

    func asPoem(verses: [V4Verse]? = nil) -> Poem {
        Poem(
            id: id,
            title: title,
            poetID: poetID,
            poetName: owner?.displayName ?? "",
            poetImage: MeikadeMedia.url(for: owner?.avatar ?? ""),
            bookID: bookID ?? book?.id,
            bookTitle: book?.title ?? "",
            phrase: poem?.phrase ?? "",
            analysis: aiAnalize?.text,
            verses: (verses ?? poem?.verses ?? []).map { $0.asVerse() },
            previousID: previousContentID,
            nextID: nextContentID
        )
    }
}

extension V4VerseMatch {
    func asVerseMatch() -> VerseMatch {
        VerseMatch(
            id: id,
            text: text,
            poemID: content.id,
            poemTitle: content.title,
            poetName: content.owner?.displayName ?? ""
        )
    }
}

extension V4Verse {
    func asVerse() -> Verse {
        Verse(
            id: id,
            verseOrder: order,
            position: position,
            text: text,
            analysis: aiAnalize?.text
        )
    }
}
