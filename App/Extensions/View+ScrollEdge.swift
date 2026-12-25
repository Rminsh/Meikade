//
//  View+ScrollEdge.swift
//  Meikade
//
//  Created by Armin on 12/26/26.
//

import SwiftUI

extension View {
    @ViewBuilder
    func softScrollEdges() -> some View {
        #if os(visionOS)
        self
        #else
        if #available(iOS 26.0, macOS 26.0, watchOS 26.0, *) {
            scrollEdgeEffectStyle(.soft, for: .all)
        } else {
            self
        }
        #endif
    }
}
