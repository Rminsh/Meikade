//
//  MeikadeEndpoint.swift
//  Meikade
//
//  Created by Armin on 12/20/23.
//

import Foundation

enum MeikadeEndpoint: Equatable, Sendable {
    case explore
    case poets(keyword: String?, limit: Int, offset: Int)
    case poet(id: Int)
    case book(id: Int)
    case poem(id: Int)
    case verses(poemID: Int, limit: Int, offset: Int)
    case randomPoem(poetID: Int?)
    case relatedPoems(poemID: Int, limit: Int)
    case searchPoems(query: String, poetID: Int?, limit: Int, offset: Int)
    case searchVerses(query: String, poetID: Int?, limit: Int, offset: Int)
}

extension MeikadeEndpoint: Endpoint {
    var path: String {
        switch self {
        case .explore:
            return "/api/v4/explore"
        case .poets:
            return "/api/v4/user/search"
        case .poet(let id):
            return "/api/v4/user/\(id)"
        case .book(let id):
            return "/api/v4/book/\(id)"
        case .poem(let id):
            return "/api/v4/content/\(id)"
        case .verses(let poemID, _, _):
            return "/api/v4/content/\(poemID)/verses"
        case .randomPoem:
            return "/api/v4/content/random"
        case .relatedPoems(let poemID, _):
            return "/api/v4/content/\(poemID)/relateds"
        case .searchPoems:
            return "/api/v4/content/search"
        case .searchVerses:
            return "/api/v4/content/search/verses"
        }
    }

    var method: HTTPMethod {
        return .get
    }

    var header: [String : String]? {
        return ["Accept-Language": "fa"]
    }

    var urlParams: [URLQueryItem]? {
        switch self {
        case .poets(let keyword, let limit, let offset):
            var params: [URLQueryItem] = [
                .init(name: "limit", value: String(limit)),
                .init(name: "offset", value: String(offset)),
                .init(name: "sort_by_name", value: "true"),
            ]
            if let keyword, !keyword.isEmpty {
                params.append(.init(name: "keyword", value: keyword))
            }
            return params
        case .verses(_, let limit, let offset):
            return [
                .init(name: "limit", value: String(limit)),
                .init(name: "offset", value: String(offset)),
            ]
        case .randomPoem(let poetID):
            guard let poetID else { return nil }
            return [.init(name: "author_id", value: String(poetID))]
        case .relatedPoems(_, let limit):
            return [.init(name: "limit", value: String(limit))]
        case .searchPoems(let query, let poetID, let limit, let offset),
             .searchVerses(let query, let poetID, let limit, let offset):
            var params: [URLQueryItem] = [
                .init(name: "search", value: query),
                .init(name: "limit", value: String(limit)),
                .init(name: "offset", value: String(offset)),
            ]
            if let poetID {
                params.append(.init(name: "author_id", value: String(poetID)))
            }
            return params
        case .explore, .poet, .book, .poem:
            return nil
        }
    }

    var body: [String : Any]? {
        return nil
    }

    var cachePolicy: URLRequest.CachePolicy {
        switch self {
        case .randomPoem:
            return .reloadIgnoringLocalCacheData
        case .explore, .searchPoems, .searchVerses, .poets:
            return .useProtocolCachePolicy
        case .poet, .book, .poem, .verses, .relatedPoems:
            return .returnCacheDataElseLoad
        }
    }
}
