//
//  MeikadeService.swift
//  Meikade
//
//  Created by Armin on 12/20/23.
//

import Foundation

protocol MeikadeServiceable: Sendable {
    func getExplore() async throws -> [ExploreSection]

    // MARK: - Poets
    func getPoets(keyword: String?, limit: Int, offset: Int) async throws -> [Poet]
    func getAllPoets() async throws -> [Poet]
    func getPoet(id: Int) async throws -> Poet

    // MARK: - Books
    func getBook(id: Int) async throws -> Book

    // MARK: - Poems
    func getPoem(id: Int) async throws -> Poem
    func getRandomPoem(poetID: Int?, withAllVerses: Bool) async throws -> Poem
    func getVerses(poemID: Int) async throws -> [Verse]
    func getRelatedPoems(poemID: Int, limit: Int) async throws -> [Poem]
    func searchPoems(query: String, poetID: Int?, limit: Int, offset: Int) async throws -> [Poem]
    func searchVerses(query: String, poetID: Int?, limit: Int, offset: Int) async throws -> [VerseMatch]
}

struct MeikadeService: HTTPClient, MeikadeServiceable {
    func getExplore() async throws -> [ExploreSection] {
        return try await sendRequest(
            endpoint: MeikadeEndpoint.explore,
            responseModel: V4ExploreResponse.self
        ).result.sections()
    }

    // MARK: - Poets
    func getPoets(keyword: String?, limit: Int, offset: Int) async throws -> [Poet] {
        return try await sendRequest(
            endpoint: MeikadeEndpoint.poets(keyword: keyword, limit: limit, offset: offset),
            responseModel: V4Response<[V4User]>.self
        ).result
            .filter(\.isPoet)
            .map { $0.asPoet() }
    }

    func getAllPoets() async throws -> [Poet] {
        let pageSize = 100
        var poets: [Poet] = []
        var offset = 0
        while true {
            let page = try await sendRequest(
                endpoint: MeikadeEndpoint.poets(keyword: nil, limit: pageSize, offset: offset),
                responseModel: V4Response<[V4User]>.self
            ).result
            poets += page.filter(\.isPoet).map { $0.asPoet() }
            guard page.count == pageSize else { break }
            offset += pageSize
        }
        return poets
    }

    func getPoet(id: Int) async throws -> Poet {
        return try await sendRequest(
            endpoint: MeikadeEndpoint.poet(id: id),
            responseModel: V4Response<V4User>.self
        ).result.asPoet()
    }

    // MARK: - Books
    func getBook(id: Int) async throws -> Book {
        return try await sendRequest(
            endpoint: MeikadeEndpoint.book(id: id),
            responseModel: V4Response<V4Book>.self
        ).result.asBook()
    }

    // MARK: - Poems
    func getPoem(id: Int) async throws -> Poem {
        async let content = sendRequest(
            endpoint: MeikadeEndpoint.poem(id: id),
            responseModel: V4Response<V4Content>.self
        ).result
        async let verses = getV4Verses(poemID: id)
        return try await content.asPoem(verses: verses)
    }

    func getRandomPoem(poetID: Int? = nil, withAllVerses: Bool = true) async throws -> Poem {
        let content = try await sendRequest(
            endpoint: MeikadeEndpoint.randomPoem(poetID: poetID),
            responseModel: V4Response<V4Content>.self
        ).result
        guard withAllVerses else {
            return content.asPoem()
        }
        return try await content.asPoem(verses: getV4Verses(poemID: content.id))
    }

    func getVerses(poemID: Int) async throws -> [Verse] {
        return try await getV4Verses(poemID: poemID).map { $0.asVerse() }
    }

    func getRelatedPoems(poemID: Int, limit: Int = 10) async throws -> [Poem] {
        return try await sendRequest(
            endpoint: MeikadeEndpoint.relatedPoems(poemID: poemID, limit: limit),
            responseModel: V4Response<[V4Content]>.self
        ).result.map { $0.asPoem() }
    }

    func searchPoems(query: String, poetID: Int? = nil, limit: Int = 20, offset: Int = 0) async throws -> [Poem] {
        return try await sendRequest(
            endpoint: MeikadeEndpoint.searchPoems(query: query, poetID: poetID, limit: limit, offset: offset),
            responseModel: V4Response<[V4Content]>.self
        ).result.map { $0.asPoem() }
    }

    func searchVerses(query: String, poetID: Int? = nil, limit: Int = 20, offset: Int = 0) async throws -> [VerseMatch] {
        return try await sendRequest(
            endpoint: MeikadeEndpoint.searchVerses(query: query, poetID: poetID, limit: limit, offset: offset),
            responseModel: V4Response<[V4VerseMatch]>.self
        ).result.map { $0.asVerseMatch() }
    }

    private func getV4Verses(poemID: Int) async throws -> [V4Verse] {
        let pageSize = 500
        var verses: [V4Verse] = []
        while true {
            let page = try await sendRequest(
                endpoint: MeikadeEndpoint.verses(poemID: poemID, limit: pageSize, offset: verses.count),
                responseModel: V4Response<V4VersesPage>.self
            ).result.verses
            verses += page
            guard page.count == pageSize else { break }
        }
        return verses
    }
}
