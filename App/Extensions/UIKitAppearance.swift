//
//  UIKitAppearance.swift
//  Meikade
//
//  Created by Armin on 1/15/24.
//

#if os(iOS) || os(visionOS)
import UIKit

final class AppDelegate: NSObject, UIApplicationDelegate {
    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        UIKitAppearance.apply()
        return true
    }
}

@MainActor
enum UIKitAppearance {
    static func apply() {
        let navigationBar = UINavigationBar.appearance()
        navigationBar.titleTextAttributes = [.font: font(.headline, weight: .bold)]
        navigationBar.largeTitleTextAttributes = [.font: font(.largeTitle, weight: .black)]

        for state in [UIControl.State.normal, .highlighted] {
            UIBarButtonItem.appearance().setTitleTextAttributes([.font: font(.body)], for: state)
        }

        let tabBar = UITabBar.appearance()
        tabBar.standardAppearance = tabBarAppearance { $0.configureWithDefaultBackground() }
        tabBar.scrollEdgeAppearance = tabBarAppearance { $0.configureWithTransparentBackground() }

        UITextField.appearance(whenContainedInInstancesOf: [UISearchBar.self]).font = font(.body)
    }

    private static func tabBarAppearance(background: (UITabBarAppearance) -> Void) -> UITabBarAppearance {
        let appearance = UITabBarAppearance()
        background(appearance)
        let layouts = [
            appearance.stackedLayoutAppearance,
            appearance.inlineLayoutAppearance,
            appearance.compactInlineLayoutAppearance
        ]
        for state in layouts.flatMap({ [$0.normal, $0.selected] }) {
            state.titleTextAttributes = [.font: font(.caption2, weight: .medium)]
        }
        for state in [appearance.stackedLayoutAppearance.normal, appearance.stackedLayoutAppearance.selected] {
            state.titlePositionAdjustment = UIOffset(horizontal: 0, vertical: 3)
        }
        return appearance
    }

    static func font(_ style: UIFont.TextStyle, weight: UIFont.Weight = .regular) -> UIFont {
        let size = UIFont.preferredFont(
            forTextStyle: style,
            compatibleWith: UITraitCollection(preferredContentSizeCategory: .large)
        ).pointSize
        let descriptor = UIFontDescriptor(fontAttributes: [
            .family: Fonts.vazirmatn.rawValue,
            .traits: [UIFontDescriptor.TraitKey.weight: weight]
        ])
        return UIFontMetrics(forTextStyle: style).scaledFont(for: UIFont(descriptor: descriptor, size: size))
    }
}
#endif
