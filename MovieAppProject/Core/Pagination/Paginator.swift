//
//  Paginator.swift
//  MovieAppProject
//
//  Created by Robby Awalul on 02/12/26.
//

import Foundation

struct Paginator<Item: Identifiable & Hashable & Sendable> {
    static var maxPage: Int { 500 }

    private(set) var items: [Item] = []
    private(set) var nextPage = 1
    private(set) var totalPages: Int?
    private(set) var isLoading = false
    private var seenIDs: Set<Item.ID> = []

    var hasMore: Bool {
        guard let totalPages else { return true }
        return nextPage <= min(totalPages, Self.maxPage)
    }

    mutating func beginLoading() -> Int? {
        guard !isLoading, hasMore else { return nil }
        isLoading = true
        return nextPage
    }

    mutating func finishLoading(_ page: Page<Item>) {
        let fresh = page.items.filter { seenIDs.insert($0.id).inserted }
        items.append(contentsOf: fresh)
        totalPages = page.totalPages
        nextPage = page.page + 1
        isLoading = false
    }

    mutating func failLoading() {
        isLoading = false
    }

    mutating func markEnd() {
        totalPages = nextPage - 1
        isLoading = false
    }
}
