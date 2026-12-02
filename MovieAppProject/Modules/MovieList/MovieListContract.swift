//
//  MovieListContract.swift
//  MovieAppProject
//
//  Created by Robby Awalul on 02/12/26.
//

import Foundation

struct MovieCellViewModel: Hashable, Sendable {
    let id: Int
    let title: String
    let year: String
    let rating: String
    let posterURL: URL?
    let accessibilityLabel: String
}

struct MovieListViewState: Equatable {
    enum Phase: Equatable {
        case loading
        case content
        case empty(message: String)
        case error(message: String, canRetry: Bool)
    }

    var phase: Phase
    var items: [MovieCellViewModel]
    var footer: FooterState

    static let initial = MovieListViewState(phase: .loading, items: [], footer: .hidden)
}

@MainActor
protocol MovieListViewInput: AnyObject {
    func render(_ state: MovieListViewState)
}

@MainActor
protocol MovieListViewOutput: AnyObject {
    func viewDidLoad()
    func didPullToRefresh()
    func didTapRetry()
    func willDisplayItem(at index: Int)
    func didSelectItem(at index: Int)
}

protocol MovieListInteractorInput: Sendable {
    func fetchMovies(genreID: Int, page: Int) async throws(AppError) -> Page<Movie>
}

@MainActor
protocol MovieListRouterInput: AnyObject {
    func showMovieDetail(movieID: Int, title: String)
}

