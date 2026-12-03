//
//  TrailerPlayerContract.swift
//  MovieAppProject
//
//  Created by Robby Awalul on 03/12/26.
//

import Foundation

enum TrailerPlayerViewState: Equatable {
    case playing(videoKey: String)
    case failed(message: String)
}

@MainActor
protocol TrailerPlayerViewInput: AnyObject {
    func render(_ state: TrailerPlayerViewState)
}

@MainActor
protocol TrailerPlayerViewOutput: AnyObject {
    func viewDidLoad()
    func playerDidFail()
    func didTapWatchOnYouTube()
    func didTapClose()
}

protocol TrailerPlayerInteractorInput: Sendable {
    func watchURL(videoKey: String) -> URL?
}

@MainActor
protocol TrailerPlayerRouterInput: AnyObject {
    func open(_ url: URL)
    func dismiss()
}

