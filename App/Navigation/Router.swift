//
//  Router.swift
//  Meikade
//
//  Created by Armin on 12/25/23.
//

import SwiftUI
import RegexBuilder

enum Router: Equatable {
    case allPoets
    case poet(poetID: Int)
    case book(bookID: Int)
    case poem(poemID: Int)
    case randomPoem
    case hafizFaal
}

extension Router {
    static let hafezFaalBookID = 10001
    
    static func route(for link: String) -> Router? {
        switch link {
        case "page:/poets":
            return .allPoets
        case "page:/poem/random":
            return .randomPoem
        case "page:/poem/hafiz_faal":
            return .hafizFaal
        default:
            return parse(link: link)
        }
    }
    
    static func parse(link: String) -> Router? {
        if let result = link.wholeMatch(of: /page\:\/poet\?id\=(\d+).+poemId\=(\d+)/),
           let poemID = Int(result.2) {
            return .poem(poemID: poemID)
        } else if let result = link.wholeMatch(of: /page\:\/poet\?id\=(\d+).+catId\=(\d+)/),
                  let bookID = Int(result.2) {
            return bookID == hafezFaalBookID ? .hafizFaal : .book(bookID: bookID)
        } else if let result = link.wholeMatch(of: /page\:\/poet\?id\=(\d+)/),
                  let poetID = Int(result.1) {
            return .poet(poetID: poetID)
        } else {
            return nil
        }
    }
}
    
struct RouterView: View {
    var link: String? = nil
    var title: String? = nil
    @State var loading: Bool = true
    @State var route: Router? = nil
    
    var body: some View {
        Group {
            switch route {
            case .allPoets:
                PoetsListView()
            case .randomPoem:
                PoemView(poemType: .random())
            case .hafizFaal:
                HafezFaalView()
            case .poem(let poemID):
                PoemView(poemType: .poem(id: poemID))
            case .poet(let poetID):
                PoetView(poetID: poetID)
            case .book(let bookID):
                BookView(bookID: bookID, title: title ?? "")
            case nil:
                emptyState
            }
        }
        .task {
            if let link {
                route = Router.route(for: link)
            }
            loading = false
        }
    }
    
    var emptyState: some View {
        Group {
            if loading {
                ProgressView()
            } else {
                EmptyStateView(
                    icon: "book.and.wrench",
                    title: "Nothing here",
                    description: "Page not found: \(link ?? "")"
                )
            }
        }
    }
}
