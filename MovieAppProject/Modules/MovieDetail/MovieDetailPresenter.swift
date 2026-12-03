//
//  MovieDetailPresenter.swift
//  MovieAppProject
//
//  Created by Robby Awalul on 03/12/26.
//

import Foundation

@MainActor
final class MovieDetailPresenter {
    weak var view: (any MovieDetailViewInput)?

    private let movieID: Int
    private let interactor: any MovieDetailInteractorInput
    private let router: any MovieDetailRouterInput
    private let imageURLBuilder: ImageURLBuilder
    private var result: MovieDetailResult?
    private(set) var loadTask: Task<Void, Never>?

    init(
        movieID: Int,
        interactor: any MovieDetailInteractorInput,
        router: any MovieDetailRouterInput,
        imageURLBuilder: ImageURLBuilder
    ) {
        self.movieID = movieID
        self.interactor = interactor
        self.router = router
        self.imageURLBuilder = imageURLBuilder
    }

    isolated deinit {
        loadTask?.cancel()
    }

    private func load() {
        loadTask?.cancel()
        view?.render(.loading)
        let movieID = self.movieID
        loadTask = Task { [weak self, interactor] in
            do {
                let result = try await interactor.fetchDetail(movieID: movieID)
                guard !Task.isCancelled else { return }
                self?.show(result)
            } catch {
                self?.show(AppError(error))
            }
        }
    }

    private func show(_ result: MovieDetailResult) {
        self.result = result
        view?.render(.content(makeViewModel(result)))
    }

    private func show(_ error: AppError) {
        guard error != .cancelled else { return }
        view?.render(.error(message: error.userMessage, canRetry: error.isRetryable))
    }

    private func makeViewModel(_ result: MovieDetailResult) -> MovieDetailViewModel {
        let detail = result.detail
        let rating = detail.voteCount > 0
            ? "\(DisplayFormatter.rating(average: detail.voteAverage, votes: detail.voteCount)) (\(DisplayFormatter.votes(detail.voteCount)))"
            : String(localized: "Not rated")
        let metadata = [
            DisplayFormatter.releaseDate(detail.releaseDate),
            DisplayFormatter.runtime(minutes: detail.runtime),
            rating,
        ]
        .compactMap { $0 }
        .joined(separator: " · ")

        let trailer = result.trailer.map {
            TrailerViewModel(
                title: $0.name,
                thumbnailURL: URL(string: "https://img.youtube.com/vi/\($0.key)/hqdefault.jpg")
            )
        }
        let reviews = result.reviewPreview.map {
            ReviewSnippetViewModel(author: $0.authorName ?? String(localized: "Anonymous"), excerpt: $0.content)
        }

        return MovieDetailViewModel(
            title: detail.title,
            tagline: detail.tagline,
            backdropURL: imageURLBuilder.url(path: detail.backdropPath ?? detail.posterPath, size: .backdrop),
            posterURL: imageURLBuilder.url(path: detail.posterPath, size: .posterLarge),
            metadata: metadata,
            genres: detail.genres.map(\.name),
            overview: detail.overview.isEmpty ? String(localized: "No overview available.") : detail.overview,
            trailer: trailer,
            reviews: reviews,
            seeAllReviewsTitle: result.totalReviews > 0
                ? String(localized: "See all reviews (\(result.totalReviews))")
                : nil
        )
    }
}

// MARK: - MovieDetailViewOutput

extension MovieDetailPresenter: MovieDetailViewOutput {
    func viewDidLoad() { load() }
    func didTapRetry() { load() }

    func didTapTrailer() {
        guard let trailer = result?.trailer else { return }
        router.showTrailer(videoKey: trailer.key, title: trailer.name)
    }

    func didTapSeeAllReviews() {
        guard let detail = result?.detail else { return }
        router.showReviews(movieID: detail.id, title: detail.title)
    }
}
