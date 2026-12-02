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

    func showMovieDetail(movieID: Int, title: String) {
        let placeholder = UIViewController()
        placeholder.view.backgroundColor = .systemBackground
        placeholder.title = title
        placeholder.navigationItem.largeTitleDisplayMode = .never
        viewController?.navigationController?.pushViewController(placeholder, animated: true)
    }
}
