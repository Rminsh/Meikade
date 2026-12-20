//
//  ContentView.swift
//  Meikade
//
//  Created by Armin on 12/20/23.
//

import SwiftUI

struct ExploreView: View {
    #if os(iOS)
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    #endif
    
    @State private var exploreSections: [ExploreSection]
    @State private var path = NavigationPath()
    @State private var loading = false
    @State private var emptyState: EmptyState? = nil
    
    @Namespace private var container
    
    private var isRegularWidth: Bool {
        #if os(macOS) || os(visionOS)
        true
        #elseif os(iOS)
        horizontalSizeClass != .compact
        #else
        false
        #endif
    }
    
    init(sections: [ExploreSection] = []) {
        _exploreSections = State(initialValue: sections)
    }
    
    private var sourceSections: [ExploreSection] {
        if loading && exploreSections.isEmpty {
            return ExploreSection.placeholders
        }
        return exploreSections
    }
    
    private var feed: ExploreFeed {
        #if os(watchOS)
        ExploreFeed(sections: sourceSections).forWatch()
        #else
        ExploreFeed(sections: sourceSections)
        #endif
    }
    
    private var logoPlacement: ToolbarItemPlacement {
        #if os(iOS)
        return .principal
        #elseif !os(watchOS)
        return .secondaryAction
        #else
        return .primaryAction
        #endif
    }
    
    var body: some View {
        NavigationStack(path: $path) {
            content
                #if os(watchOS)
                .navigationTitle("Explore")
                #elseif os(iOS)
                .navigationTitle("Explore")
                .navigationBarTitleDisplayMode(.large)
                #else
                .navigationTitle("Explore")
                #endif
                .overlay {
                    emptyStateView
                }
                .toolbar {
                    #if os(visionOS)
                    ToolbarItem(placement: logoPlacement) {
                        logo
                    }
                    #elseif os(iOS)
                    if #available(iOS 26.0, *) {
                        ToolbarItem(placement: logoPlacement) {
                            logo
                        }
                        .sharedBackgroundVisibility(.hidden)
                    }
                    #endif
                    
                    #if os(macOS)
                    ToolbarItem {
                        Button {
                            Task { await getExplore() }
                        } label: {
                            Label("Refresh", systemImage: "arrow.clockwise")
                        }
                        .disabled(loading)
                        .help("Refresh")
                        .keyboardShortcut("r", modifiers: .command)
                    }
                    #endif
                    
                    ToolbarItem(placement: toolbarShufflePlacement) {
                        Button {
                            path.append("page:/poem/random")
                        } label: {
                            Label("Random Poem", systemImage: "shuffle")
                        }
                        #if os(macOS)
                        .help("Random Poem")
                        .keyboardShortcut("r", modifiers: [.command, .shift])
                        #endif
                    }
                }
                .navigationDestination(for: String.self) { link in
                    destination(for: link)
                }
        }
        .task {
            if exploreSections.isEmpty {
                await getExplore()
            }
        }
    }
    
    private var toolbarShufflePlacement: ToolbarItemPlacement {
        #if os(watchOS)
        .topBarTrailing
        #elseif os(macOS)
        .automatic
        #else
        .primaryAction
        #endif
    }
    
    private var logo: some View {
        Image("Meikade")
            #if os(visionOS)
            .font(.system(size: 42))
            #else
            .font(.title2)
            #endif
            .foregroundStyle(.accent.gradient)
            .accessibilityHidden(true)
    }
    
    @ViewBuilder
    private var content: some View {
        #if os(watchOS)
        List {
            if !feed.shortcuts.isEmpty {
                Section {
                    ForEach(feed.shortcuts) { item in
                        Button {
                            open(item)
                        } label: {
                            Label(LocalizedStringKey(item.title), systemImage: item.systemImage)
                        }
                    }
                }
            }
            
            if let featured = feed.featuredPoem {
                Section {
                    Button {
                        open(featured)
                    } label: {
                        ExploreItemView(item: featured, kind: .poems)
                    }
                } header: {
                    Text("Top rated poems")
                        .font(.customFont(style: .caption1, weight: .semibold))
                }
            }
            
            ForEach(feed.sections) { section in
                Section {
                    ForEach(section.modelData) { item in
                        Button {
                            open(item)
                        } label: {
                            ExploreItemView(item: item, kind: section.kind)
                        }
                    }
                } header: {
                    if section.showsHeader {
                        Text(LocalizedStringKey(section.section))
                            .font(.customFont(style: .caption1, weight: .semibold))
                    }
                }
            }
        }
        .listStyle(.carousel)
        .refreshable {
            await getExplore()
        }
        .redacted(reason: loading && exploreSections.isEmpty ? .placeholder : [])
        #else
        ScrollView {
            LazyVStack(alignment: .leading, spacing: isRegularWidth ? 36 : 24) {
                ExploreHeroRow(
                    featuredPoem: feed.featuredPoem,
                    shortcuts: feed.shortcuts,
                    isRegularWidth: isRegularWidth,
                    namespace: container,
                    onSelect: open
                )
                
                ForEach(feed.sections) { section in
                    ExploreSectionView(
                        section: section,
                        namespace: container,
                        isRegularWidth: isRegularWidth,
                        onSelect: open
                    )
                }
            }
            .padding(.top, isRegularWidth ? 12 : 4)
            .padding(.bottom, 28)
            .frame(maxWidth: isRegularWidth ? 1240 : .infinity)
            .frame(maxWidth: .infinity)
        }
        #if os(macOS)
        .scrollIndicators(.automatic)
        #else
        .scrollIndicators(.hidden)
        #endif
        .refreshable {
            await getExplore()
        }
        .redacted(reason: loading && exploreSections.isEmpty ? .placeholder : [])
        .allowsHitTesting(!(loading && exploreSections.isEmpty))
        #endif
    }
    
    private func open(_ item: ExploreSectionItem) {
        path.append(item.link)
    }
    
    @ViewBuilder
    private func destination(for link: String) -> some View {
        if #available(iOS 18.0, macOS 15.0, visionOS 2.0, watchOS 11.0, *) {
            RouterView(link: link)
                #if !os(macOS)
                .navigationTransition(.zoom(sourceID: link, in: container))
                #endif
        } else {
            RouterView(link: link)
        }
    }
    
    @ViewBuilder
    private var emptyStateView: some View {
        if !loading && exploreSections.isEmpty, let emptyState {
            EmptyStateView(
                icon: emptyState.icon,
                title: LocalizedStringKey(emptyState.title),
                description: LocalizedStringKey(emptyState.subtitle),
                showAction: emptyState.showAction,
                actionTitle: "Try again"
            ) {
                if case EmptyState.network = emptyState {
                    Task {
                        await getExplore()
                    }
                }
            }
        }
    }
}

extension ExploreView {
    func getExplore() async {
        if exploreSections.isEmpty {
            loading = true
        }
        
        let service = MeikadeService()
        do {
            let result = try await service.getExplore()
            exploreSections = result
            emptyState = result.isEmpty ? .exploreEmpty : nil
        } catch {
            if exploreSections.isEmpty {
                emptyState = .network(subtitle: error.localizedDescription)
            }
            #if DEBUG
            print(error)
            #endif
        }
        
        loading = false
    }
}

#Preview("Phone") {
    ExploreView(sections: ExploreSection.samples)
        .environment(\.locale, .init(identifier: "fa"))
        .environment(\.layoutDirection, .rightToLeft)
}

#Preview("Wide") {
    ExploreView(sections: ExploreSection.samples)
        .frame(width: 1100, height: 740)
        .environment(\.locale, .init(identifier: "fa"))
        .environment(\.layoutDirection, .rightToLeft)
}
