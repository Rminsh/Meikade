//
//  Sidebar.swift
//  Meikade
//
//  Created by Armin on 1/8/24.
//

import SwiftUI

struct Sidebar: View {
    
    @State var selection: Panel? = .explore
    
    var body: some View {
        NavigationSplitView {
            List(selection: $selection) {
                ForEach(Panel.allCases, id: \.self) { item in
                    NavigationLink(value: item) {
                        Label(item.title, systemImage: item.icon)
                            .font(.customFont(style: .body))
                    }
                }
            }
            #if os(watchOS)
            .navigationTitle("Meikade")
            .containerBackground(for: .navigation) {
                Image(.cover)
                    .aspectRatio(contentMode: .fill)
                    .opacity(0.5)
                    .blur(radius: 5)
            }
            #else
            .navigationTitle("")
            .listStyle(.sidebar)
            #endif
            #if os(macOS)
            .navigationSplitViewColumnWidth(min: 180, ideal: 220, max: 280)
            #endif
            
        } detail: {
            selection?.view()
        }
        #if os(macOS)
        .frame(minWidth: 840, minHeight: 520)
        #endif
    }
}

#Preview {
    Sidebar()
}
