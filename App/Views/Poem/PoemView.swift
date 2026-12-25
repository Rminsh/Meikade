//
//  PoemView.swift
//  Meikade
//
//  Created by Armin on 12/22/23.
//

import SwiftUI

struct PoemView: View {

    var poemType: PoemType? = nil
    var initialTitle: String = ""
    var initialPoetName: String = ""
    var placeholderTitle: LocalizedStringKey = "Random Poem"

    @State var poem: Poem? = nil
    @State private var currentType: PoemType? = nil
    @State private var related: [Poem] = []

    @State var loading: Bool = false
    @State var emptyState: EmptyState? = nil

    @State var showVersesTheme: Bool = false
    #if os(iOS)
    @State private var showShareSheet: Bool = false
    #endif
    @State private var analysisExpanded: Bool = false
    @AppStorage("showVerseExplanations") private var showVerseExplanations: Bool = false

    @AppStorage("versesFont") var versesFont: String = Fonts.vazirmatn.rawValue

    @Environment(\.dynamicTypeSize) private var typeSize
    #if os(iOS)
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    #endif

    private var title: String { poem?.title ?? initialTitle }
    private var subtitle: String { poem?.poetName ?? initialPoetName }
    private var verses: [Verse] { poem?.verses ?? [] }
    private var phrase: String { poem?.phrase ?? "" }

    private var isRandom: Bool {
        if case .random = currentType ?? poemType { return true }
        return false
    }

    private var showsExplainedVerses: Bool {
        showVerseExplanations && poem?.hasVerseAnalyses == true
    }

    #if os(iOS)
    private var usesActionMenu: Bool {
        horizontalSizeClass == .compact
    }
    #endif

    var shareText: String {
        poem?.shareText ?? ""
    }

    var isRTL: Bool {
        verses.first?.text?.isRTL ?? false
    }

    var selectedFont: Fonts {
        Fonts.getValue(name: versesFont) ?? .vazirmatn
    }

    var attributedVerses: NSAttributedString {
        let result = NSMutableAttributedString()
        for verse in verses {
            let paragraphStyle = NSMutableParagraphStyle()
            paragraphStyle.alignment = verse.nsPosition
            paragraphStyle.paragraphSpacing = 8

            #if os(iOS)
            let font = verseFont(style: .body)
            #elseif os(visionOS)
            let font = verseFont(style: .title3)
            #else
            let font = UXFont.custom(name: selectedFont, style: .title3)
            #endif

            let verseAttributedString = NSAttributedString(
                string: verse.text ?? "",
                attributes: [
                    .font: font,
                    .foregroundColor: UXColor.label,
                    .paragraphStyle: paragraphStyle,
                ]
            )
            result.append(verseAttributedString)
            result.append(NSAttributedString(string: "\n"))
        }

        return result
    }

    #if os(iOS) || os(visionOS)
    private func verseFont(style: UIFont.TextStyle) -> UIFont {
        let traits = UITraitCollection(preferredContentSizeCategory: UIContentSizeCategory(typeSize))
        let size = UIFont.preferredFont(forTextStyle: style, compatibleWith: traits).pointSize
        return UIFont(name: selectedFont.rawValue, size: size * selectedFont.pointSize)
            ?? .preferredFont(forTextStyle: style, compatibleWith: traits)
    }
    #endif

    var body: some View {
        content
            .overlay {
                emptyStateView
            }
            .toolbar {
                #if os(watchOS)
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: {showVersesTheme.toggle()}) {
                        Label("Theme", systemImage: "textformat.alt")
                            .font(.customFont(style: .body))
                    }
                    .sheet(isPresented: $showVersesTheme) {
                        VersesThemeView(sample: verses.first?.text)
                    }
                }
                #elseif os(iOS)
                if usesActionMenu {
                    menuToolbar
                } else {
                    buttonToolbar
                }
                #else
                buttonToolbar
                #endif

                #if os(iOS)
                if #unavailable(iOS 26.0) {
                    ToolbarItem(placement: .principal) {
                        VStack {
                            if !subtitle.isEmpty {
                                Text(subtitle)
                                    .font(.customFont(style: .subheadline))
                            }

                            titleText
                                .font(.customFont(style: .headline, weight: .bold))
                        }
                        .lineLimit(1)
                        .dynamicTypeSize(...DynamicTypeSize.xLarge)
                    }
                }
                #elseif os(visionOS)
                ToolbarItem(placement: .principal) {
                    VStack(alignment: .leading) {
                        Text(subtitle)
                            .font(.customFont(style: .subheadline))

                        Text(title)
                            .font(.customFont(style: .headline, weight: .bold))
                    }
                }
                #endif
            }
            .navigationTitle(titleText)
            #if os(macOS)
            .navigationSubtitle(subtitle)
            #elseif os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            .modifier(PoetSubtitle(poetName: subtitle))
            .sheet(isPresented: showsThemeSheet) {
                versesTheme
            }
            .sheet(isPresented: $showShareSheet) {
                ShareSheet(text: shareText)
                    .presentationDetents([.medium, .large])
            }
            #endif
            .task {
                if poem == nil {
                    await getData()
                }
            }
            .task(id: poem?.id) {
                await getRelated()
            }
    }

    private var titleText: Text {
        title.isEmpty ? Text(placeholderTitle) : Text(title)
    }

    #if !os(watchOS)
    @ToolbarContentBuilder
    private var buttonToolbar: some ToolbarContent {
        ToolbarItem {
            shareLink
                .disabled(shareText.isEmpty)
        }

        ToolbarItem {
            verseExplanationsToggle
                .disabled(poem?.hasVerseAnalyses != true)
                #if os(macOS)
                .toggleStyle(.button)
                .help("Verse explanations")
                #endif
        }

        ToolbarItem {
            themeButton
                .popover(isPresented: $showVersesTheme) {
                    versesTheme
                }
        }

        if isRandom {
            ToolbarItem {
                randomPoemButton
                    #if os(macOS)
                    .help("Another random poem")
                    #endif
            }
        }
    }

    private var versesTheme: some View {
        VersesThemeView(sample: verses.first?.text)
            .presentationDetents([.medium, .large])
            .presentationDragIndicator(.visible)
            .softScrollEdges()
    }
    #endif

    #if os(iOS)
    @ToolbarContentBuilder
    private var menuToolbar: some ToolbarContent {
        if #available(iOS 27.0, *) {
            ToolbarOverflowMenu {
                menuActions {
                    Button {
                        showShareSheet = true
                    } label: {
                        Label("Share", systemImage: "square.and.arrow.up")
                    }
                }
            }
        } else {
            ToolbarItem {
                Menu {
                    menuActions {
                        shareLink
                    }
                } label: {
                    Label("More", systemImage: "ellipsis")
                }
            }
        }
    }

    private var showsThemeSheet: Binding<Bool> {
        Binding {
            showVersesTheme && usesActionMenu
        } set: {
            showVersesTheme = $0
        }
    }

    @ViewBuilder
    private func menuActions(@ViewBuilder share: () -> some View) -> some View {
        if isRandom {
            randomPoemButton
        }
        share()
            .disabled(shareText.isEmpty)
        if poem?.hasVerseAnalyses == true {
            verseExplanationsToggle
        }
        themeButton
    }
    #endif

    private var shareLink: some View {
        ShareLink(item: shareText) {
            Label("Share", systemImage: "square.and.arrow.up")
        }
    }

    private var themeButton: some View {
        Button {
            showVersesTheme = true
        } label: {
            Label("Theme", systemImage: "textformat.alt")
        }
    }

    private var randomPoemButton: some View {
        Button {
            show(currentType ?? poemType ?? .random())
        } label: {
            Label("Another random poem", systemImage: "shuffle")
        }
        .disabled(loading)
    }

    private var verseExplanationsToggle: some View {
        Toggle(isOn: $showVerseExplanations.animation()) {
            Label("Verse explanations", systemImage: "text.bubble")
        }
    }

    var content: some View {
        List {
            if showsExplainedVerses {
                explainedVerses
            } else {
                poemVerses
            }
            poemNavigation
            #if os(watchOS)
            watchActions
            #elseif os(iOS)
            if isRandom, usesActionMenu, poem != nil {
                randomPoemButton
                    .font(.customFont(style: .subheadline, weight: .semibold))
                    .buttonStyle(.bordered)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .listRowSeparator(.hidden)
            }
            #endif
            poemAnalysis
            poemDescription
            relatedPoems
        }
        .id(poem?.id)
        #if os(watchOS)
        .listStyle(.elliptical)
        #else
        .listStyle(.plain)
        #endif
    }

    #if os(watchOS)
    @ViewBuilder
    private var watchActions: some View {
        if !shareText.isEmpty {
            Section {
                shareLink

                if poem?.hasVerseAnalyses == true {
                    verseExplanationsToggle
                }

                if isRandom {
                    randomPoemButton
                }
            }
            .font(.customFont(style: .body))
        }
    }
    #endif

    var poemVerses: some View {
        Group {
            #if os(macOS) || os(watchOS)
            Group {
                ForEach(verses, id: \.id) { verse in
                    if let verseText = verse.text {
                        Text(selectedFont.surroundedCharacter + verseText + selectedFont.surroundedCharacter)
                        .frame(
                            maxWidth: .infinity,
                            alignment: verse.alignment
                        )
                    }
                }
            }
            .environment(\.layoutDirection, isRTL ? .rightToLeft : .leftToRight)
            #if os(watchOS)
            .font(.customFont(name: selectedFont, style: .body))
            #else
            .textSelection(.enabled)
            .font(.customFont(name: selectedFont, style: .title3))
            .frame(maxWidth: 650)
            .frame(maxWidth: .infinity)
            .padding(.horizontal)
            .padding(.vertical, 5)
            #endif
            #else
            RichText(attributedVerses)
                .frame(maxWidth: 650)
                .frame(maxWidth: .infinity)
            #endif
        }
        #if os(watchOS)
        .listItemTint(.clear)
        #else
        .listRowSeparator(.hidden)
        #endif
        .listRowInsets(.init())
    }

    var explainedVerses: some View {
        ForEach(poem?.stanzas ?? []) { stanza in
            VStack(alignment: .leading, spacing: 10) {
                VStack(spacing: 4) {
                    ForEach(stanza.verses) { verse in
                        Text(verse.text ?? "")
                            .font(.customFont(name: selectedFont, style: verseTextStyle))
                            .frame(maxWidth: .infinity, alignment: verse.alignment)
                    }
                }
                .environment(\.layoutDirection, isRTL ? .rightToLeft : .leftToRight)

                if let analysis = stanza.analysis {
                    Text(analysis)
                        .font(.customFont(style: .footnote))
                        .foregroundStyle(.secondary)
                        .padding(.leading, 10)
                        .overlay(alignment: .leading) {
                            Capsule()
                                .fill(.accent.opacity(0.6))
                                .frame(width: 3)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            #if !os(watchOS)
            .textSelection(.enabled)
            #endif
            .padding(.vertical, 6)
            .frame(maxWidth: 650)
            .frame(maxWidth: .infinity)
        }
    }

    private var verseTextStyle: UXFont.TextStyle {
        #if os(iOS) || os(watchOS)
        .body
        #else
        .title3
        #endif
    }

    @ViewBuilder
    var poemAnalysis: some View {
        if let analysis = poem?.analysis {
            Section {
                VStack(alignment: .leading, spacing: 6) {
                    Text(analysis)
                        .font(.customFont(style: .body))
                        .lineLimit(analysisExpanded ? nil : 4)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        #if !os(watchOS)
                        .textSelection(.enabled)
                        #endif

                    Button {
                        withAnimation {
                            analysisExpanded.toggle()
                        }
                    } label: {
                        Text(analysisExpanded ? "Less" : "More")
                            .font(.customFont(style: .footnote, weight: .semibold))
                    }
                    .buttonStyle(.borderless)
                }
                .frame(maxWidth: 650)
                .frame(maxWidth: .infinity)
            } header: {
                Label("About this poem", systemImage: "sparkles")
                    .font(.customFont(style: .body))
            }
            #if !os(watchOS)
            .listSectionSeparator(.hidden, edges: .bottom)
            .padding(.horizontal)
            #endif
        }
    }

    var poemDescription: some View {
        Group {
            if !phrase.isEmpty {
                Section {
                    Text(phrase)
                        .font(.customFont(style: .body))
                        .frame(maxWidth: 650)
                        .frame(maxWidth: .infinity)
                } header: {
                    Text("Phrase")
                        .font(.customFont(style: .body))
                }
                #if !os(watchOS)
                .listSectionSeparator(.hidden, edges: .bottom)
                .padding(.horizontal)
                #endif
            }
        }
    }

    @ViewBuilder
    var relatedPoems: some View {
        if !related.isEmpty {
            Section {
                ForEach(related) { item in
                    NavigationLink {
                        PoemView(
                            poemType: .poem(id: item.id),
                            initialTitle: item.title,
                            initialPoetName: item.poetName
                        )
                    } label: {
                        PoemRow(
                            title: item.title,
                            excerpt: item.verses.first?.text ?? "",
                            caption: item.poetName
                        )
                    }
                }
            } header: {
                Text("Related poems")
                    .font(.customFont(style: .body))
            }
            #if !os(watchOS)
            .padding(.horizontal)
            #endif
        }
    }

    @ViewBuilder
    private var poemNavigation: some View {
        if poem?.previousID != nil || poem?.nextID != nil {
            HStack(spacing: 12) {
                Button {
                    if let id = poem?.previousID { show(.poem(id: id)) }
                } label: {
                    Label("Previous poem", systemImage: "chevron.backward")
                        .frame(maxWidth: .infinity)
                }
                .disabled(poem?.previousID == nil || loading)
                
                Button {
                    if let id = poem?.nextID { show(.poem(id: id)) }
                } label: {
                    Label("Next poem", systemImage: "chevron.forward")
                        .labelStyle(TrailingIconLabelStyle())
                        .frame(maxWidth: .infinity)
                }
                .disabled(poem?.nextID == nil || loading)
            }
            .font(.customFont(style: .subheadline, weight: .semibold))
            .buttonStyle(.bordered)
            #if os(watchOS)
            .labelStyle(.iconOnly)
            #else
            .frame(maxWidth: 650)
            .frame(maxWidth: .infinity)
            .padding(.horizontal)
            .listRowSeparator(.hidden)
            #endif
            .padding(.vertical, 8)
        }
    }
    
    var emptyStateView: some View {
        Group {
            if !loading && verses.isEmpty, let emptyState {
                EmptyStateView(
                    icon: emptyState.icon,
                    title: LocalizedStringKey(emptyState.title),
                    description: LocalizedStringKey(emptyState.subtitle),
                    showAction: emptyState.showAction,
                    actionTitle: "Try again"
                ) {
                    Task {
                        await getData()
                    }
                }
            } else if loading {
                ProgressView()
            }
        }
    }
}

extension PoemView {
    func getData() async {
        switch currentType ?? poemType {
        case .poem(let id):
            await load { try await $0.getPoem(id: id) }
        case .random(let poetID):
            await load { try await $0.getRandomPoem(poetID: poetID, withAllVerses: true) }
        case nil:
            if verses.isEmpty {
                emptyState = .poemEmpty
            }
        }
    }

    private func show(_ type: PoemType) {
        currentType = type
        analysisExpanded = false
        Task {
            await getData()
        }
    }

    private func load(_ fetch: (MeikadeService) async throws -> Poem) async {
        loading = true
        emptyState = nil

        do {
            let result = try await fetch(MeikadeService())
            poem = result
            if result.verses.isEmpty {
                emptyState = .poemEmpty
            }
        } catch {
            emptyState = .network(subtitle: error.localizedDescription)
            #if DEBUG
            print(error)
            #endif
        }

        loading = false
    }

    private func getRelated() async {
        related = []
        guard let id = poem?.id, poemType != nil else { return }
        do {
            related = try await MeikadeService().getRelatedPoems(poemID: id, limit: 10)
        } catch {
            #if DEBUG
            print(error)
            #endif
        }
    }
}

#if os(iOS)
private struct PoetSubtitle: ViewModifier {
    let poetName: String

    func body(content: Content) -> some View {
        if #available(iOS 26.0, *) {
            content.navigationSubtitle(Text(poetName).font(.customFont(style: .caption1)))
        } else {
            content
        }
    }
}
#endif

private struct TrailingIconLabelStyle: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 6) {
            configuration.title
            configuration.icon
        }
    }
}

#Preview {
    NavigationStack {
        PoemView(poem: .preview)
    }
    .environment(\.locale, .init(identifier: "fa"))
    .environment(\.layoutDirection, .rightToLeft)
}
