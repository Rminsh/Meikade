//
//  BookView.swift
//  Meikade
//
//  Created by Armin on 12/29/23.
//

import SwiftUI

struct BookView: View {
    let bookID: Int
    var title: String = ""

    @State private var book: Book? = nil
    @State private var loading: Bool = false
    @State private var emptyState: EmptyState? = nil

    var body: some View {
        List {
            if let book {
                if !book.books.isEmpty {
                    Section {
                        ForEach(book.books) { child in
                            NavigationLink {
                                RouterView(link: child.link, title: child.title)
                            } label: {
                                Label {
                                    Text(child.title)
                                        .font(.customFont(style: .body))
                                } icon: {
                                    Image(systemName: "books.vertical")
                                        .foregroundStyle(.accent)
                                }
                            }
                        }
                    }
                }

                if !book.poems.isEmpty {
                    Section {
                        ForEach(book.poems) { poem in
                            NavigationLink {
                                PoemView(
                                    poemType: .poem(id: poem.id),
                                    initialTitle: poem.title,
                                    initialPoetName: book.poetName
                                )
                            } label: {
                                PoemRow(title: poem.title, excerpt: poem.excerpt)
                            }
                        }
                    }
                }
            }
        }
        .task {
            if book == nil {
                await getBook()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .overlay {
            emptyStateView
        }
        .navigationTitle(book?.title ?? title)
        #if os(iOS)
        .listStyle(.plain)
        .navigationBarTitleDisplayMode(.inline)
        #endif
        #if os(macOS)
        .listStyle(.inset)
        .alternatingRowBackgrounds()
        .environment(\.defaultMinListRowHeight, 32)
        #endif
    }

    var emptyStateView: some View {
        Group {
            if !loading && book?.isEmpty != false, let emptyState {
                EmptyStateView(
                    icon: emptyState.icon,
                    title: LocalizedStringKey(emptyState.title),
                    description: LocalizedStringKey(emptyState.subtitle),
                    showAction: emptyState.showAction,
                    actionTitle: "Try again"
                ) {
                    if case EmptyState.network = emptyState {
                        Task {
                            await getBook()
                        }
                    }
                }
            } else if loading {
                ProgressView()
            }
        }
    }
}

struct PoemRow: View {
    let title: String
    var excerpt: String = ""
    var caption: String = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title)
                .font(.customFont(style: .body))
                .lineLimit(2)

            if !excerpt.isEmpty {
                Text(excerpt)
                    .font(.customFont(style: .footnote))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            if !caption.isEmpty {
                Text(caption)
                    .font(.customFont(style: .caption1, weight: .semibold))
                    .foregroundStyle(.accent)
                    .lineLimit(1)
            }
        }
        .padding(.vertical, 2)
    }
}

extension BookView {
    func getBook() async {
        loading = true
        emptyState = nil

        let service = MeikadeService()
        do {
            let result = try await service.getBook(id: bookID)
            book = result
            if result.isEmpty {
                emptyState = .categoryEmpty
            }
        } catch {
            emptyState = .network(subtitle: error.localizedDescription)
            #if DEBUG
            print(error)
            #endif
        }

        loading = false
    }
}

#Preview {
    NavigationStack {
        BookView(bookID: 24, title: "غزلیات")
    }
    .environment(\.locale, .init(identifier: "fa"))
    .environment(\.layoutDirection, .rightToLeft)
}
