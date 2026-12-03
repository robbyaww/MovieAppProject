//
//  ReviewListRouter.swift
//  MovieAppProject
//
//  Created by Robby Awalul on 03/12/26.
//

import UIKit

@MainActor
final class ReviewListRouter: ReviewListRouterInput {
    weak var viewController: UIViewController?

    func open(_ url: URL) {
        UIApplication.shared.open(url)
    }
}
