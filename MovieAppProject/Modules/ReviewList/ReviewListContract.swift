//
//  ReviewListContract.swift
//  MovieAppProject
//
//  Created by Robby Awalul on 03/12/26.
//

import Foundation

struct ReviewCellViewModel: Equatable, Sendable {
    let id: String
    let author: String
    let initials: String
    let avatarURL: URL?
    let rating: String?
    let date: String?
    let content: String
    let isExpanded: Bool
    let canOpenOnTMDB: Bool
}

struct ReviewListViewState: Equatable {
    var phase: ListPhase
    var items: [ReviewCellViewModel]
    var footer: FooterState

    static let initial = ReviewListViewState(phase: .loading, items: [], footer: .hidden)
}

@MainActor
protocol ReviewListViewInput: AnyObject {
    func render(_ state: ReviewListViewState)
}

@MainActor
protocol ReviewListViewOutput: AnyObject {
    func viewDidLoad()
    func didPullToRefresh()
    func didTapRetry()
    func willDisplayItem(at index: Int)
    func didToggleExpanded(reviewID: String)
    func didTapOpenOnTMDB(reviewID: String)
}

protocol ReviewListInteractorInput: Sendable {
    func fetchReviews(movieID: Int, page: Int) async throws(AppError) -> Page<Review>
}

@MainActor
protocol ReviewListRouterInput: AnyObject {
    func open(_ url: URL)
}
