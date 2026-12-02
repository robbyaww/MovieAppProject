//
//  Untitled.swift
//  MovieAppProject
//
//  Created by Robby Awalul on 02/12/26.
//

import Foundation

struct PageDTO<Item: Decodable & Sendable>: Decodable, Sendable {
    let page: Int
    let results: [Item]
    let totalPages: Int
    let totalResults: Int
}

struct GenreListDTO: Decodable, Sendable {
    let genres: [GenreDTO]
}

struct GenreDTO: Decodable, Sendable {
    let id: Int
    let name: String
}

struct MovieDTO: Decodable, Sendable {
    let id: Int
    let title: String
    let overview: String?
    let posterPath: String?
    let backdropPath: String?
    let releaseDate: String?
    let voteAverage: Double?
    let voteCount: Int?
}

struct MovieDetailDTO: Decodable, Sendable {
    let id: Int
    let title: String
    let tagline: String?
    let overview: String?
    let posterPath: String?
    let backdropPath: String?
    let releaseDate: String?
    let runtime: Int?
    let genres: [GenreDTO]?
    let voteAverage: Double?
    let voteCount: Int?
    let videos: VideoListDTO?
    let reviews: PageDTO<ReviewDTO>?
}

struct VideoListDTO: Decodable, Sendable {
    let results: [VideoDTO]
}

struct VideoDTO: Decodable, Sendable {
    let id: String
    let key: String
    let name: String
    let site: String
    let type: String
    let official: Bool?
    let publishedAt: String?
}

struct ReviewDTO: Decodable, Sendable {
    let id: String
    let author: String?
    let authorDetails: AuthorDetailsDTO?
    let content: String
    let createdAt: String?
    let url: String?
}

struct AuthorDetailsDTO: Decodable, Sendable {
    let name: String?
    let username: String?
    let avatarPath: String?
    let rating: Double?
}

