//
//  MovieDetailContract.swift
//  MovieAppProject
//
//  Created by Robby Awalul on 03/12/26.
//

import Foundation

struct MovieDetailResult: Equatable, Sendable {
    let detail: MovieDetail
    let trailer: Video?
    let reviewPreview: [Review]
    let totalReviews: Int
}

struct TrailerViewModel: Equatable {
    let title: String
    let thumbnailURL: URL?
}

struct ReviewSnippetViewModel: Equatable {
    let author: String
    let excerpt: String
}

struct MovieDetailViewModel: Equatable {
    let title: String
    let tagline: String?
    let backdropURL: URL?
    let posterURL: URL?
    let metadata: String
    let genres: [String]
    let overview: String
    let trailer: TrailerViewModel?
    let reviews: [ReviewSnippetViewModel]
    let seeAllReviewsTitle: String?
}

enum MovieDetailViewState: Equatable {
    case loading
    case content(MovieDetailViewModel)
    case error(message: String, canRetry: Bool)
}

@MainActor
protocol MovieDetailViewInput: AnyObject {
    func render(_ state: MovieDetailViewState)
}

@MainActor
protocol MovieDetailViewOutput: AnyObject {
    func viewDidLoad()
    func didTapRetry()
    func didTapTrailer()
    func didTapSeeAllReviews()
}

protocol MovieDetailInteractorInput: Sendable {
    func fetchDetail(movieID: Int) async throws(AppError) -> MovieDetailResult
}

@MainActor
protocol MovieDetailRouterInput: AnyObject {
    func showReviews(movieID: Int, title: String)
    func showTrailer(videoKey: String, title: String)
}
