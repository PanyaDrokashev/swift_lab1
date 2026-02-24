//
//  BookShelfProtocol.swift
//  bookshelf
//
//  Created by Даниил on 18.02.2026.
//

enum SearchQuery {
    case title(String)
    case author(String)
    case genre(String)
    case tag(String)
    case year(String)
}

extension SearchQuery {
    var normalizedQuery: String {
        switch self {
        case .title(let s), .author(let s), .tag(let s):
            return s
        case .genre, .year:
            return ""
        }
    }
}

protocol BookShelfProtocol {
    func add(_ book: Book) throws
    func delete(id: String) throws
    func list() -> [Book]
    func search(_ query: SearchQuery) -> [Book]
}
