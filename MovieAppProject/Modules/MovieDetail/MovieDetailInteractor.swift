//
//  MovieDetailInteractor.swift
//  MovieAppProject
//
//  Created by Robby Awalul on 03/12/26.
//

import Foundation

final class MovieDetailInteractor: MovieDetailInteractorInput {
    private let repository: any MovieRepository

    init(repository: any MovieRepository) {
        self.repository = repository
    }

    func fetchDetail(movieID: Int) async throws(AppError) -> MovieDetailResult {
        let detail = try await repository.movieDetail(id: movieID)
        return MovieDetailResult(
            detail: detail,
            trailer: Self.bestTrailer(in: detail.videos),
            reviewPreview: Array(detail.reviews.items.prefix(2)),
            totalReviews: detail.reviews.totalResults
        )
    }

    static func bestTrailer(in videos: [Video]) -> Video? {
        let youTube = videos.filter {
            $0.site.caseInsensitiveCompare("YouTube") == .orderedSame && !$0.key.isEmpty
        }
        let priorities: [(Video) -> Bool] = [
            { $0.type == "Trailer" && $0.isOfficial },
            { $0.type == "Trailer" },
            { $0.type == "Teaser" },
            { _ in true },
        ]
        for matches in priorities {
            let newest = youTube.filter(matches).max {
                ($0.publishedAt ?? .distantPast) < ($1.publishedAt ?? .distantPast)
            }
            if let newest { return newest }
        }
        return nil
    }
}
