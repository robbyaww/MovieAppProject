//
//  GenreListInteractor.swift
//  MovieAppProject
//
//  Created by Robby Awalul on 02/12/26.
//

import Foundation

import Foundation

final class GenreListInteractor: GenreListInteractorInput {
    private let repository: any MovieRepository

    init(repository: any MovieRepository) {
        self.repository = repository
    }

    func fetchGenres() async throws(AppError) -> [Genre] {
        let genres = try await repository.genres()
        return genres.sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
    }
}

