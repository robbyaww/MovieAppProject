//
//  MovieDetailViewController.swift
//  MovieAppProject
//
//  Created by Robby Awalul on 03/12/26.
//

import SnapKit
import UIKit

final class MovieDetailViewController: UIViewController {
    private let presenter: any MovieDetailViewOutput
    private var state: MovieDetailViewState = .loading

    private let scrollView = UIScrollView()
    private let headerView = MovieDetailHeaderView()
    private let metadataLabel = UILabel.make(.subheadline, color: .secondaryLabel)
    private let genresLabel = UILabel.make(.subheadline, color: .secondaryLabel)
    private let overviewLabel = UILabel.make(.body)
    private let trailerCard = TrailerCardView()
    private let reviewsView = ReviewsPreviewView()

    init(presenter: any MovieDetailViewOutput, title: String) {
        self.presenter = presenter
        super.init(nibName: nil, bundle: nil)
        self.title = title
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        navigationItem.largeTitleDisplayMode = .never
        setUpLayout()

        scrollView.isHidden = true
        trailerCard.onTap = { [weak self] in self?.presenter.didTapTrailer() }
        reviewsView.onSeeAll = { [weak self] in self?.presenter.didTapSeeAllReviews() }
        presenter.viewDidLoad()
    }

    override func updateContentUnavailableConfiguration(using state: UIContentUnavailableConfigurationState) {
        switch self.state {
        case .loading:
            contentUnavailableConfiguration = StateConfiguration.loading()
        case .content:
            contentUnavailableConfiguration = nil
        case let .error(message, canRetry):
            var retry: (@MainActor () -> Void)?
            if canRetry {
                retry = { [weak self] in self?.presenter.didTapRetry() }
            }
            contentUnavailableConfiguration = StateConfiguration.error(message, retry: retry)
        }
    }

    private func setUpLayout() {
        let body = UIStackView(arrangedSubviews: [metadataLabel, genresLabel, overviewLabel, trailerCard, reviewsView])
        body.axis = .vertical
        body.spacing = Theme.Spacing.m
        body.setCustomSpacing(Theme.Spacing.l, after: overviewLabel)
        body.isLayoutMarginsRelativeArrangement = true
        body.directionalLayoutMargins = .init(
            top: 0, leading: Theme.Spacing.m, bottom: Theme.Spacing.l, trailing: Theme.Spacing.m
        )

        let contentStack = UIStackView(arrangedSubviews: [headerView, body])
        contentStack.axis = .vertical
        contentStack.spacing = Theme.Spacing.m

        view.addSubview(scrollView)
        scrollView.addSubview(contentStack)

        scrollView.snp.makeConstraints { $0.edges.equalToSuperview() }
        contentStack.snp.makeConstraints { make in
            make.edges.equalTo(scrollView.contentLayoutGuide)
            make.width.equalTo(scrollView.frameLayoutGuide) 
        }
    }

    private func apply(_ viewModel: MovieDetailViewModel) {
        headerView.configure(
            title: viewModel.title,
            tagline: viewModel.tagline,
            backdropURL: viewModel.backdropURL,
            posterURL: viewModel.posterURL
        )
        metadataLabel.text = viewModel.metadata
        metadataLabel.isHidden = viewModel.metadata.isEmpty
        genresLabel.text = viewModel.genres.joined(separator: " · ")
        genresLabel.isHidden = viewModel.genres.isEmpty
        overviewLabel.text = viewModel.overview
        trailerCard.configure(viewModel.trailer)
        reviewsView.configure(reviews: viewModel.reviews, seeAllTitle: viewModel.seeAllReviewsTitle)
    }
}

// MARK: - MovieDetailViewInput

extension MovieDetailViewController: MovieDetailViewInput {
    func render(_ state: MovieDetailViewState) {
        self.state = state
        if case .content(let viewModel) = state {
            apply(viewModel)
            scrollView.isHidden = false
        } else {
            scrollView.isHidden = true
        }
        setNeedsUpdateContentUnavailableConfiguration()
    }
}
