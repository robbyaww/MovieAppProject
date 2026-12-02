//
//  GenreListRouter.swift
//  MovieAppProject
//
//  Created by Robby Awalul on 02/12/26.
//

import UIKit

@MainActor
final class GenreListRouter: GenreListRouterInput {
    weak var viewController: UIViewController?
    private let dependencies: AppDependencies

    init(dependencies: AppDependencies) {
        self.dependencies = dependencies
    }

    func showMovies(for genre: Genre) {
        let placeholder = UIViewController()
        placeholder.view.backgroundColor = .systemBackground
        placeholder.title = genre.name
        viewController?.navigationController?.pushViewController(placeholder, animated: true)
    }
}

