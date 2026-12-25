//
//  PoetView.swift
//  Meikade
//
//  Created by Armin on 12/28/23.
//

import SwiftUI

struct PoetView: View {
    let poetID: Int
    var initialName: String = ""
    
    @State var poet: Poet? = nil
    @State var descriptionExpanded: Bool = false
    
    @State var loading: Bool = false
    @State var emptyState: EmptyState? = nil
    
    var body: some View {
        Form {
            if let poet {
                Section {
                    Group {
                        if !poet.about.isEmpty && poet.about != "null" {
                            VStack(spacing: 5) {
                                Text(poet.about)
                                    #if os(watchOS)
                                    .font(.customFont(style: .callout))
                                    .lineLimit(descriptionExpanded ? nil : 2)
                                    #else
                                    .font(.customFont(style: .body))
                                    .lineLimit(descriptionExpanded ? nil : 3)
                                    #endif
                                    .environment(\.layoutDirection, poet.about.isRTL ? .rightToLeft : .leftToRight)
                                
                                Button {
                                    withAnimation {
                                        descriptionExpanded.toggle()
                                    }
                                } label: {
                                    Label(
                                        descriptionExpanded ? "Less" : "More",
                                        systemImage: descriptionExpanded ? "chevron.up" : "chevron.down"
                                    )
                                    .labelStyle(.iconOnly)
                                    .font(.customFont(style: .caption1))
                                }
                            }
                        }
                    }
                    #if !os(watchOS)
                    .listRowSeparator(.hidden, edges: .bottom)
                    #endif
                } header: {
                    VStack {
                        RemoteImage(url: poet.imageURL) { image in
                            image
                                .resizable()
                        } placeholder: {
                            Circle()
                                .foregroundStyle(.accent.gradient)
                                .overlay {
                                    Image(systemName: "person.bust.fill")
                                        .font(.largeTitle)
                                        .foregroundStyle(.white)
                                }
                        }
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 64, height: 64)
                        .clipShape(.circle)
                        .shadow(radius: 1)
                        
                        Text(poet.name)
                            #if os(watchOS)
                            .font(.customFont(style: .title3, weight: .bold))
                            .padding(.bottom, 5)
                            #else
                            .font(.customFont(style: .title1, weight: .bold))
                            #endif
                    }
                    .foregroundStyle(.primary)
                    .frame(maxWidth: .infinity)
                }
                
                Section {
                    ForEach(poet.books) { book in
                        NavigationLink {
                            RouterView(
                                link: book.link,
                                title: book.title
                            )
                        } label: {
                            Text(book.title)
                                .font(.customFont(style: .body))
                                .padding(2)
                        }
                    }
                }
            }
        }
        .formStyle(.grouped)
        #if os(iOS) || os(watchOS)
        .navigationTitle(poet?.name ?? initialName)
        .navigationBarTitleDisplayMode(.inline)
        #elseif os(macOS)
        .navigationTitle("")
        .frame(maxWidth: 650)
        .scrollIndicators(.hidden)
        #endif
        .overlay {
            emptyStateView
        }
        .task {
            if poet == nil {
                await getPoet()
            }
        }
    }
    
    var emptyStateView: some View {
        Group {
            if !loading && poet == nil, let emptyState {
                EmptyStateView(
                    icon: emptyState.icon,
                    title: LocalizedStringKey(emptyState.title),
                    description: LocalizedStringKey(emptyState.subtitle),
                    showAction: emptyState.showAction,
                    actionTitle: "Try again"
                ) {
                    if case EmptyState.network = emptyState {
                        Task {
                            await getPoet()
                        }
                    }
                }
            } else if loading {
                ProgressView()
            }
        }
    }
}

extension PoetView {
    func getPoet() async {
        loading = true
        emptyState = nil
        
        let service = MeikadeService()
        do {
            let result = try await service.getPoet(id: poetID)
            if result.name.isEmpty {
                emptyState = .poetEmpty
            } else {
                poet = result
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
        PoetView(poetID: 2)
            #if os(macOS)
            .frame(width: 450, height: 450)
            #endif
    }
}
