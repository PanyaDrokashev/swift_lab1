//
//  Book.swift
//  bookshelf
//
//  Created by Даниил on 18.02.2026.
//
enum Genre: String, CaseIterable, Codable {
    case fiction, nonFiction, mystery, sciFi, biography, fantasy
}

struct Book: Identifiable, Codable, Equatable {
    let id: String
    var title: String
    var author: String
    var publicationYear: Int?
    var genre: Genre
    var tags: [String]
}
