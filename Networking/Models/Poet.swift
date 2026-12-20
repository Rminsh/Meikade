//
//  Poet.swift
//  Meikade
//
//  Created by Armin on 12/25/23.
//

import Foundation

struct Poet: Codable, Hashable, Identifiable, Sendable {
    let id: Int
    let name: String
    let about: String
    let image: String
    let wikipedia: String
    let poemCount: Int
    let views: Int
    let books: [BookSummary]

    var imageURL: URL? {
        URL(string: image)
    }

    var link: String {
        "page:/poet?id=\(id)"
    }
}

extension Poet {
    static let placeholder = Poet(
        id: 2,
        name: "حافظ",
        about: "خواجه شمس‌الدین محمد شیرازی متخلص به حافظ، غزلسرای بزرگ و از خداوندان شعر و ادب پارسی است.",
        image: "",
        wikipedia: "",
        poemCount: 595,
        views: 0,
        books: [
            BookSummary(id: 24, title: "غزلیات", poetID: 2, poemCount: 495),
            BookSummary(id: 25, title: "قطعات", poetID: 2, poemCount: nil),
            BookSummary(id: 26, title: "رباعیات", poetID: 2, poemCount: nil)
        ]
    )
}
