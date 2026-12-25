//
//  ExploreCards.swift
//  Meikade
//
//  Created by Armin on 12/20/23.
//

import SwiftUI

struct ExploreRemoteImage: View {
    let url: URL?
    var contentMode: ContentMode = .fill
    var fallback: String = "person.bust.fill"
    
    var body: some View {
        Color.clear
            .overlay {
                RemoteImage(url: url) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: contentMode)
                } placeholder: {
                    placeholder
                }
            }
            .clipped()
    }
    
    private var placeholder: some View {
        Rectangle()
            .fill(.quaternary)
            .overlay {
                Image(systemName: fallback)
                    .font(.title2)
                    .foregroundStyle(.secondary)
                    .accessibilityHidden(true)
            }
    }
}

struct ExplorePoetCard: View {
    let item: ExploreSectionItem
    var emphasized: Bool = false
    @ScaledMetric(relativeTo: .body) private var compactAvatar = 78.0
    @ScaledMetric(relativeTo: .title3) private var regularAvatar = 96.0
    
    private var avatarSize: CGFloat {
        emphasized ? regularAvatar : compactAvatar
    }
    
    var body: some View {
        VStack(spacing: 10) {
            ExploreRemoteImage(url: item.imageURL)
                .frame(width: avatarSize, height: avatarSize)
                .clipShape(.circle)
                .overlay {
                    Circle()
                        .strokeBorder(.white.opacity(0.35), lineWidth: 1)
                }
                .shadow(color: .black.opacity(0.16), radius: 6, y: 3)
            
            Text(item.title)
                .font(.customFont(style: emphasized ? .callout : .caption1, weight: .semibold))
                .foregroundStyle(.primary)
                .lineLimit(2)
                .multilineTextAlignment(.center)
                .frame(maxWidth: emphasized ? .infinity : avatarSize + 12)
        }
        .frame(width: emphasized ? nil : avatarSize + 12)
    }
}

struct ExplorePoemCard: View {
    let item: ExploreSectionItem
    var featured: Bool = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: featured ? 16 : 12) {
            if !item.subtitle.isEmpty {
                Text(item.subtitle)
                    .font(.customFont(name: .dimaShekasteh, style: featured ? .title3 : .body))
                    .foregroundStyle(.primary)
                    .lineLimit(featured ? 6 : 4)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            
            Spacer(minLength: 4)
            
            HStack(spacing: 10) {
                if item.imageURL != nil {
                    ExploreRemoteImage(url: item.imageURL)
                        .frame(width: featured ? 36 : 28, height: featured ? 36 : 28)
                        .clipShape(.circle)
                }
                
                VStack(alignment: .leading, spacing: 2) {
                    if !item.caption.isEmpty {
                        Text(item.caption)
                            .font(.customFont(style: .caption1, weight: .bold))
                            .foregroundStyle(.accent)
                            .lineLimit(1)
                    }
                    Text(item.title)
                        .font(.customFont(style: .caption2, weight: .medium))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding(featured ? 20 : 16)
        .frame(maxWidth: .infinity, minHeight: featured ? 220 : 160, alignment: .topLeading)
        .background {
            ExploreCardFill(featured: featured)
        }
        .overlay {
            RoundedRectangle(cornerRadius: featured ? 26 : 22, style: .continuous)
                .strokeBorder(.separator, lineWidth: 0.5)
        }
        .clipShape(.rect(cornerRadius: featured ? 26 : 22, style: .continuous))
    }
}

struct ExploreBookCard: View {
    let item: ExploreSectionItem
    var fillsWidth: Bool = false
    @ScaledMetric(relativeTo: .subheadline) private var railWidth = 140.0
    
    var body: some View {
        ZStack(alignment: .bottomLeading) {
            ExploreRemoteImage(url: item.imageURL, fallback: "books.vertical.fill")
            
            LinearGradient(
                colors: [.clear, .black.opacity(0.8)],
                startPoint: .center,
                endPoint: .bottom
            )
            
            VStack(alignment: .leading, spacing: 2) {
                Text(item.title)
                    .font(.customFont(style: .subheadline, weight: .bold))
                    .lineLimit(2)
                if !item.subtitle.isEmpty {
                    Text(item.subtitle)
                        .font(.customFont(style: .caption1))
                        .foregroundStyle(.white.opacity(0.85))
                        .lineLimit(1)
                }
            }
            .foregroundStyle(.white)
            .shadow(radius: 4)
            .padding(12)
        }
        .compositingGroup()
        .modifier(BookCardSize(fillsWidth: fillsWidth, railWidth: railWidth))
        .clipShape(.rect(cornerRadius: 20, style: .continuous))
    }
}

private struct BookCardSize: ViewModifier {
    let fillsWidth: Bool
    let railWidth: CGFloat
    
    func body(content: Content) -> some View {
        if fillsWidth {
            content
                .frame(maxWidth: .infinity)
                .aspectRatio(3 / 4, contentMode: .fit)
        } else {
            content
                .frame(width: railWidth, height: railWidth * 4 / 3)
        }
    }
}

struct ExploreCardFill: View {
    var featured: Bool = false
    
    var body: some View {
        RoundedRectangle(cornerRadius: featured ? 26 : 22, style: .continuous)
            .fill(fillStyle)
            .overlay {
                if featured {
                    LinearGradient(
                        colors: [.accentColor.opacity(0.16), .clear],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    .clipShape(.rect(cornerRadius: 26, style: .continuous))
                }
            }
    }
    
    private var fillStyle: some ShapeStyle {
        #if os(macOS)
        AnyShapeStyle(.quinary)
        #elseif os(watchOS)
        AnyShapeStyle(.secondary.opacity(0.18))
        #else
        AnyShapeStyle(Color(uiColor: .secondarySystemBackground))
        #endif
    }
}

struct ExplorePressButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .opacity(configuration.isPressed ? 0.92 : 1)
            .animation(.easeOut(duration: 0.14), value: configuration.isPressed)
    }
}

#Preview("Poem") {
    ExplorePoemCard(item: ExploreSection.samples[1].modelData[0], featured: true)
        .padding()
        .environment(\.locale, .init(identifier: "fa"))
        .environment(\.layoutDirection, .rightToLeft)
}
