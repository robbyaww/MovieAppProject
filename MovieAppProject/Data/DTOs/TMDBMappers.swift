//
//  TMDBMappers.swift
//  MovieAppProject
//
//  Created by Robby Awalul on 02/12/26.
//

import Foundation

enum TMDBDate {
    static func day(_ string: String?) -> Date? {
        guard let string, !string.isEmpty else { return nil }
        return try? Date(string, strategy: Date.ISO8601FormatStyle().year().month().day())
    }
    
    static func timestamp(_ string: String?) -> Date? {
        guard let string, !string.isEmpty else { return nil }
        let withFraction = Date.ISO8601FormatStyle(includingFractionalSeconds: true)
        return (try? Date(string, strategy: withFraction)) ?? (try? Date(string, strategy: .iso8601))
    }
}

private extension Optional where Wrapped == String {
    var nonBlank: String? {
        guard let value = self?.trimmingCharacters(in: .whitespacesAndNewlines), !value.isEmpty else { return nil }
        return value
    }
}

extension PageDTO {
    func toDomain<T: Hashable & Sendable>(_ transform: (Item) -> T) -> Page<T> {
        Page(page: page, totalPages: totalPages, totalResults: totalResults, items: results.map(transform))
    }
}

extension GenreDTO {
    func toDomain() -> Genre { Genre(id: id, name: name) }
}

extension MovieDTO {
    func toDomain() -> Movie {
        Movie(
            id: id,
            title: title,
            overview: overview.nonBlank ?? "",
            posterPath: posterPath.nonBlank,
            backdropPath: backdropPath.nonBlank,
            releaseDate: TMDBDate.day(releaseDate),
            voteAverage: voteAverage ?? 0,
            voteCount: voteCount ?? 0
        )
    }
}

extension VideoDTO {
    func toDomain() -> Video {
        Video(
            id: id,
            key: key,
            name: name,
            site: site,
            type: type,
            isOfficial: official ?? false,
            publishedAt: TMDBDate.timestamp(publishedAt)
        )
    }
}

extension ReviewDTO {
    func toDomain() -> Review {
        Review(
            id: id,
            authorName: authorDetails?.name.nonBlank ?? author.nonBlank ?? authorDetails?.username.nonBlank,
            avatarPath: authorDetails?.avatarPath.nonBlank,
            rating: authorDetails?.rating,
            content: content,
            createdAt: TMDBDate.timestamp(createdAt),
            url: url.nonBlank.flatMap { URL(string: $0) }
        )
    }
}

extension MovieDetailDTO {
    func toDomain() -> MovieDetail {
        MovieDetail(
            id: id,
            title: title,
            tagline: tagline.nonBlank,
            overview: overview.nonBlank ?? "",
            posterPath: posterPath.nonBlank,
            backdropPath: backdropPath.nonBlank,
            releaseDate: TMDBDate.day(releaseDate),
            runtime: runtime,
            genres: (genres ?? []).map { $0.toDomain() },
            voteAverage: voteAverage ?? 0,
            voteCount: voteCount ?? 0,
            videos: (videos?.results ?? []).map { $0.toDomain() },
            reviews: reviews?.toDomain { $0.toDomain() } ?? .empty
        )
    }
}

