//
//  GenreListBuilder.swift
//  MovieAppProject
//
//  Created by Robby Awalul on 02/12/26.
//

import UIKit

@MainActor
enum GenreListBuilder {
    static func build(dependencies: AppDependencies) -> UIViewController {
        let interactor = GenreListInteractor(repository: dependencies.repository)
        let router = GenreListRouter(dependencies: dependencies)
        let presenter = GenreListPresenter(interactor: interactor, router: router)
        let viewController = GenreListViewController(presenter: presenter)

        presenter.view = viewController
        router.viewController = viewController
        return viewController
    }
}
