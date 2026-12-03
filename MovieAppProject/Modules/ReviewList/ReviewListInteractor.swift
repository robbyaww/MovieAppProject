//
//  ReviewListInteractor.swift
//  MovieAppProject
//
//  Created by Robby Awalul on 03/12/26.
//

import Foundation

final class ReviewListInteractor: ReviewListInteractorInput {
    private let repository: any MovieRepository

    init(repository: any MovieRepository) {
        self.repository = repository
    }

    func fetchReviews(movieID: Int, page: Int) async throws(AppError) -> Page<Review> {
        let result = try await repository.reviews(movieID: movieID, page: page)
        return Page(
            page: result.page,
            totalPages: result.totalPages,
            totalResults: result.totalResults,
            items: result.items.map(Self.normalized)
        )
    }

    static func normalized(_ review: Review) -> Review {
        let content = review.content
            .replacing("\r\n", with: "\n")
            .replacing(/\n{3,}/, with: "\n\n")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        return Review(
            id: review.id,
            authorName: review.authorName,
            avatarPath: review.avatarPath,
            rating: review.rating,
            content: content,
            createdAt: review.createdAt,
            url: review.url
        )
    }
}
