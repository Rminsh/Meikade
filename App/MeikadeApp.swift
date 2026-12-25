//
//  MeikadeApp.swift
//  Meikade
//
//  Created by Armin on 12/20/23.
//

import SwiftUI

@main
struct MeikadeApp: App {
    #if os(iOS) || os(visionOS)
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    #endif
    
    init() {
        UserDefaults.standard.set(["fa"], forKey: "AppleLanguages")
        UserDefaults.standard.set(true, forKey: "AppleTextDirection")
    }
    
    var body: some Scene {
        WindowGroup {
            MainView()
                .softScrollEdges()
                .environment(\.locale, .init(identifier: "fa"))
                .environment(\.layoutDirection, .rightToLeft)
        }
        #if os(macOS)
        .defaultSize(width: 1100, height: 740)
        .windowResizability(.contentMinSize)
        #endif
    }
}
