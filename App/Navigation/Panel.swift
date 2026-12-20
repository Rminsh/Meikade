//
//  Panel.swift
//  Meikade
//
//  Created by Armin on 1/8/24.
//

import SwiftUI

enum Panel: CaseIterable {
    case explore
    case poets
    case hafezDivination
    case search
}

@MainActor
extension Panel {
    var title: LocalizedStringKey {
        switch self {
        case .explore:
            return "Explore"
        case .poets:
            return "Poets"
        case .hafezDivination:
            return "Hafez Divination"
        case .search:
            return "Search"
        }
    }
    
    var icon: String {
        switch self {
        case .explore:
            return "star.square.on.square"
        case .poets:
            return "person.bust"
        case .hafezDivination:
            return "text.book.closed"
        case .search:
            return "magnifyingglass"
        }
    }
    
    @ViewBuilder func view() -> some View {
        switch self {
        case .explore:
            ExploreView()
        case .poets:
            NavigationStack {
                PoetsListView()
            }
        case .hafezDivination:
            NavigationStack {
                HafezFaalView()
            }
        case .search:
            NavigationStack {
                SearchView()
            }
        }
    }
}
