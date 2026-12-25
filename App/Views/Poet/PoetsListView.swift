//
//  PoetsListView.swift
//  Meikade
//
//  Created by Armin on 12/27/23.
//

import SwiftUI

struct PoetsListView: View {
    @State var poets: [Poet] = []
    @State private var searchText: String = ""
    
    @State var loading: Bool = false
    @State var emptyState: EmptyState? = nil
    
    private var filteredPoets: [Poet] {
        let query = searchText.trimmingCharacters(in: .whitespaces)
        guard !query.isEmpty else { return poets }
        return poets.filter { $0.name.localizedStandardContains(query) }
    }
    
    var body: some View {
        List {
            #if os(watchOS)
            if !poets.isEmpty {
                TextField(text: $searchText, prompt: Text("Search poets")) {
                    Text("Search poets")
                }
                .font(.customFont(style: .body))
                .submitLabel(.search)
            }

            emptyStateView
                .frame(maxWidth: .infinity)
                .listRowBackground(Color.clear)
            #endif

            ForEach(filteredPoets) { poet in
                NavigationLink {
                    PoetView(poetID: poet.id, initialName: poet.name)
                } label: {
                    PoetRow(poet: poet)
                }
                #if !os(watchOS)
                .listRowInsets(.init(top: 6, leading: 16, bottom: 6, trailing: 16))
                #endif
            }
        }
        #if os(watchOS)
        .listStyle(.carousel)
        #endif
        #if os(macOS)
        .navigationTitle("")
        .listStyle(.inset)
        .alternatingRowBackgrounds()
        .environment(\.defaultMinListRowHeight, 60)
        #else
        .navigationTitle("Poets")
        #endif
        #if os(iOS)
        .listStyle(.plain)
        .navigationBarTitleDisplayMode(.inline)
        #endif
        #if !os(watchOS)
        .searchable(text: $searchText, prompt: Text("Search poets"))
        .font(.customFont(style: .body))
        .overlay {
            emptyStateView
        }
        #endif
        .task {
            if poets.isEmpty {
                await getPoets()
            }
        }
    }
    
    var emptyStateView: some View {
        Group {
            if !loading && poets.isEmpty, let emptyState {
                EmptyStateView(
                    icon: emptyState.icon,
                    title: LocalizedStringKey(emptyState.title),
                    description: LocalizedStringKey(emptyState.subtitle),
                    showAction: emptyState.showAction,
                    actionTitle: "Try again"
                ) {
                    if case EmptyState.network = emptyState {
                        Task {
                            await getPoets()
                        }
                    }
                }
            } else if loading {
                ProgressView()
            } else if !poets.isEmpty && filteredPoets.isEmpty {
                NoSearchResultsView(text: searchText)
            }
        }
    }
}

extension PoetsListView {
    func getPoets() async {
        loading = true
        emptyState = nil
        let service = MeikadeService()
        do {
            poets = try await service.getAllPoets()
            if poets.isEmpty {
                emptyState = .poetEmpty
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
        PoetsListView()
    }
    .environment(\.locale, .init(identifier: "fa"))
    .environment(\.layoutDirection, .rightToLeft)
}
