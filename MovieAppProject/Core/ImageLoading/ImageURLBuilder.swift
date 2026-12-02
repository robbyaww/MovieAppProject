//
//  ImageURLBuilder.swift
//  MovieAppProject
//
//  Created by Robby Awalul on 02/12/26.
//

import Foundation

enum ImageSize: String, Sendable {
    case poster = "w342"
    case posterLarge = "w500"
    case backdrop = "w780"
    case avatar = "w185"
}

struct ImageURLBuilder: Sendable {
    let baseURL: URL

    func url(path: String?, size: ImageSize) -> URL? {
        guard let path, !path.isEmpty else { return nil }
        if path.hasPrefix("/http") {
            return URL(string: String(path.dropFirst()))
        }
        return baseURL.appending(path: size.rawValue).appending(path: path)
    }
}

