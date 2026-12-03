//
//  MovieDetailBuilder.swift
//  MovieAppProject
//
//  Created by Robby Awalul on 03/12/26.
//

import UIKit

@MainActor
enum MovieDetailBuilder {
    static func build(movieID: Int, title: String, dependencies: AppDependencies) -> UIViewController {
        let interactor = MovieDetailInteractor(repository: dependencies.repository)
        let router = MovieDetailRouter(dependencies: dependencies)
        let presenter = MovieDetailPresenter(
            movieID: movieID,
            interactor: interactor,
            router: router,
            imageURLBuilder: dependencies.imageURLBuilder
        )
        let viewController = MovieDetailViewController(presenter: presenter, title: title)

        presenter.view = viewController
        router.viewController = viewController
        return viewController
    }
}
