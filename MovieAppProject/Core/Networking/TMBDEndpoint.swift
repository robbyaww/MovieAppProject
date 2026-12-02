//
//  TMBDEndpoint.swift
//  MovieAppProject
//
//  Created by Robby Awalul on 02/12/26.
//

import Alamofire
import Foundation

enum TMDBEndpoint: Endpoint {
    case genres
    case discoverMovies(genreID: Int, page: Int)
    case movieDetail(id: Int)
    case reviews(movieID: Int, page: Int)

    var path: String {
        switch self {
        case .genres: "/genre/movie/list"
        case .discoverMovies: "/discover/movie"
        case .movieDetail(let id): "/movie/\(id)"
        case .reviews(let movieID, _): "/movie/\(movieID)/reviews"
        }
    }

    var method: HTTPMethod { .get }

    var parameters: [String: String] {
        var parameters = ["language": "en-US"]
        switch self {
        case .genres:
            break
        case let .discoverMovies(genreID, page):
            parameters["with_genres"] = String(genreID)
            parameters["page"] = String(page)
            parameters["sort_by"] = "popularity.desc"
            parameters["include_adult"] = "false"
            parameters["include_video"] = "false"
        case .movieDetail:
            parameters["append_to_response"] = "videos,reviews"
        case let .reviews(_, page):
            parameters["page"] = String(page)
        }
        return parameters
    }
}

