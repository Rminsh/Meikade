//
//  MainView.swift
//  Meikade
//
//  Created by Armin on 1/8/24.
//

import SwiftUI

struct MainView: View {
    var body: some View {
        #if os(watchOS) || os(macOS)
        Sidebar()
        #else
        AdaptiveTabNavigation()
        #endif
    }
}

#if os(iOS) || os(visionOS)
struct AdaptiveTabNavigation: View {
    @State private var selection: Panel = .explore
    
    var body: some View {
        TabView(selection: $selection) {
            ForEach(Panel.allCases, id: \.self) { panel in
                Tab(
                    panel.title,
                    systemImage: panel.icon,
                    value: panel,
                    role: panel == .search ? .search : nil
                ) {
                    panel.view()
                }
            }
        }
        .tabViewStyle(.sidebarAdaptable)
        .modifier(PreferredSidebarPlacement())
    }
}

private struct PreferredSidebarPlacement: ViewModifier {
    func body(content: Content) -> some View {
        #if os(iOS)
        if #available(iOS 27.0, *) {
            content.defaultTabBarPlacement(.sidebar)
        } else {
            content
        }
        #else
        content
        #endif
    }
}
#endif

#Preview {
    MainView()
}
