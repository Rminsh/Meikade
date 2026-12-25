//
//  ModelTests.swift
//  Meikade
//
//  Created by Armin on 11/18/24.
//

import Testing
import Foundation
@testable import Meikade

@Suite(.tags(.model))
struct ModelTests {
    @Test("v4 poet payload maps into Poet with its books")
    func poetPayload() throws {
        let json = Data("""
        {
          "result": {
            "about": "خواجه شمس‌الدین محمد شیرازی",
            "avatar": "/user/2/avatar",
            "books": [
              {"author_id": 2, "description": "", "id": 24, "parent_id": null, "public_book": 1, "title": "غزلیات"},
              {"author_id": 2, "description": "", "id": 10001, "parent_id": null, "public_book": 1, "title": "فال حافظ"}
            ],
            "color": null,
            "firstname": "حافظ",
            "home": "https://fa.wikipedia.org/wiki/",
            "id": 2,
            "lastname": null,
            "total_contents": 595,
            "total_views": 4934071,
            "type": "poet",
            "username": "hafez_official"
          },
          "status": true
        }
        """.utf8)
        
        let poet = try JSONDecoder().decode(V4Response<V4User>.self, from: json).result.asPoet()
        #expect(poet.id == 2)
        #expect(poet.name == "حافظ")
        #expect(poet.image == "https://api.meikade.com/api/v4/user/2/avatar")
        #expect(poet.poemCount == 595)
        #expect(poet.books.map(\.id) == [24, 10001])
        #expect(poet.books.first?.link == "page:/poet?id=2&catId=24")
    }
    
    @Test("v4 user search keeps only poets")
    func poetsFilter() throws {
        let json = Data("""
        {
          "result": [
            {"id": 7, "firstname": "سعدی", "type": "poet", "avatar": "/user/7/avatar"},
            {"id": 9001, "firstname": "سعدی شیرازی", "type": "normal", "avatar": null}
          ],
          "status": true
        }
        """.utf8)
        
        let users = try JSONDecoder().decode(V4Response<[V4User]>.self, from: json).result
        #expect(users.filter(\.isPoet).map(\.id) == [7])
    }
    
    @Test("v4 book payload maps sub-books and poems")
    func bookPayload() throws {
        let json = Data("""
        {
          "result": {
            "author": {"id": 5, "firstname": "مولوی", "type": "poet"},
            "author_id": 5,
            "books": [
              {"author_id": 5, "id": 99, "parent_id": 98, "title": "غزلیات"},
              {"author_id": 5, "id": 102, "parent_id": 98, "title": "رباعیات"}
            ],
            "contents": [
              {
                "id": 7893,
                "title": "بخش ۱ - سر آغاز",
                "description": "بشنو این نی چون شکایت می‌کند\\nاز جدایی‌ها حکایت می‌کند",
                "owner_id": 5,
                "book_id": 98,
                "views": 120
              }
            ],
            "id": 98,
            "parent": null,
            "parent_id": null,
            "title": "دیوان شمس",
            "total_contents": 0
          },
          "status": true
        }
        """.utf8)
        
        let book = try JSONDecoder().decode(V4Response<V4Book>.self, from: json).result.asBook()
        #expect(book.title == "دیوان شمس")
        #expect(book.poetName == "مولوی")
        #expect(book.books.map(\.link) == ["page:/poet?id=5&catId=99", "page:/poet?id=5&catId=102"])
        #expect(book.poems.first?.excerpt == "بشنو این نی چون شکایت می‌کند")
        #expect(book.poems.first?.link == "page:/poet?id=5&poemId=7893")
        #expect(book.isEmpty == false)
    }
    
    @Test("v4 content and verses map into Poem")
    func poemPayload() throws {
        let content = Data("""
        {
          "result": {
            "ai_analize": {"ganjoor_analysis": "در این شعر حافظ از عشق\\n و چالش‌های آن سخن می‌گوید.", "id": 108908},
            "book": {"author_id": 2, "id": 24, "parent_id": null, "title": "غزلیات"},
            "book_id": 24,
            "description": "الا یا ایها الساقی ادر کاسا و ناولها",
            "id": 2130,
            "next_content_id": 2131,
            "owner": {"avatar": "/user/2/avatar", "firstname": "حافظ", "id": 2, "type": "poet"},
            "owner_id": 2,
            "poem": {
              "content_id": 2130,
              "phrase": "مشکلاتتان بزودی حل خواهد شد",
              "verses": [
                {"ai_analize": null, "content_id": 2130, "id": 100619, "master": 1, "order": 1, "position": 0, "text": "الا یا ایها الساقی ادر کاسا و ناولها"}
              ]
            },
            "previous_content_id": null,
            "title": "غزل شمارهٔ ۱",
            "views": 34928
          },
          "status": true
        }
        """.utf8)
        let verses = Data("""
        {
          "result": {
            "offset": 0,
            "verses": [
              {"ai_analize": {"ganjoor_analysis": "ای ساقی! جامی را بگردان.", "id": 722038}, "content_id": 2130, "id": 100619, "master": 1, "order": 1, "position": 0, "text": "الا یا ایها الساقی ادر کاسا و ناولها"},
              {"ai_analize": {"ganjoor_analysis": null, "id": 722039}, "content_id": 2130, "id": 100620, "master": 0, "order": 2, "position": 1, "text": "که عشق آسان نمود اول ولی افتاد مشکل‌ها"}
            ]
          },
          "status": true
        }
        """.utf8)
        
        let decoder = JSONDecoder()
        let v4Content = try decoder.decode(V4Response<V4Content>.self, from: content).result
        let v4Verses = try decoder.decode(V4Response<V4VersesPage>.self, from: verses).result.verses
        
        let preview = v4Content.asPoem()
        #expect(preview.verses.count == 1)
        
        let poem = v4Content.asPoem(verses: v4Verses)
        #expect(poem.id == 2130)
        #expect(poem.title == "غزل شمارهٔ ۱")
        #expect(poem.poetID == 2)
        #expect(poem.poetName == "حافظ")
        #expect(poem.bookID == 24)
        #expect(poem.bookTitle == "غزلیات")
        #expect(poem.phrase == "مشکلاتتان بزودی حل خواهد شد")
        #expect(poem.analysis == "در این شعر حافظ از عشق و چالش‌های آن سخن می‌گوید.")
        #expect(poem.previousID == nil)
        #expect(poem.nextID == 2131)
        #expect(poem.verses.map(\.id) == [100619, 100620])
        #expect(poem.verses.map(\.position) == [0, 1])
        #expect(poem.verses.first?.analysis == "ای ساقی! جامی را بگردان.")
        #expect(poem.verses.last?.analysis == nil)
    }
    
    @Test("v4 verse search maps the matching line and its poem")
    func verseMatchPayload() throws {
        let json = Data("""
        {
          "result": [
            {
              "content": {
                "id": 2130,
                "owner": {"firstname": "حافظ", "id": 2, "type": "poet"},
                "title": "غزل شمارهٔ ۱"
              },
              "content_id": 2130,
              "id": 100620,
              "order": 2,
              "position": 1,
              "text": "که عشق آسان نمود اول ولی افتاد مشکل‌ها"
            }
          ],
          "status": true
        }
        """.utf8)

        let matches = try JSONDecoder().decode(V4Response<[V4VerseMatch]>.self, from: json).result.map { $0.asVerseMatch() }
        #expect(matches == [
            VerseMatch(
                id: 100620,
                text: "که عشق آسان نمود اول ولی افتاد مشکل‌ها",
                poemID: 2130,
                poemTitle: "غزل شمارهٔ ۱",
                poetName: "حافظ"
            )
        ])
    }
    
    @Test("Verses group into couplets carrying their explanation")
    func stanzas() {
        let poem = Poem(
            id: 1, title: "", poetID: nil, poetName: "", poetImage: "",
            bookID: nil, bookTitle: "", phrase: "", analysis: nil,
            verses: [
                Verse(id: 1, verseOrder: 1, position: 0, text: "a", analysis: "first"),
                Verse(id: 2, verseOrder: 2, position: 1, text: "b"),
                Verse(id: 3, verseOrder: 3, position: 0, text: "c"),
                Verse(id: 4, verseOrder: 4, position: 1, text: "d", analysis: "second"),
                Verse(id: 5, verseOrder: 5, position: -1, text: "e")
            ],
            previousID: nil, nextID: nil
        )
        #expect(poem.stanzas.map { $0.verses.map(\.id) } == [[1, 2], [3, 4], [5]])
        #expect(poem.stanzas.map(\.analysis) == ["first", "second", nil])
        #expect(poem.hasVerseAnalyses)
    }
    
    @Test("Poem survives the widget cache round trip")
    func poemCodable() throws {
        let data = try JSONEncoder().encode(Poem.preview)
        let decoded = try JSONDecoder().decode(Poem.self, from: data)
        #expect(decoded == Poem.preview)
    }
    
    @Test("v4 explore payload maps poets, poems and books, and drops the main menu")
    func currentExplorePayload() throws {
        let json = Data("""
        {
          "result": {
            "rows": [
              {
                "title": "top_users",
                "main_menu": false,
                "scrollable": true,
                "users": [
                  {
                    "id": 2,
                    "firstname": "حافظ",
                    "username": "hafez_official",
                    "avatar": "/user/2/avatar",
                    "about": "خواجه شمس‌الدین"
                  }
                ],
                "books": null,
                "contents": null
              },
              {
                "title": "main_menu",
                "main_menu": true,
                "scrollable": false,
                "users": null,
                "books": null,
                "contents": null
              },
              {
                "title": "top_rated_contents",
                "main_menu": false,
                "scrollable": true,
                "users": null,
                "books": null,
                "contents": [
                  {
                    "id": 2130,
                    "title": "غزل شمارهٔ ۱",
                    "description": "الا یا ایها الساقی ادر کاسا و ناولها\\nکه عشق آسان نمود اول ولی افتاد مشکل‌ها",
                    "owner_id": 2,
                    "owner": {
                      "id": 2,
                      "firstname": "حافظ",
                      "avatar": "/user/2/avatar"
                    }
                  }
                ]
              },
              {
                "title": "top_rated_books",
                "main_menu": false,
                "scrollable": true,
                "users": null,
                "contents": null,
                "books": [
                  {
                    "id": 24,
                    "title": "غزلیات",
                    "author_id": 2,
                    "author": {
                      "id": 2,
                      "firstname": "حافظ",
                      "avatar": "/user/2/avatar"
                    }
                  }
                ]
              }
            ]
          }
        }
        """.utf8)
        
        let sections = try JSONDecoder().decode(V4ExploreResponse.self, from: json).result.sections()
        #expect(sections.map(\.id) == ["top_users", "top_rated_contents", "top_rated_books"])
        #expect(sections.map(\.kind) == [.poets, .poems, .books])
        
        #expect(sections[0].section == "Featured poets")
        #expect(sections[0].modelData.first?.title == "حافظ")
        #expect(sections[0].modelData.first?.link == "page:/poet?id=2")
        #expect(sections[0].modelData.first?.image == "https://api.meikade.com/api/v4/user/2/avatar")
        
        #expect(sections[1].modelData.first?.link == "page:/poet?id=2&poemId=2130")
        #expect(sections[1].modelData.first?.subtitle == "الا یا ایها الساقی ادر کاسا و ناولها\nکه عشق آسان نمود اول ولی افتاد مشکل‌ها")
        #expect(sections[1].modelData.first?.caption == "حافظ")
        #expect(sections[2].modelData.first?.link == "page:/poet?id=2&catId=24")
        #expect(sections[2].modelData.first?.subtitle == "حافظ")
        
        let feed = ExploreFeed(sections: sections)
        #expect(feed.featuredPoem?.id == "content-2130")
        #expect(feed.sections.map(\.kind) == [.poets, .books])
    }
}

@Suite(.tags(.api))
struct RouterTests {
    @Test func parsesPoetLink() async {
        let route = Router.parse(link: "page:/poet?id=2")
        #expect(route == .poet(poetID: 2))
    }
    
    @Test func parsesPoemLink() async {
        let route = Router.parse(link: "page:/poet?id=2&poemId=2130")
        #expect(route == .poem(poemID: 2130))
    }
    
    @Test func parsesBookLink() async {
        let route = Router.parse(link: "page:/poet?id=2&catId=24")
        #expect(route == .book(bookID: 24))
    }
    
    @Test func parsesHafezDivinationBook() {
        #expect(Router.parse(link: "page:/poet?id=2&catId=10001") == .hafizFaal)
        #expect(Router.route(for: "page:/poem/hafiz_faal") == .hafizFaal)
        #expect(Router.route(for: "page:/poets") == .allPoets)
    }
}
