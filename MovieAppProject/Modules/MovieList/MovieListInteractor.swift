//
//  MovieListInteractor.swift
//  MovieAppProject
//
//  Created by Robby Awalul on 02/12/26.
//

import Foundation

final class MovieListInteractor: MovieListInteractorInput {
    private let repository: any MovieRepository

    init(repository: any MovieRepository) {
        self.repository = repository
    }
    
    func fetchMovies(genreID: Int, page: Int) async throws(AppError) -> Page<Movie> {
        try await repository.discoverMovies(genreID: genreID, page: page)
    }
}

