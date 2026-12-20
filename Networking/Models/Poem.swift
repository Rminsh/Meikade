//
//  Poem.swift
//  Meikade
//
//  Created by Armin on 12/25/23.
//

import Foundation

struct Poem: Codable, Hashable, Identifiable, Sendable {
    let id: Int
    let title: String
    let poetID: Int?
    let poetName: String
    let poetImage: String
    let bookID: Int?
    let bookTitle: String
    let phrase: String
    let analysis: String?
    var verses: [Verse]
    let previousID: Int?
    let nextID: Int?

    var link: String {
        "page:/poet?id=\(poetID ?? 0)&poemId=\(id)"
    }

    var shareText: String {
        guard !verses.isEmpty else { return "" }
        let header = [title, poetName].filter { !$0.isEmpty }.joined(separator: "\n")
        let body = verses.compactMap(\.text).joined(separator: "\n")
        return header + "\n\n" + body
    }

    var hasVerseAnalyses: Bool {
        verses.contains { $0.analysis != nil }
    }

    var stanzas: [Stanza] {
        var result: [Stanza] = []
        for verse in verses {
            if verse.position == 1, let last = result.indices.last {
                result[last].verses.append(verse)
            } else {
                result.append(Stanza(verses: [verse]))
            }
        }
        return result
    }
}

struct Stanza: Identifiable, Hashable, Sendable {
    var verses: [Verse]

    var id: Int {
        verses.first?.id ?? 0
    }

    var analysis: String? {
        verses.lazy.compactMap(\.analysis).first
    }
}

extension Poem {
    private static let poemKey = "cachedPoemV4Key"

    static func loadCachedPoem() -> Poem? {
        guard let data = UserDefaults.standard.data(forKey: poemKey) else { return nil }
        return try? JSONDecoder().decode(Poem.self, from: data)
    }

    static func cachePoem(_ poem: Poem?) {
        if let poem, let data = try? JSONEncoder().encode(poem) {
            UserDefaults.standard.set(data, forKey: poemKey)
        } else {
            UserDefaults.standard.removeObject(forKey: poemKey)
        }
    }
}

extension Poem {
    static let placeholder = Poem(
        id: 2442,
        title: "غزل شمارهٔ ۳۱۳",
        poetID: 2,
        poetName: "حافظ",
        poetImage: "",
        bookID: 24,
        bookTitle: "غزلیات",
        phrase: "",
        analysis: nil,
        verses: [
            Verse(verseOrder: 1, position: 0, text: "بازآی ساقیا که هواخواه خدمتم"),
            Verse(verseOrder: 2, position: 1, text: "مشتاق بندگی و دعاگوی دولتم")
        ],
        previousID: nil,
        nextID: nil
    )

    static let preview = Poem(
        id: 2200,
        title: "غزل شماره ۷۱",
        poetID: 2,
        poetName: "حافظ",
        poetImage: "",
        bookID: 24,
        bookTitle: "غزلیات",
        phrase: "از سخن یاوه گویان ناراحت نشو تو همان راه راست را برو چون به نتیجه ی کارت اعتقاد داری.",
        analysis: "حافظ در این غزل از ریاکاری زاهدان ظاهرپرست سخن می‌گوید و راه رندان را می‌ستاید.",
        verses: Verse.preview,
        previousID: 2199,
        nextID: 2201
    )
}

enum PoemType: Hashable, Sendable {
    case poem(id: Int)
    case random(poetID: Int? = nil)
}
