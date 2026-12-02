//
//  TMBDEntities.swift
//  MovieAppProject
//
//  Created by Robby Awalul on 02/12/26.
//

import Foundation

struct Genre: Identifiable, Hashable, Sendable {
    let id: Int
    let name: String
}

struct Movie: Identifiable, Hashable, Sendable {
    let id: Int
    let title: String
    let overview: String
    let posterPath: String?
    let backdropPath: String?
    let releaseDate: Date?
    let voteAverage: Double
    let voteCount: Int
}

struct Video: Identifiable, Hashable, Sendable {
    let id: String
    let key: String
    let name: String
    let site: String
    let type: String
    let isOfficial: Bool
    let publishedAt: Date?
}

struct Review: Identifiable, Hashable, Sendable {
    let id: String
    let authorName: String?
    let avatarPath: String?
    let rating: Double?
    let content: String
    let createdAt: Date?
    let url: URL?
}

struct Page<Item: Hashable & Sendable>: Hashable, Sendable {
    let page: Int
    let totalPages: Int
    let totalResults: Int
    let items: [Item]

    static var empty: Page { Page(page: 1, totalPages: 0, totalResults: 0, items: []) }
}

struct MovieDetail: Identifiable, Hashable, Sendable {
    let id: Int
    let title: String
    let tagline: String?
    let overview: String
    let posterPath: String?
    let backdropPath: String?
    let releaseDate: Date?
    let runtime: Int?
    let genres: [Genre]
    let voteAverage: Double
    let voteCount: Int
    let videos: [Video]
    let reviews: Page<Review>
}

