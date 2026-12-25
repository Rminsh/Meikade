//
//  ShareSheet.swift
//  Meikade
//
//  Created by Armin on 12/26/26.
//

#if os(iOS)
import SwiftUI

struct ShareSheet: UIViewControllerRepresentable {
    let text: String

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: [text], applicationActivities: nil)
    }

    func updateUIViewController(_ controller: UIActivityViewController, context: Context) {}
}
#endif
