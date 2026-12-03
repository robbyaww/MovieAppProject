//
//  MovieListViewController.swift
//  MovieAppProject
//
//  Created by Robby Awalul on 02/12/26.
//

import SnapKit
import UIKit

final class MovieListViewController: UIViewController {
    private enum Section { case main }

    private let presenter: MovieListViewOutput
    private var state = MovieListViewState.initial
    private var footerState: FooterState = .hidden

    private lazy var collectionView = UICollectionView(frame: .zero, collectionViewLayout: Self.makeLayout())
    private lazy var dataSource = makeDataSource()

    init(presenter: MovieListViewOutput) {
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
            contentUnavailableConfiguration = UIContentUnavailableConfiguration.loading()

        case .content:
            contentUnavailableConfiguration = nil

        case .empty(let message):
            var config = UIContentUnavailableConfiguration.empty()
            config.image = UIImage(systemName: "film")
            config.text = "No Movies"
            config.secondaryText = message
            contentUnavailableConfiguration = config

        case .error(let message, let canRetry):
            var config = UIContentUnavailableConfiguration.empty()
            config.image = UIImage(systemName: "exclamationmark.triangle")
            config.text = "Something Went Wrong"
            config.secondaryText = message
            if canRetry {
                var button = UIButton.Configuration.borderedProminent()
                button.title = "Retry"
                config.button = button
                config.buttonProperties.primaryAction = UIAction { [weak self] _ in
                    self?.presenter.didTapRetry()
                }
            }
            contentUnavailableConfiguration = config
        }
    }

    // MARK: - Layout & Data Source

    private static func makeLayout() -> UICollectionViewLayout {
        let footerKind = ListFooterView.elementKind
        let columns = 2
        let interItemSpacing: CGFloat = 12
        let sectionInsets = NSDirectionalEdgeInsets(top: 8, leading: 16, bottom: 16, trailing: 16)

        return UICollectionViewCompositionalLayout { _, environment in
            let availableWidth = environment.container.effectiveContentSize.width
                - sectionInsets.leading - sectionInsets.trailing
                - interItemSpacing * CGFloat(columns - 1)
            let itemWidth = floor(availableWidth / CGFloat(columns))

            let item = NSCollectionLayoutItem(
                layoutSize: .init(widthDimension: .absolute(itemWidth), heightDimension: .estimated(320))
            )
            let group = NSCollectionLayoutGroup.horizontal(
                layoutSize: .init(widthDimension: .fractionalWidth(1), heightDimension: .estimated(320)),
                repeatingSubitem: item,
                count: columns
            )
            group.interItemSpacing = .fixed(interItemSpacing)

            let section = NSCollectionLayoutSection(group: group)
            section.interGroupSpacing = 16
            section.contentInsets = sectionInsets
            section.boundarySupplementaryItems = [
                NSCollectionLayoutBoundarySupplementaryItem(
                    layoutSize: .init(widthDimension: .fractionalWidth(1), heightDimension: .absolute(72)),
                    elementKind: footerKind,
                    alignment: .bottom
                ),
            ]
            return section
        }
    }

    private func makeDataSource() -> UICollectionViewDiffableDataSource<Section, MovieCellViewModel> {
        let cellRegistration = UICollectionView.CellRegistration<MoviePosterCell, MovieCellViewModel> { cell, _, item in
            cell.configure(with: item)
        }
        let footerRegistration = UICollectionView.SupplementaryRegistration<ListFooterView>(
            elementKind: ListFooterView.elementKind
        ) { [weak self] footer, _, _ in
            guard let self else { return }
            footer.configure(self.footerState)
            footer.onRetry = { [weak self] in self?.presenter.didTapRetry() }
        }

        let dataSource = UICollectionViewDiffableDataSource<Section, MovieCellViewModel>(
            collectionView: collectionView
        ) { collectionView, indexPath, item in
            collectionView.dequeueConfiguredReusableCell(using: cellRegistration, for: indexPath, item: item)
        }
        dataSource.supplementaryViewProvider = { collectionView, _, indexPath in
            collectionView.dequeueConfiguredReusableSupplementary(using: footerRegistration, for: indexPath)
        }
        return dataSource
    }
}

// MARK: - MovieListViewInput

extension MovieListViewController: MovieListViewInput {
    func render(_ state: MovieListViewState) {
        self.state = state
        collectionView.refreshControl?.endRefreshing()

        var snapshot = NSDiffableDataSourceSnapshot<Section, MovieCellViewModel>()
        snapshot.appendSections([.main])
        snapshot.appendItems(state.items)
        
        dataSource.apply(snapshot, animatingDifferences: false)

        footerState = state.footer
        let visibleFooters = collectionView.visibleSupplementaryViews(ofKind: ListFooterView.elementKind)
        (visibleFooters.first as? ListFooterView)?.configure(state.footer)

        setNeedsUpdateContentUnavailableConfiguration()
    }
}

// MARK: - UICollectionViewDelegate

extension MovieListViewController: UICollectionViewDelegate {
    func collectionView(
        _ collectionView: UICollectionView,
        willDisplay cell: UICollectionViewCell,
        forItemAt indexPath: IndexPath
    ) {
        presenter.willDisplayItem(at: indexPath.item)
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        collectionView.deselectItem(at: indexPath, animated: true)
        presenter.didSelectItem(at: indexPath.item)
    }
}


