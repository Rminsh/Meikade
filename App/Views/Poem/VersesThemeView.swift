//
//  VersesThemeView.swift
//  Meikade
//
//  Created by Armin on 12/25/23.
//

import SwiftUI

struct VersesThemeView: View {
    var sample: String? = nil

    @Environment(\.dismiss) private var dismiss
    @AppStorage("versesFont") private var versesFont: String = Fonts.vazirmatn.rawValue
    @ScaledMetric(relativeTo: .subheadline) private var chipMinimumWidth = 96.0

    private var selectedFont: Fonts {
        Fonts.getValue(name: versesFont) ?? .vazirmatn
    }

    private var sampleText: String {
        let text = sample?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return text.isEmpty ? "الا یا ایها الساقی ادر کاسا و ناولها" : text
    }

    var body: some View {
        #if os(watchOS)
        listContent
        #else
        pickerContent
        #endif
    }

    private var listContent: some View {
        List {
            ForEach(Fonts.allCases, id: \.self) { font in
                Button {
                    versesFont = font.rawValue
                    dismiss()
                } label: {
                    HStack {
                        Text(font.displayName)
                            .font(.customFont(name: font, style: .body))
                            .frame(maxWidth: .infinity, alignment: .leading)

                        if font == selectedFont {
                            Image(systemName: "checkmark")
                                .foregroundStyle(.accent)
                                .accessibilityHidden(true)
                        }
                    }
                }
                .accessibilityAddTraits(font == selectedFont ? .isSelected : [])
            }
        }
        .navigationTitle("Verse font")
    }

    #if !os(watchOS)
    private var pickerContent: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Verse font")
                    .font(.customFont(style: .headline, weight: .bold))
                    .accessibilityAddTraits(.isHeader)

                preview

                FontChipGrid(minimumWidth: chipMinimumWidth) {
                    ForEach(Fonts.allCases, id: \.self) { font in
                        FontChip(
                            font: font,
                            isSelected: font == selectedFont
                        ) {
                            withAnimation(.smooth) {
                                versesFont = font.rawValue
                            }
                        }
                    }
                }
            }
            .padding(20)
        }
        .scrollBounceBehavior(.basedOnSize)
        #if os(macOS)
        .frame(width: 380)
        #else
        .frame(minWidth: 320, idealWidth: 380)
        #endif
    }

    private var preview: some View {
        Text(verbatim: sampleText)
            .font(.customFont(name: selectedFont, style: .title3))
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity, minHeight: 72)
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(.quaternary.opacity(0.6), in: .rect(cornerRadius: 20, style: .continuous))
            .contentTransition(.opacity)
            .accessibilityLabel(Text(selectedFont.displayName))
            .accessibilityValue(Text(verbatim: sampleText))
    }
    #endif
}

#if !os(watchOS)

private struct FontChipGrid<Content: View>: View {
    let minimumWidth: CGFloat
    @ViewBuilder var content: Content

    private let spacing: CGFloat = 10

    var body: some View {
        let grid = LazyVGrid(
            columns: [GridItem(.adaptive(minimum: minimumWidth), spacing: spacing)],
            spacing: spacing
        ) {
            content
        }
        #if os(iOS) || os(macOS)
        if #available(iOS 26.0, macOS 26.0, *) {
            GlassEffectContainer(spacing: spacing) {
                grid
            }
        } else {
            grid
        }
        #else
        grid
        #endif
    }
}

private struct FontChip: View {
    let font: Fonts
    let isSelected: Bool
    let action: () -> Void
    @ScaledMetric(relativeTo: .subheadline) private var height = 34.0

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                if isSelected {
                    Image(systemName: "checkmark")
                        .font(.caption.weight(.bold))
                        .accessibilityHidden(true)
                }
                Text(font.displayName)
                    .font(.customFont(name: font, style: .subheadline))
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity)
            .frame(height: height)
        }
        .modifier(FontChipStyle(isSelected: isSelected))
        .buttonBorderShape(.capsule)
        .tint(.accent)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

private struct FontChipStyle: ViewModifier {
    let isSelected: Bool

    func body(content: Content) -> some View {
        #if os(iOS) || os(macOS)
        if #available(iOS 26.0, macOS 26.0, *) {
            if isSelected {
                content.buttonStyle(.glassProminent)
            } else {
                content.buttonStyle(.glass)
            }
        } else {
            bordered(content)
        }
        #else
        bordered(content)
        #endif
    }

    @ViewBuilder
    private func bordered(_ content: Content) -> some View {
        if isSelected {
            content.buttonStyle(.borderedProminent)
        } else {
            content.buttonStyle(.bordered)
        }
    }
}
#endif

private extension Fonts {
    var displayName: LocalizedStringKey {
        switch self {
        case .behdad: "Behdad"
        case .dimaShekasteh: "Dima Shekasteh"
        case .mikhak: "Mikhak"
        case .shekasteh: "Shekasteh"
        case .tanha: "Tanha"
        case .vazirmatn: "Vazirmatn"
        }
    }
}

#Preview {
    NavigationStack {
        PoemView(poem: .preview, showVersesTheme: true)
    }
}
