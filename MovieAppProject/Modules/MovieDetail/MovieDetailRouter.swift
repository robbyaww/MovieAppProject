//
//  MovieDetailRouter.swift
//  MovieAppProject
//
//  Created by Robby Awalul on 03/12/26.
//

import UIKit

@MainActor
final class MovieDetailRouter: MovieDetailRouterInput {
    weak var viewController: UIViewController?
    private let dependencies: AppDependencies

    init(dependencies: AppDependencies) {
        self.dependencies = dependencies
    }

    func showReviews(movieID: Int, title: String) {
        let reviews = ReviewListBuilder.build(movieID: movieID, movieTitle: title, dependencies: dependencies)
        viewController?.navigationController?.pushViewController(reviews, animated: true)
    }

    func showTrailer(videoKey: String, title: String) {
        viewController?.present(TrailerPlayerBuilder.build(videoKey: videoKey, title: title), animated: true)
    }
}
