//
//  MovieListPresenter.swift
//  MovieAppProject
//
//  Created by Robby Awalul on 02/12/26.
//

import Foundation

@MainActor
final class MovieListPresenter {
    weak var view: (any MovieListViewInput)?

    private let genre: Genre
    private let interactor: any MovieListInteractorInput
    private let router: any MovieListRouterInput
    private let imageURLBuilder: ImageURLBuilder

    private var paginator = Paginator<Movie>()
    private var lastError: AppError?
    private var isRefreshing = false
    private var generation = 0
    private(set) var loadTask: Task<Void, Never>?

    private static let prefetchDistance = 6

    init(
        genre: Genre,
        interactor: any MovieListInteractorInput,
        router: any MovieListRouterInput,
        imageURLBuilder: ImageURLBuilder
    ) {
        self.genre = genre
        self.interactor = interactor
        self.router = router
        self.imageURLBuilder = imageURLBuilder
    }

    isolated deinit {
        loadTask?.cancel()
    }

    // MARK: - Loading

    private func loadNextPage() {
        guard !isRefreshing, let page = paginator.beginLoading() else { return }
        lastError = nil
        render()
        fetch(page: page, replacingItems: false)
    }

    private func refresh() {
        loadTask?.cancel()
        generation += 1
        isRefreshing = true
        lastError = nil
        fetch(page: 1, replacingItems: true)
    }

    private func fetch(page: Int, replacingItems: Bool) {
        let generation = self.generation
        let genreID = genre.id
        loadTask = Task { [weak self, interactor] in
            do {
                let result = try await interactor.fetchMovies(genreID: genreID, page: page)
                self?.didLoad(result, replacingItems: replacingItems, generation: generation)
            } catch {
                self?.didFail(AppError(error), generation: generation)
            }
        }
    }

    private func didLoad(_ page: Page<Movie>, replacingItems: Bool, generation: Int) {
        guard generation == self.generation else { return }
        if replacingItems { paginator = Paginator() }
        paginator.finishLoading(page)
        isRefreshing = false
        render()
    }

    private func didFail(_ error: AppError, generation: Int) {
        guard generation == self.generation else { return }
        isRefreshing = false
        switch error {
        case .cancelled:
            paginator.failLoading()
        default:
            paginator.failLoading()
            lastError = error
        }
        render()
    }

    // MARK: - State

    private func render() {
        view?.render(makeState())
    }

    private func makeState() -> MovieListViewState {
        let items = paginator.items.map(makeCellViewModel)

        guard !items.isEmpty else {
            if let lastError {
                let phase = MovieListViewState.Phase.error(
                    message: lastError.userMessage, canRetry: lastError.isRetryable
                )
                return MovieListViewState(phase: phase, items: [], footer: .hidden)
            }
            if paginator.hasMore {
                return .initial
            }
            let message = String(localized: "No movies found in \(genre.name).")
            return MovieListViewState(phase: .empty(message: message), items: [], footer: .hidden)
        }

        let footer: FooterState
        if paginator.isLoading {
            footer = .loading
        } else if let lastError {
            footer = .error(message: lastError.userMessage)
        } else if paginator.hasMore {
            footer = .hidden
        } else {
            footer = .end
        }
        return MovieListViewState(phase: .content, items: items, footer: footer)
    }

    private func makeCellViewModel(_ movie: Movie) -> MovieCellViewModel {
        let year = DisplayFormatter.year(movie.releaseDate)
        let rating = DisplayFormatter.rating(average: movie.voteAverage, votes: movie.voteCount)
        return MovieCellViewModel(
            id: movie.id,
            title: movie.title,
            year: year,
            rating: rating,
            posterURL: imageURLBuilder.url(path: movie.posterPath, size: .poster),
            accessibilityLabel: "\(movie.title), \(year), \(rating)"
        )
    }
}

// MARK: - MovieListViewOutput

extension MovieListPresenter: MovieListViewOutput {
    func viewDidLoad() { loadNextPage() }
    func didPullToRefresh() { refresh() }
    func didTapRetry() { loadNextPage() }

    func willDisplayItem(at index: Int) {
        guard lastError == nil, index >= paginator.items.count - Self.prefetchDistance else { return }
        loadNextPage()
    }

    func didSelectItem(at index: Int) {
        guard paginator.items.indices.contains(index) else { return }
        let movie = paginator.items[index]
        router.showMovieDetail(movieID: movie.id, title: movie.title)
    }
}

