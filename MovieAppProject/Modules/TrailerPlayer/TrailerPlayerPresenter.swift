//
//  TrailerPlayerPresenter.swift
//  MovieAppProject
//
//  Created by Robby Awalul on 03/12/26.
//

import Foundation

@MainActor
final class TrailerPlayerPresenter {
    weak var view: (any TrailerPlayerViewInput)?

    private let videoKey: String
    private let interactor: any TrailerPlayerInteractorInput
    private let router: any TrailerPlayerRouterInput

    init(videoKey: String, interactor: any TrailerPlayerInteractorInput, router: any TrailerPlayerRouterInput) {
        self.videoKey = videoKey
        self.interactor = interactor
        self.router = router
    }
}

extension TrailerPlayerPresenter: TrailerPlayerViewOutput {
    func viewDidLoad() {
        view?.render(.playing(videoKey: videoKey))
    }

    func playerDidFail() {
        view?.render(.failed(message: String(localized: "This trailer can't be played here.")))
    }

    func didTapWatchOnYouTube() {
        guard let url = interactor.watchURL(videoKey: videoKey) else { return }
        router.open(url)
    }

    func didTapClose() {
        router.dismiss()
    }
}
