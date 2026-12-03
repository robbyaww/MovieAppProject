//
//  TrailerPlayerViewController.swift
//  MovieAppProject
//
//  Created by Robby Awalul on 03/12/26.
//

import Combine
import SnapKit
import UIKit
import YouTubePlayerKit

final class TrailerPlayerViewController: UIViewController {
    private let presenter: any TrailerPlayerViewOutput
    private let playerContainer = UIView()
    private let fallbackStack = UIStackView()
    private let fallbackLabel = UILabel.make(.body, color: .secondaryLabel)
    private var stateTask: Task<Void, Never>?

    init(presenter: any TrailerPlayerViewOutput, title: String) {
        self.presenter = presenter
        super.init(nibName: nil, bundle: nil)
        self.title = title
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    isolated deinit {
        stateTask?.cancel()
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            systemItem: .close,
            primaryAction: UIAction { [weak self] _ in self?.presenter.didTapClose() }
        )
        setUpLayout()
        presenter.viewDidLoad()
    }

    private func setUpLayout() {
        var watchButton = UIButton.Configuration.borderedProminent()
        watchButton.title = String(localized: "Watch on YouTube")
        watchButton.image = UIImage(systemName: "arrow.up.right.square")
        watchButton.imagePadding = Theme.Spacing.s
        let button = UIButton(
            configuration: watchButton,
            primaryAction: UIAction { [weak self] _ in self?.presenter.didTapWatchOnYouTube() }
        )

        fallbackLabel.textAlignment = .center
        fallbackStack.addArrangedSubview(fallbackLabel)
        fallbackStack.addArrangedSubview(button)
        fallbackStack.axis = .vertical
        fallbackStack.alignment = .center
        fallbackStack.spacing = Theme.Spacing.m
        fallbackStack.isHidden = true

        view.addSubview(playerContainer)
        view.addSubview(fallbackStack)
        playerContainer.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview()
            make.centerY.equalTo(view.safeAreaLayoutGuide)
            make.height.equalTo(playerContainer.snp.width).multipliedBy(9.0 / 16.0)
        }
        fallbackStack.snp.makeConstraints { make in
            make.centerY.equalTo(view.safeAreaLayoutGuide)
            make.leading.trailing.equalToSuperview().inset(Theme.Spacing.l)
        }
    }

    private func showPlayer(videoKey: String) {
        let player = YouTubePlayer(
            source: .video(id: videoKey),
            parameters: .init(autoPlay: true, showControls: true)
        )
        let playerViewController = YouTubePlayerViewController(player: player)

        addChild(playerViewController)
        playerContainer.addSubview(playerViewController.view)
        playerViewController.view.snp.makeConstraints { $0.edges.equalToSuperview() }
        playerViewController.didMove(toParent: self)

        stateTask = Task { [weak self] in
            for await state in player.statePublisher.values {
                if case .error = state {
                    self?.presenter.playerDidFail()
                }
            }
        }
    }
}

// MARK: - TrailerPlayerViewInput

extension TrailerPlayerViewController: TrailerPlayerViewInput {
    func render(_ state: TrailerPlayerViewState) {
        switch state {
        case .playing(let videoKey):
            fallbackStack.isHidden = true
            playerContainer.isHidden = false
            showPlayer(videoKey: videoKey)
        case .failed(let message):
            stateTask?.cancel()
            playerContainer.isHidden = true
            fallbackLabel.text = message
            fallbackStack.isHidden = false
        }
    }
}
