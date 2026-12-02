//
//  AppDependencies.swift
//  MovieAppProject
//
//  Created by Robby Awalul on 02/12/26.
//


import Foundation

struct AppDependencies: Sendable {
    let config: AppConfig
    let repository: any MovieRepository
    let imageURLBuilder: ImageURLBuilder

    static func live() -> AppDependencies {
        let config = AppConfig.live()
        return AppDependencies(
            config: config,
            repository: TMDBMovieRepository(client: AlamofireAPIClient(config: config)),
            imageURLBuilder: ImageURLBuilder(baseURL: config.imageBaseURL)
        )
    }
}

