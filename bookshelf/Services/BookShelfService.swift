//
//  BookShelfService.swift
//  bookshelf
//
//  Created by Даниил on 18.02.2026.
//

import Foundation
class BookShelf {
    private var booksById: [String: Book] = [:]
    private var books: [Book] = []
}

extension BookShelf: BookShelfProtocol {
    var count: Int {
        books.count
    }
    
    func add(_ book: Book) throws {
        if booksById[book.id] != nil {
            throw LibraryError.duplicateId(book.id)
        }
        
        booksById[book.id] = book
        books.append(book)
    }
    
    func delete(id: String) throws {
        if booksById[id] == nil {
            throw LibraryError.notFound(id: id)
        }
        
        booksById[id] = nil
        books.removeAll {$0.id == id}
    }
        
    func list() -> [Book] {
        return books
    }
        
    func search(_ query: SearchQuery) -> [Book] {
        let q = query.normalizedQuery.lowercased()
        
        return books.filter { book in
                switch query {
                case .title, .author:
                            return book.title.lowercased().contains(q) ||
                                   book.author.lowercased().contains(q)
                    
                case .genre(let g):
                    return book.genre.rawValue == g
                    
                case .tag(let t):
                    return book.tags.contains { $0.localizedCaseInsensitiveCompare(t) == .orderedSame }
                    
                case .year(let year):
                    return String(book.publicationYear ?? 0) == year
                }
            }
    }
}


