//
//  ExploreSectionView.swift
//  Meikade
//
//  Created by Armin on 12/20/23.
//

import SwiftUI

struct ExploreSectionView: View {
    let section: ExploreSection
    var namespace: Namespace.ID
    var isRegularWidth: Bool = false
    var onSelect: (ExploreSectionItem) -> Void

    private var gutter: CGFloat {
        isRegularWidth ? 28 : 16
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: isRegularWidth ? 16 : 12) {
            Text(LocalizedStringKey(section.section))
                .font(.customFont(style: isRegularWidth ? .title3 : .headline, weight: .semibold))
                .foregroundStyle(.primary)
                .padding(.horizontal, gutter)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            switch section.kind {
            case .poets:
                if isRegularWidth {
                    ExploreGrid(
                        items: section.modelData,
                        columns: [GridItem(.adaptive(minimum: 100, maximum: 140), spacing: 18)],
                        spacing: 18,
                        padding: gutter
                    ) { item in
                        selectButton(item) {
                            ExplorePoetCard(item: item, emphasized: true)
                                .frame(maxWidth: .infinity)
                        }
                    }
                } else {
                    ExploreRail(items: section.modelData, gutter: gutter) { item in
                        selectButton(item) {
                            ExplorePoetCard(item: item)
                        }
                    }
                }
            case .poems:
                if isRegularWidth {
                    ExploreGrid(
                        items: section.modelData,
                        columns: [GridItem(.adaptive(minimum: 280, maximum: 440), spacing: 16)],
                        spacing: 16,
                        padding: gutter
                    ) { item in
                        selectButton(item) {
                            ExplorePoemCard(item: item)
                        }
                    }
                } else {
                    ExploreRail(items: section.modelData, gutter: gutter, spacing: 12) { item in
                        selectButton(item) {
                            ExplorePoemCard(item: item)
                                .containerRelativeFrame(.horizontal) { width, _ in
                                    min(width - gutter * 2 - 24, 340)
                                }
                        }
                    }
                }
            case .books:
                if isRegularWidth {
                    ExploreGrid(
                        items: section.modelData,
                        columns: [GridItem(.adaptive(minimum: 150, maximum: 200), spacing: 16)],
                        spacing: 16,
                        padding: gutter
                    ) { item in
                        selectButton(item) {
                            ExploreBookCard(item: item, fillsWidth: true)
                        }
                    }
                } else {
                    ExploreRail(items: section.modelData, gutter: gutter, spacing: 12) { item in
                        selectButton(item) {
                            ExploreBookCard(item: item)
                        }
                    }
                }
            }
        }
    }
    
    private func selectButton<Label: View>(
        _ item: ExploreSectionItem,
        @ViewBuilder label: () -> Label
    ) -> some View {
        ExploreCardButton(item: item, namespace: namespace, action: { onSelect(item) }, label: label)
    }
}

struct ExploreFeaturedPoem: View {
    let item: ExploreSectionItem
    var isRegularWidth: Bool
    var namespace: Namespace.ID
    var onSelect: (ExploreSectionItem) -> Void

    var body: some View {
        ExploreCardButton(item: item, namespace: namespace, action: { onSelect(item) }) {
            ExplorePoemCard(item: item, featured: true)
        }
        .padding(.horizontal, isRegularWidth ? 28 : 16)
    }
}

private struct ExploreGrid<ItemContent: View>: View {
    let items: [ExploreSectionItem]
    let columns: [GridItem]
    var spacing: CGFloat
    var padding: CGFloat
    @ViewBuilder var itemContent: (ExploreSectionItem) -> ItemContent
    
    var body: some View {
        LazyVGrid(columns: columns, spacing: spacing) {
            ForEach(items, content: itemContent)
        }
        .padding(.horizontal, padding)
    }
}

private struct ExploreRail<ItemContent: View>: View {
    let items: [ExploreSectionItem]
    var gutter: CGFloat
    var spacing: CGFloat = 14
    @ViewBuilder var itemContent: (ExploreSectionItem) -> ItemContent
    
    var body: some View {
        ScrollView(.horizontal) {
            HStack(spacing: spacing) {
                ForEach(items) { item in
                    itemContent(item)
                        .scrollTransition { content, phase in
                            content
                                .opacity(phase.isIdentity ? 1 : 0.72)
                                .scaleEffect(phase.isIdentity ? 1 : 0.94)
                        }
                }
            }
            .scrollTargetLayout()
        }
        #if os(macOS)
        .scrollIndicators(.automatic)
        #else
        .scrollIndicators(.hidden)
        #endif
        .scrollTargetBehavior(.viewAligned)
        .scrollClipDisabled()
        .contentMargins(.horizontal, gutter, for: .scrollContent)
        .defaultScrollAnchor(.leading)
        .id(items.map(\.id))
    }
}

struct ExploreCardButton<Label: View>: View {
    let item: ExploreSectionItem
    var namespace: Namespace.ID
    var action: () -> Void
    let label: Label
    
    init(
        item: ExploreSectionItem,
        namespace: Namespace.ID,
        action: @escaping () -> Void,
        @ViewBuilder label: () -> Label
    ) {
        self.item = item
        self.namespace = namespace
        self.action = action
        self.label = label()
    }
    
    var body: some View {
        Button(action: action) {
            label
                .zoomSource(id: item.link, in: namespace)
        }
        #if os(macOS)
        .buttonStyle(ExploreMacButtonStyle())
        .help(Text(verbatim: item.title))
        #else
        .buttonStyle(ExplorePressButtonStyle())
        #endif
        #if os(iOS) || os(visionOS)
        .hoverEffect(.highlight)
        #endif
        #if os(visionOS)
        .buttonBorderShape(.roundedRectangle(radius: 22))
        #endif
        .accessibilityLabel(accessibilityLabel)
        .accessibilityValue(item.subtitle)
    }
    
    private var accessibilityLabel: Text {
        if item.caption.isEmpty {
            return Text(item.title)
        }
        return Text(verbatim: "\(item.title)، \(item.caption)")
    }
}

#if os(macOS)
private struct ExploreMacButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        ExploreMacButtonBody(configuration: configuration)
    }
}

private struct ExploreMacButtonBody: View {
    let configuration: ButtonStyle.Configuration
    @State private var hovering = false
    
    var body: some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.98 : (hovering ? 1.02 : 1))
            .shadow(
                color: .black.opacity(hovering ? 0.16 : 0),
                radius: hovering ? 14 : 0,
                y: hovering ? 5 : 0
            )
            .animation(.easeOut(duration: 0.15), value: hovering)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
            .onHover { hovering = $0 }
            .pointerStyle(.link)
    }
}
#endif
