//
//  ReviewListViewController.swift
//  MovieAppProject
//
//  Created by Robby Awalul on 03/12/26.
//

import SnapKit
import UIKit

final class ReviewListViewController: UIViewController {
    private enum Section { case main }

    private let presenter: any ReviewListViewOutput
    private var state = ReviewListViewState.initial
    private var footerState: FooterState = .hidden
    private var itemsByID: [String: ReviewCellViewModel] = [:]

    private lazy var collectionView = UICollectionView(frame: .zero, collectionViewLayout: Self.makeLayout())
    private lazy var dataSource = makeDataSource()

    init(presenter: any ReviewListViewOutput) {
        self.presenter = presenter
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        navigationItem.largeTitleDisplayMode = .never

        collectionView.backgroundColor = .clear
        collectionView.allowsSelection = false
        collectionView.delegate = self
        view.addSubview(collectionView)
        collectionView.snp.makeConstraints { $0.edges.equalToSuperview() }

        let refreshControl = UIRefreshControl()
        refreshControl.addAction(
            UIAction { [weak self] _ in self?.presenter.didPullToRefresh() },
            for: .valueChanged
        )
        collectionView.refreshControl = refreshControl

        presenter.viewDidLoad()
    }

    override func updateContentUnavailableConfiguration(using state: UIContentUnavailableConfigurationState) {
        switch self.state.phase {
        case .loading:
            contentUnavailableConfiguration = StateConfiguration.loading()
        case .content:
            contentUnavailableConfiguration = nil
        case .empty(let message):
            contentUnavailableConfiguration = StateConfiguration.empty(message, systemImage: "text.bubble")
        case let .error(message, canRetry):
            var retry: (@MainActor () -> Void)?
            if canRetry {
                retry = { [weak self] in self?.presenter.didTapRetry() }
            }
            contentUnavailableConfiguration = StateConfiguration.error(message, retry: retry)
        }
    }

    // MARK: - Layout & Data Source

    private static func makeLayout() -> UICollectionViewLayout {
        var configuration = UICollectionLayoutListConfiguration(appearance: .plain)
        configuration.showsSeparators = true
        configuration.footerMode = .supplementary   // kind = elementKindSectionFooter, same as ListFooterView
        return UICollectionViewCompositionalLayout.list(using: configuration)
    }

    private func makeDataSource() -> UICollectionViewDiffableDataSource<Section, String> {
        let registration = UICollectionView.CellRegistration<ReviewCell, String> { [weak self] cell, _, id in
            guard let self, let item = self.itemsByID[id] else { return }
            cell.configure(with: item)
            cell.onToggle = { [weak self] in self?.presenter.didToggleExpanded(reviewID: id) }
            cell.onOpen = { [weak self] in self?.presenter.didTapOpenOnTMDB(reviewID: id) }
        }
        let footerRegistration = UICollectionView.SupplementaryRegistration<ListFooterView>(
            elementKind: ListFooterView.elementKind
        ) { [weak self] footer, _, _ in
            guard let self else { return }
            footer.configure(self.footerState)
            footer.onRetry = { [weak self] in self?.presenter.didTapRetry() }
        }

        let dataSource = UICollectionViewDiffableDataSource<Section, String>(
            collectionView: collectionView
        ) { collectionView, indexPath, id in
            collectionView.dequeueConfiguredReusableCell(using: registration, for: indexPath, item: id)
        }
        dataSource.supplementaryViewProvider = { collectionView, _, indexPath in
            collectionView.dequeueConfiguredReusableSupplementary(using: footerRegistration, for: indexPath)
        }
        return dataSource
    }
}

// MARK: - ReviewListViewInput

extension ReviewListViewController: ReviewListViewInput {
    func render(_ state: ReviewListViewState) {
        let previous = itemsByID
        self.state = state
        itemsByID = Dictionary(uniqueKeysWithValues: state.items.map { ($0.id, $0) })
        collectionView.refreshControl?.endRefreshing()

        var snapshot = NSDiffableDataSourceSnapshot<Section, String>()
        snapshot.appendSections([.main])
        snapshot.appendItems(state.items.map(\.id))

        // Same id, different content (e.g. expanded) → update the existing cell in place.
        let changedIDs = state.items
            .filter { previous[$0.id] != nil && previous[$0.id] != $0 }
            .map(\.id)
        snapshot.reconfigureItems(changedIDs)
        dataSource.apply(snapshot, animatingDifferences: !changedIDs.isEmpty)

        footerState = state.footer
        let visibleFooters = collectionView.visibleSupplementaryViews(ofKind: ListFooterView.elementKind)
        (visibleFooters.first as? ListFooterView)?.configure(state.footer)
        setNeedsUpdateContentUnavailableConfiguration()
    }
}

// MARK: - UICollectionViewDelegate

extension ReviewListViewController: UICollectionViewDelegate {
    func collectionView(
        _ collectionView: UICollectionView,
        willDisplay cell: UICollectionViewCell,
        forItemAt indexPath: IndexPath
    ) {
        presenter.willDisplayItem(at: indexPath.item)
    }
}
