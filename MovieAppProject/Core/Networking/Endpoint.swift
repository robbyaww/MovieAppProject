//
//  Endpoint.swift
//  MovieAppProject
//
//  Created by Robby Awalul on 02/12/26.
//

import Alamofire
import Foundation

protocol Endpoint: Sendable {
    var path: String { get }
    var method: HTTPMethod { get }
    var parameters: [String: String] { get }
}

