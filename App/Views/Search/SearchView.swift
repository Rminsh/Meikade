//
//  SearchView.swift
//  Meikade
//
//  Created by Armin on 12/20/26.
//

import SwiftUI

struct SearchView: View {
    @State private var query: String = ""
    @State private var poets: [Poet] = []
    @State private var poems: [Poem] = []
    @State private var verses: [VerseMatch] = []
    @State private var visiblePoems: Int = 0
    @State private var canLoadMorePoems: Bool = false
    @State private var canLoadMoreVerses: Bool = false
    @State private var loading: Bool = false
    @State private var loadingMorePoems: Bool = false
    @State private var loadingMoreVerses: Bool = false
    @State private var failed: Bool = false

    private let pageSize = 20
    private let collapsedPoems = 5

    private var trimmedQuery: String {
        query.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var hasNoResults: Bool {
        poets.isEmpty && poems.isEmpty && verses.isEmpty
    }

    var body: some View {
        List {
            #if os(watchOS)
            TextField(text: $query, prompt: Text("Poems and poets")) {
                Text("Poems and poets")
            }
            .font(.customFont(style: .body))
            .submitLabel(.search)

            overlay
                .frame(maxWidth: .infinity)
                .listRowBackground(Color.clear)
            #endif

            if !poets.isEmpty {
                Section {
                    ForEach(poets) { poet in
                        NavigationLink {
                            PoetView(poetID: poet.id, initialName: poet.name)
                        } label: {
                            PoetRow(poet: poet)
                        }
                    }
                } header: {
                    Text("Poets")
                        .font(.customFont(style: .subheadline, weight: .semibold))
                }
            }

            if !poems.isEmpty {
                Section {
                    ForEach(poems.prefix(visiblePoems)) { poem in
                        NavigationLink {
                            PoemView(
                                poemType: .poem(id: poem.id),
                                initialTitle: poem.title,
                                initialPoetName: poem.poetName
                            )
                        } label: {
                            PoemRow(
                                title: poem.title,
                                excerpt: poem.verses.first?.text ?? "",
                                caption: poem.poetName
                            )
                        }
                    }

                    if poems.count > visiblePoems || canLoadMorePoems {
                        Button {
                            Task { await showMorePoems() }
                        } label: {
                            Text("More")
                                .font(.customFont(style: .body, weight: .semibold))
                        }
                        .disabled(loadingMorePoems)
                    }
                } header: {
                    Text("Poems")
                        .font(.customFont(style: .subheadline, weight: .semibold))
                }
            }

            if !verses.isEmpty {
                Section {
                    ForEach(verses) { verse in
                        NavigationLink {
                            PoemView(
                                poemType: .poem(id: verse.poemID),
                                initialTitle: verse.poemTitle,
                                initialPoetName: verse.poetName
                            )
                        } label: {
                            PoemRow(
                                title: verse.text,
                                excerpt: verse.poemTitle,
                                caption: verse.poetName
                            )
                        }
                    }

                    if canLoadMoreVerses {
                        HStack {
                            Spacer()
                            ProgressView()
                            Spacer()
                        }
                        #if !os(watchOS)
                        .listRowSeparator(.hidden)
                        #endif
                        .task {
                            await loadMoreVerses()
                        }
                    }
                } header: {
                    Text("Verses")
                        .font(.customFont(style: .subheadline, weight: .semibold))
                }
            }
        }
        #if os(iOS)
        .listStyle(.plain)
        .navigationBarTitleDisplayMode(.inline)
        #elseif os(macOS)
        .listStyle(.inset)
        #endif
        .navigationTitle("Search")
        #if !os(watchOS)
        .searchable(text: $query, prompt: Text("Poems and poets"))
        .font(.customFont(style: .body))
        .overlay {
            overlay
        }
        #endif
        .task(id: trimmedQuery) {
            await search(trimmedQuery)
        }
    }

    @ViewBuilder
    private var overlay: some View {
        if trimmedQuery.isEmpty {
            ContentUnavailableView {
                Label {
                    Text("Search Meikade")
                        .font(.customFont(style: .title3, weight: .bold))
                } icon: {
                    Image(systemName: "magnifyingglass")
                }
            } description: {
                Text("Find a poet, or a poem by a word in it.")
                    .font(.customFont(style: .body))
            }
        } else if loading && hasNoResults {
            ProgressView()
        } else if failed && hasNoResults {
            EmptyStateView(
                icon: "wifi.exclamationmark",
                title: "Connection error",
                description: "",
                actionTitle: "Try again"
            ) {
                Task { await search(trimmedQuery) }
            }
        } else if !loading && hasNoResults {
            NoSearchResultsView(text: trimmedQuery)
        }
    }
}

extension SearchView {
    func search(_ text: String) async {
        guard !text.isEmpty else {
            poets = []
            poems = []
            verses = []
            canLoadMorePoems = false
            canLoadMoreVerses = false
            failed = false
            return
        }

        do {
            try await Task.sleep(for: .milliseconds(500))
        } catch {
            return
        }

        loading = true
        failed = false
        let service = MeikadeService()
        do {
            async let foundPoets = service.getPoets(keyword: text, limit: 10, offset: 0)
            async let foundPoems = service.searchPoems(query: text, poetID: nil, limit: pageSize, offset: 0)
            async let foundVerses = service.searchVerses(query: text, poetID: nil, limit: pageSize, offset: 0)
            let (poetResults, poemResults) = try await (foundPoets, foundPoems)
            let verseResults = (try? await foundVerses) ?? []
            guard !Task.isCancelled else { return }
            poets = poetResults
            poems = poemResults
            verses = verseResults
            visiblePoems = collapsedPoems
            canLoadMorePoems = poemResults.count == pageSize
            canLoadMoreVerses = verseResults.count == pageSize
        } catch {
            guard !Task.isCancelled, !(error is CancellationError) else { return }
            failed = true
            #if DEBUG
            print(error)
            #endif
        }
        loading = false
    }

    func showMorePoems() async {
        if visiblePoems < poems.count {
            visiblePoems = poems.count
            return
        }
        guard !loadingMorePoems, canLoadMorePoems else { return }
        let text = trimmedQuery
        loadingMorePoems = true
        defer { loadingMorePoems = false }
        do {
            let more = try await MeikadeService().searchPoems(
                query: text,
                poetID: nil,
                limit: pageSize,
                offset: poems.count
            )
            guard text == trimmedQuery else { return }
            let known = Set(poems.map(\.id))
            poems += more.filter { !known.contains($0.id) }
            visiblePoems = poems.count
            canLoadMorePoems = more.count == pageSize
        } catch {
            #if DEBUG
            print(error)
            #endif
        }
    }

    func loadMoreVerses() async {
        guard !loadingMoreVerses, canLoadMoreVerses else { return }
        let text = trimmedQuery
        loadingMoreVerses = true
        defer { loadingMoreVerses = false }
        do {
            let more = try await MeikadeService().searchVerses(
                query: text,
                poetID: nil,
                limit: pageSize,
                offset: verses.count
            )
            guard text == trimmedQuery else { return }
            let known = Set(verses.map(\.id))
            verses += more.filter { !known.contains($0.id) }
            canLoadMoreVerses = more.count == pageSize
        } catch {
            guard text == trimmedQuery else { return }
            canLoadMoreVerses = false
        }
    }
}

struct PoetRow: View {
    let poet: Poet
    @ScaledMetric(relativeTo: .body) private var avatarSize = 42.0

    var body: some View {
        HStack {
            RemoteImage(url: poet.imageURL) { image in
                image
                    .resizable()
            } placeholder: {
                Circle()
                    .fill(.quaternary)
                    .overlay {
                        Image(systemName: "person.bust.fill")
                            .foregroundStyle(.secondary)
                    }
            }
            .aspectRatio(contentMode: .fit)
            .frame(width: avatarSize, height: avatarSize)
            .clipShape(.circle)
            .accessibilityHidden(true)

            Text(poet.name)
                .font(.customFont(style: .body))
        }
    }
}

#Preview {
    NavigationStack {
        SearchView()
    }
    .environment(\.locale, .init(identifier: "fa"))
    .environment(\.layoutDirection, .rightToLeft)
}
