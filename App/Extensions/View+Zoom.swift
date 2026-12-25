//
//  View+Zoom.swift
//  Meikade
//
//  Created by Armin on 12/26/26.
//

import SwiftUI

extension View {
    @ViewBuilder
    func zoomSource(id: some Hashable, in namespace: Namespace.ID) -> some View {
        #if os(watchOS)
        if #available(watchOS 11.0, *) {
            matchedTransitionSource(id: id, in: namespace)
        } else {
            self
        }
        #else
        matchedTransitionSource(id: id, in: namespace)
        #endif
    }

    @ViewBuilder
    func zoomDestination(id: some Hashable, in namespace: Namespace.ID) -> some View {
        #if os(macOS)
        self
        #elseif os(watchOS)
        if #available(watchOS 11.0, *) {
            navigationTransition(.zoom(sourceID: id, in: namespace))
        } else {
            self
        }
        #else
        navigationTransition(.zoom(sourceID: id, in: namespace))
        #endif
    }
}
