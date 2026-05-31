//
//  NetworkService.swift
//  GalleryAppTest
//
//  Created by Romil Dhanani on 30/05/26.
//

import Foundation

class NetworkService: NetworkServiceProtocol {
    private let session: URLSession
    
    init(session: URLSession = .shared) {
        self.session = session
    }
    
    func fetchWallpapers(page: Int, limit: Int, completion: @escaping (Result<[Wallpaper], Error>) -> Void) {
        guard let url = URL(string: "https://picsum.photos/v2/list?page=\(page)&limit=\(limit)") else {
            completion(.failure(APIError.invalidURL))
            return
        }
        
        AppLogger.info("API Request -> GET \(url.absoluteString)", category: .network)
        
        let task = session.dataTask(with: url) { data, response, error in
            if let error = error {
                let apiError: APIError
                if let urlError = error as? URLError, urlError.code == .notConnectedToInternet {
                    apiError = .noInternet
                } else if (error as NSError).code == NSURLErrorNotConnectedToInternet {
                    apiError = .noInternet
                } else {
                    apiError = .serverError(error.localizedDescription)
                }
                AppLogger.error("API Response Failure -> GET \(url.absoluteString) | Error: \(error.localizedDescription)", category: .network)
                completion(.failure(apiError))
                return
            }
            
            guard let data = data else {
                AppLogger.error("API Response Failure -> GET \(url.absoluteString) | Error: No data returned", category: .network)
                completion(.failure(APIError.noData))
                return
            }
            
            do {
                let wallpapers = try JSONDecoder().decode([Wallpaper].self, from: data)
                AppLogger.info("API Response Success -> GET \(url.absoluteString) | Received \(wallpapers.count) items", category: .network)
                completion(.success(wallpapers))
            } catch {
                AppLogger.error("API Response Failure -> GET \(url.absoluteString) | Decoding error: \(error.localizedDescription)", category: .network)
                completion(.failure(APIError.decodingError))
            }
        }
        task.resume()
    }
}
