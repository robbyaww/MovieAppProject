//
//  TrailerPlayerRouter.swift
//  MovieAppProject
//
//  Created by Robby Awalul on 03/12/26.
//

import UIKit

@MainActor
final class TrailerPlayerRouter: TrailerPlayerRouterInput {
    weak var viewController: UIViewController?

    func open(_ url: URL) {
        UIApplication.shared.open(url)
    }

    func dismiss() {
        viewController?.dismiss(animated: true)
    }
}
