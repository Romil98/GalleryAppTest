//
//  APIError.swift
//  GalleryAppTest
//
//  Created by Romil Dhanani on 30/05/26.
//

import Foundation

enum APIError: Error, LocalizedError {
    case invalidURL
    case noData
    case decodingError
    case noInternet
    case serverError(String)
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "The URL address is invalid."
        case .noData:
            return "No data was returned from the server."
        case .decodingError:
            return "Failed to parse the server response."
        case .noInternet:
            return "No internet connection. Please check your network and try again."
        case .serverError(let message):
            return message
        }
    }
}
