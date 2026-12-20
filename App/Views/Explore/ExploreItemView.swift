//
//  ExploreItemView.swift
//  Meikade
//
//  Created by Armin on 12/20/23.
//

import SwiftUI

struct ExploreItemView: View {
    let item: ExploreSectionItem
    var kind: ExploreSectionKind = .poems
    
    @ScaledMetric(relativeTo: .body) private var thumbSize = 42.0
    
    var body: some View {
        HStack(spacing: 10) {
            if kind == .shortcuts {
                Image(systemName: item.systemImage)
                    .font(.title3)
                    .foregroundStyle(.accent)
                    .frame(width: thumbSize, height: thumbSize)
                    .accessibilityHidden(true)
            } else if kind == .poets {
                ExploreRemoteImage(url: item.imageURL)
                    .frame(width: thumbSize, height: thumbSize)
                    .clipShape(.circle)
            } else {
                ExploreRemoteImage(
                    url: item.imageURL,
                    fallback: kind == .books ? "books.vertical.fill" : "person.bust.fill"
                )
                .frame(width: thumbSize, height: thumbSize)
                .clipShape(.rect(cornerRadius: 10, style: .continuous))
            }
            
            VStack(alignment: .leading, spacing: 2) {
                if kind == .poems, !item.subtitle.isEmpty {
                    Text(item.subtitle)
                        .font(.customFont(name: .dimaShekasteh, style: .caption1))
                        .foregroundStyle(.primary)
                        .lineLimit(3)
                    Text(item.caption.isEmpty ? item.title : item.caption)
                        .font(.customFont(style: .caption2, weight: .semibold))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                } else {
                    titleText
                        .font(.customFont(style: .caption1, weight: .semibold))
                        .foregroundStyle(.primary)
                        .lineLimit(2)
                    
                    if !item.subtitle.isEmpty {
                        Text(item.subtitle)
                            .font(.customFont(style: .caption2))
                            .foregroundStyle(.secondary)
                            .lineLimit(2)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .accessibilityElement(children: .combine)
    }
    
    @ViewBuilder
    private var titleText: some View {
        if item.id.hasPrefix("static-") {
            Text(LocalizedStringKey(item.title))
        } else {
            Text(item.title)
        }
    }
}

#Preview {
    List {
        ExploreItemView(item: ExploreSection.samples[1].modelData[0], kind: .poets)
        ExploreItemView(item: ExploreSection.samples[2].modelData[0], kind: .poems)
        ExploreItemView(item: V4ExploreRow.mainMenuItems[0], kind: .shortcuts)
    }
    .environment(\.locale, .init(identifier: "fa"))
    .environment(\.layoutDirection, .rightToLeft)
}
