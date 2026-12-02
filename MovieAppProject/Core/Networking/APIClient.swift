//
//  APIClient.swift
//  MovieAppProject
//
//  Created by Robby Awalul on 02/12/26.
//

import Alamofire
import Foundation
import OSLog

protocol APIClient: Sendable {
    func send<Response: Decodable & Sendable>(
        _ endpoint: some Endpoint,
        as type: Response.Type
    ) async throws(AppError) -> Response
}

extension JSONDecoder {
    static func tmdb() -> JSONDecoder {
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        return decoder
    }
}

private struct TMDBErrorBody: Decodable {
    let statusCode: Int?
}

final class AlamofireAPIClient: APIClient {
    private let config: AppConfig
    private let session: Session
    
    init(config: AppConfig, configuration: URLSessionConfiguration = .af.default) {
        self.config = config
        self.session = Session(configuration: configuration)
    }
    
    func send<Response: Decodable & Sendable>(
        _ endpoint: some Endpoint,
        as type: Response.Type
    ) async throws(AppError) -> Response {
        guard let token = config.accessToken else { throw AppError.missingToken }
        
        let response = await session.request(
            config.apiBaseURL.appending(path: endpoint.path),
            method: endpoint.method,
            parameters: endpoint.parameters,
            encoder: URLEncodedFormParameterEncoder.default,
            headers: [.authorization(bearerToken: token), .accept("application/json")],
            requestModifier: { $0.timeoutInterval = 15 }
        )
            .validate(statusCode: 200..<300)
            .serializingDecodable(Response.self, automaticallyCancelling: true, decoder: JSONDecoder.tmdb())
            .response
        
        let statusCode = response.response?.statusCode
        
        switch response.result {
        case .success(let value):
            return value
        case .failure(let error):
            throw Self.map(error, statusCode: statusCode, body: response.data)
        }
    }
    
    private static func map(_ error: AFError, statusCode: Int?, body: Data?) -> AppError {
        if error.isExplicitlyCancelledError {
            return .cancelled
        }
        if let statusCode, !(200..<300).contains(statusCode) {
            return appError(forStatus: statusCode)
        }
        if error.isResponseSerializationError {
            return .decoding
        }
        if let underlying = error.underlyingError {
            return AppError(underlying)
        }
        return .unknown
    }
    
    private static func appError(forStatus statusCode: Int) -> AppError {
        switch statusCode {
        case 401: .unauthorized
        case 404: .notFound
        case 429, 500..<600: .server
        default: .unknown
        }
    }
}

