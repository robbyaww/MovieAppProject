//
//  TrailerPlayerInteractor.swift
//  MovieAppProject
//
//  Created by Robby Awalul on 03/12/26.
//

import Foundation

final class TrailerPlayerInteractor: TrailerPlayerInteractorInput {
    func watchURL(videoKey: String) -> URL? {
        var components = URLComponents(string: "https://www.youtube.com/watch")
        components?.queryItems = [URLQueryItem(name: "v", value: videoKey)]
        return components?.url
    }
}
