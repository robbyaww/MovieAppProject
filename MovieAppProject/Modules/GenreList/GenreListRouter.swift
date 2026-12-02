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
        let movieList = MovieListBuilder.build(genre: genre, dependencies: dependencies)
        viewController?.navigationController?.pushViewController(movieList, animated: true)
    }
}

