//
//  AppConfig.swift
//  MovieAppProject
//
//  Created by Robby Awalul on 02/12/26.
//

import Foundation

struct AppConfig: Sendable {
    let apiBaseURL: URL
    let imageBaseURL: URL
    let accessToken: String?
    
    static func live(bundle: Bundle = .main) -> AppConfig {
        let raw = bundle.object(forInfoDictionaryKey: "TMDBAccessToken") as? String
        let token = raw?.trimmingCharacters(in: .whitespacesAndNewlines)
        let isUsable = token.map { !$0.isEmpty && $0 != "paste_your_token_here" } ?? false
        
        return AppConfig(
            apiBaseURL: URL(staticString: "https://api.themoviedb.org/3"),
            imageBaseURL: URL(staticString: "https://image.tmdb.org/t/p"),
            accessToken: isUsable ? token : nil
        )
    }
}

