//
//  main.swift
//  bookshelf
//
//  Created by Даниил on 17.02.2026.
//

import Foundation

func main() {
    let shelf: BookShelfProtocol = BookShelf() // или newBookShelf(), если есть фабрика
        
    runConsoleInterface(shelf: shelf)
}

main()
