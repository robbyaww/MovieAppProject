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

    func showReviews(movieID: Int, title: String) {
        pushPlaceholder(title: String(localized: "Reviews"))
    }

    func showTrailer(videoKey: String, title: String) {
        pushPlaceholder(title: title)
    }

    private func pushPlaceholder(title: String) {
        let placeholder = UIViewController()
        placeholder.view.backgroundColor = .systemBackground
        placeholder.title = title
        placeholder.navigationItem.largeTitleDisplayMode = .never
        viewController?.navigationController?.pushViewController(placeholder, animated: true)
    }
}
