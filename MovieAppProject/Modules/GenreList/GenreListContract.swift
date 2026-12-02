//
//  GenreListContract.swift
//  MovieAppProject
//
//  Created by Robby Awalul on 02/12/26.
//

import Foundation

// MARK: - View models & state

struct GenreCellViewModel: Hashable, Sendable {
    let id: Int
    let name: String
}

enum GenreListViewState: Equatable {
    case loading
    case content([GenreCellViewModel])
    case empty(message: String)
    case error(message: String, canRetry: Bool)
}

// MARK: - View

@MainActor
protocol GenreListViewInput: AnyObject {
    func render(_ state: GenreListViewState)
}

@MainActor
protocol GenreListViewOutput: AnyObject {
    func viewDidLoad()
    func didTapRetry()
    func didSelectItem(at index: Int)
}

// MARK: - Interactor

protocol GenreListInteractorInput: Sendable {
    func fetchGenres() async throws(AppError) -> [Genre]
}

// MARK: - Router

@MainActor
protocol GenreListRouterInput: AnyObject {
    func showMovies(for genre: Genre)
}

