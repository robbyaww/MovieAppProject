//
//  MovieListBuilder.swift
//  MovieAppProject
//
//  Created by Robby Awalul on 03/12/26.
//

import UIKit

@MainActor
enum MovieListBuilder {
    static func build(genre: Genre, dependencies: AppDependencies) -> UIViewController {
        let interactor = MovieListInteractor(repository: dependencies.repository)
        let router = MovieListRouter(dependencies: dependencies)
        let presenter = MovieListPresenter(
            genre: genre,
            interactor: interactor,
            router: router,
            imageURLBuilder: dependencies.imageURLBuilder
        )
        let viewController = MovieListViewController(presenter: presenter)
        viewController.title = genre.name

        presenter.view = viewController
        router.viewController = viewController
        return viewController
    }
}
