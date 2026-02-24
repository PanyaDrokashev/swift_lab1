//
//  CLI.swift
//  bookshelf
//
//  Created by Даниил on 18.02.2026.
//

import Foundation

func printHeader(_ text: String) {
    print("\n" + String(repeating: "=", count: 40))
    print("  \(text.uppercased())")
    print(String(repeating: "=", count: 40))
}

func printPrompt(_ prompt: String, defaultValue: String? = nil) -> String {
    let def = defaultValue.map { " (\($0))" } ?? ""
    print("\(prompt)\(def): ", terminator: "")
    let input = readLine()?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    return input.isEmpty && defaultValue != nil ? defaultValue! : input
}

func printError(_ message: String) {
    print("❌ \(message)")
}

func printSuccess(_ message: String) {
    print("✅ \(message)")
}

func printBookShort(_ book: Book) {
    let year = book.publicationYear.map { String($0) } ?? "—"
    let tagsStr = book.tags.isEmpty ? "" : " [\(book.tags.joined(separator: ", "))]"
    
    print("  • \(book.title) — \(book.author) (\(year), \(book.genre.rawValue))\(tagsStr)")
    print("    id: \(book.id)")
}

func printBooks(_ books: [Book]) {
    if books.isEmpty {
        print("  (библиотека пуста)")
        return
    }
    
    print("  Найдено книг: \(books.count)\n")
    books.forEach { printBookShort($0) }
}


func runConsoleInterface(shelf: BookShelfProtocol) {
    printHeader("BOOKSHELF")
    print("Команды: add, list, search, delete, exit")
    print("Для выхода введите exit или quit\n")
    
    while true {
        let input = printPrompt("> ").lowercased()
        
        if input == "exit" || input == "quit" || input == "q" {
            print("\nДо встречи!")
            break
        }
        
        do {
            switch input {
            case "add":
                try handleAddBook(shelf)
                
            case "list":
                printHeader("СПИСОК КНИГ")
                printBooks(shelf.list())
                
            case "search":
                try handleSearch(shelf)
                
            case "delete":
                try handleDelete(shelf)
                
            case "":
                continue
                
            default:
                print("Неизвестная команда. Доступно: add, list, search, delete, exit")
            }
        } catch {
            printError(error.localizedDescription)
        }
        
        print("")
    }
}

private func handleAddBook(_ shelf: BookShelfProtocol) throws {
    printHeader("ДОБАВИТЬ КНИГУ")
    
    let title  = printPrompt("Название")
    let author = printPrompt("Автор")
    
    guard !title.isEmpty else {
        throw LibraryError.emptyTitle
    }
    guard !author.isEmpty else {
        throw LibraryError.emptyAuthor
    }
    
    let yearStr = printPrompt("Год издания", defaultValue: "")
    let year = yearStr.isEmpty ? nil : Int(yearStr)
    
    let genreRaw = printPrompt("Жанр", defaultValue: "fiction")
    guard let genre = Genre(rawValue: genreRaw.lowercased()) else {
        throw NSError(domain: "", code: -1, userInfo: [NSLocalizedDescriptionKey: "Неизвестный жанр"])
    }
    
    let tagsStr = printPrompt("Теги через запятую", defaultValue: "")
    let tags = tagsStr.isEmpty ? [] : tagsStr.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces).lowercased() }
    
    let book = Book(
        id: UUID().uuidString,
        title: title,
        author: author,
        publicationYear: year,
        genre: genre,
        tags: tags
    )
    
    try shelf.add(book)
    printSuccess("Книга добавлена")
    printBookShort(book)
}

private func handleSearch(_ shelf: BookShelfProtocol) throws {
    printHeader("ПОИСК")
    print("  t — по названию")
    print("  a — по автору")
    print("  g — по жанру")
    print("  y — по году")
    print("  tag — по тегу")
    
    let type = printPrompt("Тип поиска (t/a/g/y/tag)").lowercased()
    
    let value = printPrompt("Значение").trimmingCharacters(in: .whitespaces)
    guard !value.isEmpty else {
        print("Поиск отменён")
        return
    }
    
    let query: SearchQuery
    
    switch type {
    case "t":
        query = .title(value)
    case "a":
        query = .author(value)
    case "g":
        guard let g = Genre(rawValue: value.lowercased()) else {
            throw NSError(domain: "", code: -1, userInfo: [NSLocalizedDescriptionKey: "Неизвестный жанр"])
        }
        query = .genre(g.rawValue)
    case "y":
        guard let y = Int(value) else {
            throw NSError(domain: "", code: -1, userInfo: [NSLocalizedDescriptionKey: "Год должен быть числом"])
        }
        query = .year(String(y))
    case "tag":
        query = .tag(value)
    default:
        print("Неверный тип поиска")
        return
    }
    
    let results = shelf.search(query)
    
    printHeader("РЕЗУЛЬТАТЫ ПОИСКА")
    printBooks(results)
}

private func handleDelete(_ shelf: BookShelfProtocol) throws {
    printHeader("УДАЛЕНИЕ КНИГИ")
    let id = printPrompt("Введите ID книги")
    
    guard !id.isEmpty else {
        print("Отменено")
        return
    }
    
    try shelf.delete(id: id)
    printSuccess("Книга удалена")
}
