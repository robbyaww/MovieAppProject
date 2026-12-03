//
//  ReviewListPresenter.swift
//  MovieAppProject
//
//  Created by Robby Awalul on 03/12/26.
//

import Foundation

@MainActor
final class ReviewListPresenter {
    weak var view: (any ReviewListViewInput)?

    private let movieID: Int
    private let movieTitle: String
    private let interactor: any ReviewListInteractorInput
    private let router: any ReviewListRouterInput
    private let imageURLBuilder: ImageURLBuilder

    private var paginator = Paginator<Review>()
    private var expandedIDs: Set<String> = []
    private var lastError: AppError?
    private var isRefreshing = false
    private var generation = 0
    private(set) var loadTask: Task<Void, Never>?

    private static let prefetchDistance = 6

    init(
        movieID: Int,
        movieTitle: String,
        interactor: any ReviewListInteractorInput,
        router: any ReviewListRouterInput,
        imageURLBuilder: ImageURLBuilder
    ) {
        self.movieID = movieID
        self.movieTitle = movieTitle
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
        let movieID = self.movieID
        loadTask = Task { [weak self, interactor] in
            do {
                let result = try await interactor.fetchReviews(movieID: movieID, page: page)
                self?.didLoad(result, replacingItems: replacingItems, generation: generation)
            } catch {
                self?.didFail(AppError(error), generation: generation)
            }
        }
    }

    private func didLoad(_ page: Page<Review>, replacingItems: Bool, generation: Int) {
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

    private func makeState() -> ReviewListViewState {
        let items = paginator.items.map(makeCellViewModel)

        guard !items.isEmpty else {
            if let lastError {
                let phase = ListPhase.error(
                    message: lastError.userMessage, canRetry: lastError.isRetryable
                )
                return ReviewListViewState(phase: phase, items: [], footer: .hidden)
            }
            if paginator.hasMore {
                return .initial
            }
            let message = String(localized: "No reviews yet for \(movieTitle).")
            return ReviewListViewState(phase: .empty(message: message), items: [], footer: .hidden)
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
        return ReviewListViewState(phase: .content, items: items, footer: footer)
    }

    private func makeCellViewModel(_ review: Review) -> ReviewCellViewModel {
        let author = review.authorName ?? String(localized: "Anonymous")
        return ReviewCellViewModel(
            id: review.id,
            author: author,
            initials: Self.initials(of: author),
            avatarURL: imageURLBuilder.url(path: review.avatarPath, size: .avatar),
            rating: review.rating.map { "★ \(String(format: "%.0f", $0))/10" },
            date: DisplayFormatter.shortDate(review.createdAt),
            content: review.content,
            isExpanded: expandedIDs.contains(review.id),
            canOpenOnTMDB: review.url != nil
        )
    }

    static func initials(of name: String) -> String {
        let letters = name.split(separator: " ").prefix(2).compactMap(\.first)
        return letters.isEmpty ? "?" : String(letters).uppercased()
    }
}

// MARK: - ReviewListViewOutput

extension ReviewListPresenter: ReviewListViewOutput {
    func viewDidLoad() { loadNextPage() }
    func didPullToRefresh() { refresh() }
    func didTapRetry() { loadNextPage() }

    func willDisplayItem(at index: Int) {
        guard lastError == nil, index >= paginator.items.count - Self.prefetchDistance else { return }
        loadNextPage()
    }

    func didToggleExpanded(reviewID: String) {
        if expandedIDs.remove(reviewID) == nil {
            expandedIDs.insert(reviewID)
        }
        render()
    }

    func didTapOpenOnTMDB(reviewID: String) {
        guard let url = paginator.items.first(where: { $0.id == reviewID })?.url else { return }
        router.open(url)
    }
}
