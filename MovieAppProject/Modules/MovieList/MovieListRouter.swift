//
//  MovieListRouter.swift
//  MovieAppProject
//
//  Created by Robby Awalul on 03/12/26.
//

import UIKit

@MainActor
final class MovieListRouter: MovieListRouterInput {
    weak var viewController: UIViewController?
    private let dependencies: AppDependencies

    init(dependencies: AppDependencies) {
        self.dependencies = dependencies
    }

    func showMovieDetail(movieID: Int, title: String) {
        let detail = MovieDetailBuilder.build(movieID: movieID, title: title, dependencies: dependencies)
        viewController?.navigationController?.pushViewController(detail, animated: true)
    }
}
