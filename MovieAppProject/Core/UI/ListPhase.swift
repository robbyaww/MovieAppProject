//
//  ListPhase.swift
//  MovieAppProject
//
//  Created by Robby Awalul on 03/12/26.
//

import Foundation

enum ListPhase: Equatable, Sendable {
    case loading
    case content
    case empty(message: String)
    case error(message: String, canRetry: Bool)
}
