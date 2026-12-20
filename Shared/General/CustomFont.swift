//
//  Extensions+Font.swift
//  Meikade
//
//  Created by Armin on 12/20/23.
//

import SwiftUI

extension UXFont {
    static func custom(name: Fonts = .vazirmatn, style: UXFont.TextStyle) -> UXFont {
        return UXFont(
            name: name.rawValue,
            size: UXFont.preferredFont(forTextStyle: style).pointSize * name.pointSize
        )!
    }
}

extension Font {
    static func customFont(
        name: Fonts = Fonts.vazirmatn,
        style: UXFont.TextStyle,
        weight: Font.Weight = .regular
    ) -> Font {
        #if os(iOS) || os(visionOS)
        let defaultSize = UIFont.preferredFont(
            forTextStyle: style,
            compatibleWith: UITraitCollection(preferredContentSizeCategory: .large)
        ).pointSize
        return Font
            .custom(name.rawValue, size: defaultSize * name.pointSize, relativeTo: style.swiftUIStyle)
            .weight(weight)
        #else
        return Font
            .custom(
                name.rawValue,
                size: UXFont.preferredFont(forTextStyle: style).pointSize * name.pointSize
            )
            .weight(weight)
        #endif
    }
}

#if os(iOS) || os(visionOS)
private extension UIFont.TextStyle {
    var swiftUIStyle: Font.TextStyle {
        switch self {
        case .largeTitle: .largeTitle
        case .title1: .title
        case .title2: .title2
        case .title3: .title3
        case .headline: .headline
        case .subheadline: .subheadline
        case .callout: .callout
        case .footnote: .footnote
        case .caption1: .caption
        case .caption2: .caption2
        default: .body
        }
    }
}
#endif
