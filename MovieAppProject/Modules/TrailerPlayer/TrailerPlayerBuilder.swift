//
//  TrailerPlayerBuilder.swift
//  MovieAppProject
//
//  Created by Robby Awalul on 03/12/26.
//

import UIKit

@MainActor
enum TrailerPlayerBuilder {
    static func build(videoKey: String, title: String) -> UIViewController {
        let interactor = TrailerPlayerInteractor()
        let router = TrailerPlayerRouter()
        let presenter = TrailerPlayerPresenter(videoKey: videoKey, interactor: interactor, router: router)
        let viewController = TrailerPlayerViewController(presenter: presenter, title: title)

        presenter.view = viewController
        router.viewController = viewController

        let navigationController = UINavigationController(rootViewController: viewController)
        navigationController.modalPresentationStyle = .pageSheet
        return navigationController
    }
}
