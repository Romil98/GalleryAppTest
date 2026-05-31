//
//  NetworkServiceProtocol.swift
//  GalleryAppTest
//
//  Created by Romil Dhanani on 30/05/26.
//

import Foundation

protocol NetworkServiceProtocol {
    func fetchWallpapers(page: Int, limit: Int, completion: @escaping (Result<[Wallpaper], Error>) -> Void)
}
