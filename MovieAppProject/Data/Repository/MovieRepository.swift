//
//  MovieRepository.swift
//  MovieAppProject
//
//  Created by Robby Awalul on 02/12/26.
//

import Foundation

protocol MovieRepository: Sendable {
    func genres() async throws(AppError) -> [Genre]
    func discoverMovies(genreID: Int, page: Int) async throws(AppError) -> Page<Movie>
    func movieDetail(id: Int) async throws(AppError) -> MovieDetail
    func reviews(movieID: Int, page: Int) async throws(AppError) -> Page<Review>
}

final class TMDBMovieRepository: MovieRepository {
    private let client: any APIClient

    init(client: any APIClient) {
        self.client = client
    }

    func genres() async throws(AppError) -> [Genre] {
        try await client.send(TMDBEndpoint.genres, as: GenreListDTO.self)
            .genres.map { $0.toDomain() }
    }

    func discoverMovies(genreID: Int, page: Int) async throws(AppError) -> Page<Movie> {
        try await client.send(TMDBEndpoint.discoverMovies(genreID: genreID, page: page), as: PageDTO<MovieDTO>.self)
            .toDomain { $0.toDomain() }
    }

    func movieDetail(id: Int) async throws(AppError) -> MovieDetail {
        try await client.send(TMDBEndpoint.movieDetail(id: id), as: MovieDetailDTO.self)
            .toDomain()
    }

    func reviews(movieID: Int, page: Int) async throws(AppError) -> Page<Review> {
        try await client.send(TMDBEndpoint.reviews(movieID: movieID, page: page), as: PageDTO<ReviewDTO>.self)
            .toDomain { $0.toDomain() }
    }
}
