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
    @State private var canLoadMore: Bool = false
    @State private var loading: Bool = false
    @State private var loadingMore: Bool = false
    @State private var failed: Bool = false

    private let pageSize = 20

    private var trimmedQuery: String {
        query.trimmingCharacters(in: .whitespacesAndNewlines)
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
                            PoetView(poetID: poet.id)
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
                    ForEach(poems) { poem in
                        NavigationLink {
                            PoemView(poemType: .poem(id: poem.id))
                        } label: {
                            PoemRow(
                                title: poem.title,
                                excerpt: poem.verses.first?.text ?? "",
                                caption: poem.poetName
                            )
                        }
                    }

                    if canLoadMore {
                        HStack {
                            Spacer()
                            ProgressView()
                            Spacer()
                        }
                        #if !os(watchOS)
                        .listRowSeparator(.hidden)
                        #endif
                        .task {
                            await loadMore()
                        }
                    }
                } header: {
                    Text("Poems")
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
            ContentUnavailableView(
                "Search Meikade",
                systemImage: "magnifyingglass",
                description: Text("Find a poet, or a poem by a word in it.")
            )
            .font(.customFont(style: .body))
        } else if loading && poets.isEmpty && poems.isEmpty {
            ProgressView()
        } else if failed && poets.isEmpty && poems.isEmpty {
            ContentUnavailableView {
                Label("Connection error", systemImage: "wifi.exclamationmark")
            } actions: {
                Button("Try again") {
                    Task { await search(trimmedQuery) }
                }
            }
        } else if !loading && poets.isEmpty && poems.isEmpty {
            NoSearchResultsView(text: trimmedQuery)
        }
    }
}

extension SearchView {
    func search(_ text: String) async {
        guard !text.isEmpty else {
            poets = []
            poems = []
            canLoadMore = false
            failed = false
            return
        }

        do {
            try await Task.sleep(for: .milliseconds(350))
        } catch {
            return
        }

        loading = true
        failed = false
        let service = MeikadeService()
        do {
            async let foundPoets = service.getPoets(keyword: text, limit: 10, offset: 0)
            async let foundPoems = service.searchPoems(query: text, poetID: nil, limit: pageSize, offset: 0)
            let (poetResults, poemResults) = try await (foundPoets, foundPoems)
            guard !Task.isCancelled else { return }
            poets = poetResults
            poems = poemResults
            canLoadMore = poemResults.count == pageSize
        } catch {
            guard !Task.isCancelled, !(error is CancellationError) else { return }
            failed = true
            #if DEBUG
            print(error)
            #endif
        }
        loading = false
    }

    func loadMore() async {
        guard !loadingMore, canLoadMore else { return }
        let text = trimmedQuery
        loadingMore = true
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
            canLoadMore = more.count == pageSize
        } catch {
            canLoadMore = false
        }
        loadingMore = false
    }
}

struct PoetRow: View {
    let poet: Poet
    @ScaledMetric(relativeTo: .body) private var avatarSize = 42.0

    var body: some View {
        HStack {
            AsyncImage(url: poet.imageURL) { image in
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
