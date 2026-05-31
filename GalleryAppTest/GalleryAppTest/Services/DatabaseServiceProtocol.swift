//
//  DatabaseServiceProtocol.swift
//  GalleryAppTest
//
//  Created by Romil Dhanani on 30/05/26.
//

import Foundation
import CoreData

protocol DatabaseServiceProtocol {
    var context: NSManagedObjectContext { get }
    
    func saveContext()
    func fetchCachedWallpapers() -> [Wallpaper]
    func cacheWallpapers(_ wallpapers: [Wallpaper])
    func updateLocalFilePath(for id: String, path: String)
    func getLocalFilePath(for id: String) -> String?
    func clearCache()
}
