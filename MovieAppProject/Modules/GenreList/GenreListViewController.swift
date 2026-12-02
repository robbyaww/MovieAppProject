//
//  GenreListViewController.swift
//  MovieAppProject
//
//  Created by Robby Awalul on 02/12/26.
//

import SnapKit
import UIKit

final class GenreListViewController: UIViewController {
    private let presenter: any GenreListViewOutput
    private var state: GenreListViewState = .loading
    private lazy var collectionView = UICollectionView(
        frame: .zero,
        collectionViewLayout: UICollectionViewCompositionalLayout.list(using: .init(appearance: .insetGrouped))
    )
    private lazy var dataSource = makeDataSource()

    init(presenter: any GenreListViewOutput) {
        self.presenter = presenter
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = String(localized: "Genres")
        collectionView.delegate = self
        view.addSubview(collectionView)
        collectionView.snp.makeConstraints { $0.edges.equalToSuperview() }
        presenter.viewDidLoad()
    }

    override func updateContentUnavailableConfiguration(using state: UIContentUnavailableConfigurationState) {
        switch self.state {
        case .loading:
            contentUnavailableConfiguration = StateConfiguration.loading()
        case .content:
            contentUnavailableConfiguration = nil
        case .empty(let message):
            contentUnavailableConfiguration = StateConfiguration.empty(message)
        case let .error(message, canRetry):
            var retry: (@MainActor () -> Void)?
            if canRetry {
                retry = { [weak self] in self?.presenter.didTapRetry() }
            }
            contentUnavailableConfiguration = StateConfiguration.error(message, retry: retry)
        }
    }

    private func makeDataSource() -> UICollectionViewDiffableDataSource<Int, GenreCellViewModel> {
        let registration = UICollectionView.CellRegistration<UICollectionViewListCell, GenreCellViewModel> { cell, _, item in
            var content = cell.defaultContentConfiguration()
            content.text = item.name
            cell.contentConfiguration = content
            cell.accessories = [.disclosureIndicator()]
        }
        return UICollectionViewDiffableDataSource(collectionView: collectionView) { collectionView, indexPath, item in
            collectionView.dequeueConfiguredReusableCell(using: registration, for: indexPath, item: item)
        }
    }
}

// MARK: - GenreListViewInput

extension GenreListViewController: GenreListViewInput {
    func render(_ state: GenreListViewState) {
        self.state = state
        var snapshot = NSDiffableDataSourceSnapshot<Int, GenreCellViewModel>()
        snapshot.appendSections([0])
        if case .content(let items) = state { snapshot.appendItems(items) }
        dataSource.apply(snapshot)
        setNeedsUpdateContentUnavailableConfiguration()
    }
}

// MARK: - UICollectionViewDelegate

extension GenreListViewController: UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        collectionView.deselectItem(at: indexPath, animated: true)
        presenter.didSelectItem(at: indexPath.item)
    }
}
