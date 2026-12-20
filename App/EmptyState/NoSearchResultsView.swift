//
//  NoSearchResultsView.swift
//  Meikade
//
//  Created by Armin on 12/20/26.
//

import SwiftUI

struct NoSearchResultsView: View {
    let text: String
    
    var body: some View {
        ContentUnavailableView {
            Label("No results for “\(text)”", systemImage: "magnifyingglass")
                .font(.customFont(style: .title3, weight: .bold))
        } description: {
            Text("Check the spelling or try another word.")
                .font(.customFont(style: .body))
        }
    }
}

#Preview {
    NoSearchResultsView(text: "ساقی")
        .environment(\.locale, .init(identifier: "fa"))
        .environment(\.layoutDirection, .rightToLeft)
}
