//
//  Book.swift
//  Meikade
//
//  Created by Armin on 12/20/26.
//

import Foundation

struct BookSummary: Codable, Hashable, Identifiable, Sendable {
    let id: Int
    let title: String
    let poetID: Int?
    let poemCount: Int?

    var link: String {
        "page:/poet?id=\(poetID ?? 0)&catId=\(id)"
    }
}

struct Book: Hashable, Identifiable, Sendable {
    let id: Int
    let title: String
    let poetID: Int?
    let poetName: String
    let parentID: Int?
    let books: [BookSummary]
    let poems: [PoemSummary]

    var isEmpty: Bool {
        books.isEmpty && poems.isEmpty
    }
}

struct PoemSummary: Codable, Hashable, Identifiable, Sendable {
    let id: Int
    let title: String
    let excerpt: String
    let poetID: Int?

    var link: String {
        "page:/poet?id=\(poetID ?? 0)&poemId=\(id)"
    }
}
