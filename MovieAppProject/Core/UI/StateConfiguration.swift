//
//  StateConfiguration.swift
//  MovieAppProject
//
//  Created by Robby Awalul on 02/12/26.
//

import UIKit

@MainActor
enum StateConfiguration {
    static func loading() -> UIContentUnavailableConfiguration {
        .loading()
    }

    static func empty(_ message: String, systemImage: String = "film") -> UIContentUnavailableConfiguration {
        var configuration = UIContentUnavailableConfiguration.empty()
        configuration.image = UIImage(systemName: systemImage)
        configuration.text = message
        return configuration
    }

    /// Pass `retry: nil` for errors that retrying can't fix (404, missing token).
    static func error(_ message: String, retry: (@MainActor () -> Void)?) -> UIContentUnavailableConfiguration {
        var configuration = UIContentUnavailableConfiguration.empty()
        configuration.image = UIImage(systemName: "exclamationmark.triangle")
        configuration.text = String(localized: "Something went wrong")
        configuration.secondaryText = message
        if let retry {
            var button = UIButton.Configuration.borderedProminent()
            button.title = String(localized: "Retry")
            configuration.button = button
            configuration.buttonProperties.primaryAction = UIAction { _ in retry() }
        }
        return configuration
    }
}

