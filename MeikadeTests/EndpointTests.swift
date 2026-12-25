//
//  EndpointTests.swift
//  MeikadeTests
//
//  Created by Armin on 11/16/24.
//

import Testing
import Foundation
@testable import Meikade

@Suite(.tags(.api))
struct EndpointTests {
    @Test(arguments: [
        MeikadeEndpoint.explore,
        .poets(keyword: nil, limit: 100, offset: 0),
        .poet(id: 2),
        .book(id: 24),
        .poem(id: 2130),
        .verses(poemID: 2130, limit: 500, offset: 0),
        .randomPoem(poetID: nil),
        .relatedPoems(poemID: 2130, limit: 10),
        .searchPoems(query: "ساقی", poetID: nil, limit: 20, offset: 0),
        .searchVerses(query: "ساقی", poetID: nil, limit: 20, offset: 0)
    ])
    func usesV4(_ endpoint: MeikadeEndpoint) {
        #expect(endpoint.method == .get)
        #expect(endpoint.path.hasPrefix("/api/v4/"))
        #expect(endpoint.header == ["Accept-Language": "fa"])
        #expect(endpoint.body == nil)
        #expect(endpoint.needsToken == false)
    }
    
    @Test("Paths") func paths() {
        #expect(MeikadeEndpoint.explore.path == "/api/v4/explore")
        #expect(MeikadeEndpoint.poet(id: 2).path == "/api/v4/user/2")
        #expect(MeikadeEndpoint.book(id: 24).path == "/api/v4/book/24")
        #expect(MeikadeEndpoint.poem(id: 2130).path == "/api/v4/content/2130")
        #expect(MeikadeEndpoint.verses(poemID: 2130, limit: 10, offset: 0).path == "/api/v4/content/2130/verses")
        #expect(MeikadeEndpoint.relatedPoems(poemID: 2130, limit: 10).path == "/api/v4/content/2130/relateds")
    }
    
    @Test("Poets") func poetsEndpoint() {
        let endpoint = MeikadeEndpoint.poets(keyword: "حافظ", limit: 100, offset: 200)
        #expect(endpoint.path == "/api/v4/user/search")
        #expect(endpoint.urlParams == [
            .init(name: "limit", value: "100"),
            .init(name: "offset", value: "200"),
            .init(name: "sort_by_name", value: "true"),
            .init(name: "keyword", value: "حافظ")
        ])
    }
    
    @Test("Random poem") func randomEndpoint() {
        #expect(MeikadeEndpoint.randomPoem(poetID: nil).urlParams == nil)
        #expect(MeikadeEndpoint.randomPoem(poetID: 2).urlParams == [.init(name: "author_id", value: "2")])
        #expect(MeikadeEndpoint.randomPoem(poetID: 2).cachePolicy == .reloadIgnoringLocalCacheData)
    }
    
    @Test("Search poems") func searchEndpoint() {
        let endpoint = MeikadeEndpoint.searchPoems(query: "ساقی", poetID: 2, limit: 20, offset: 40)
        #expect(endpoint.path == "/api/v4/content/search")
        #expect(endpoint.urlParams == [
            .init(name: "search", value: "ساقی"),
            .init(name: "limit", value: "20"),
            .init(name: "offset", value: "40"),
            .init(name: "author_id", value: "2")
        ])
    }
    
    @Test("Search verses") func searchVersesEndpoint() {
        let endpoint = MeikadeEndpoint.searchVerses(query: "ساقی", poetID: nil, limit: 20, offset: 40)
        #expect(endpoint.path == "/api/v4/content/search/verses")
        #expect(endpoint.urlParams == [
            .init(name: "search", value: "ساقی"),
            .init(name: "limit", value: "20"),
            .init(name: "offset", value: "40")
        ])
    }
}
