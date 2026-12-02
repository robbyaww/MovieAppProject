//
//  GenreListPresenter.swift
//  MovieAppProject
//
//  Created by Robby Awalul on 02/12/26.
//

import Foundation

@MainActor
final class GenreListPresenter {
    weak var view: (any GenreListViewInput)?

    private let interactor: any GenreListInteractorInput
    private let router: any GenreListRouterInput
    private var genres: [Genre] = []
    private(set) var loadTask: Task<Void, Never>?

    init(interactor: any GenreListInteractorInput, router: any GenreListRouterInput) {
        self.interactor = interactor
        self.router = router
    }

    private func load() {
        view?.render(.loading)
        loadTask = Task { [weak self, interactor] in
            do {
                let genres = try await interactor.fetchGenres()
                self?.show(genres)
            } catch {
                self?.show(AppError(error))
            }
        }
    }

    private func show(_ genres: [Genre]) {
        self.genres = genres
        if genres.isEmpty {
            view?.render(.empty(message: String(localized: "No genres available.")))
        } else {
            view?.render(.content(genres.map { GenreCellViewModel(id: $0.id, name: $0.name) }))
        }
    }

    private func show(_ error: AppError) {
        guard error != .cancelled else { return }
        view?.render(.error(message: error.userMessage, canRetry: error.isRetryable))
    }
}

// MARK: - GenreListViewOutput

extension GenreListPresenter: GenreListViewOutput {
    func viewDidLoad() { load() }
    func didTapRetry() { load() }

    func didSelectItem(at index: Int) {
        guard genres.indices.contains(index) else { return }
        router.showMovies(for: genres[index])
    }
}

