//
//  ReviewListBuilder.swift
//  MovieAppProject
//
//  Created by Robby Awalul on 03/12/26.
//

import UIKit

@MainActor
enum ReviewListBuilder {
    static func build(movieID: Int, movieTitle: String, dependencies: AppDependencies) -> UIViewController {
        let interactor = ReviewListInteractor(repository: dependencies.repository)
        let router = ReviewListRouter()
        let presenter = ReviewListPresenter(
            movieID: movieID,
            movieTitle: movieTitle,
            interactor: interactor,
            router: router,
            imageURLBuilder: dependencies.imageURLBuilder
        )
        let viewController = ReviewListViewController(presenter: presenter)
        viewController.title = String(localized: "Reviews")
        viewController.navigationItem.prompt = movieTitle

        presenter.view = viewController
        router.viewController = viewController
        return viewController
    }
}
