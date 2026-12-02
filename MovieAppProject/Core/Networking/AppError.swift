//
//  AppError.swift
//  MovieAppProject
//
//  Created by Robby Awalul on 02/12/26.
//

import Foundation

enum AppError: Error, Equatable, Sendable {
    case offline
    case unauthorized
    case notFound
    case server
    case decoding
    case cancelled
    case missingToken
    case unknown

    var userMessage: String {
        switch self {
        case .offline:
            String(localized: "Connection problem. Check your internet and try again.")
        case .unauthorized:
            String(localized: "Couldn't authenticate with TMDB. Check the API token in Config/Secrets.xcconfig.")
        case .notFound:
            String(localized: "This content is no longer available.")
        case .server:
            String(localized: "TMDB is temporarily unavailable. Please try again later.")
        case .missingToken:
            String(localized: "TMDB token missing. See README → Setup.")
        case .decoding, .cancelled, .unknown:
            String(localized: "Something went wrong. Please try again.")
        }
    }

    var isRetryable: Bool {
        switch self {
        case .notFound, .missingToken, .cancelled: false
        default: true
        }
    }
}

extension AppError {
    init(_ error: any Error) {
        switch error {
        case let appError as AppError:
            self = appError
        case is CancellationError:
            self = .cancelled
        case is DecodingError:
            self = .decoding
        case let urlError as URLError:
            switch urlError.code {
            case .notConnectedToInternet, .networkConnectionLost, .dataNotAllowed, .timedOut:
                self = .offline
            case .cancelled:
                self = .cancelled
            default:
                self = .unknown
            }
        default:
            self = .unknown
        }
    }
}

