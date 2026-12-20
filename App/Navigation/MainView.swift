//
//  MainView.swift
//  Meikade
//
//  Created by Armin on 1/8/24.
//

import SwiftUI

struct MainView: View {
    
    #if os(iOS)
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    #endif
    
    var body: some View {
        #if os(watchOS) || os(macOS)
        Sidebar()
        #else
        if #available(iOS 18.0, visionOS 2.0, *) {
            AdaptiveTabNavigation()
        } else {
            legacyNavigation
        }
        #endif
    }
    
    #if os(iOS) || os(visionOS)
    @ViewBuilder
    private var legacyNavigation: some View {
        #if os(iOS)
        if horizontalSizeClass == .compact {
            TabNavigation()
        } else {
            Sidebar()
        }
        #else
        TabNavigation()
        #endif
    }
    #endif
}

#if os(iOS) || os(visionOS)
@available(iOS 18.0, visionOS 2.0, *)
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
