//
//  MockServices.swift
//  GalleryAppTest
//
//  Created by Romil Dhanani on 30/05/26.
//

import Foundation
import CoreData

class MockNetworkService: NetworkServiceProtocol {
    func fetchWallpapers(page: Int, limit: Int, completion: @escaping (Result<[Wallpaper], Error>) -> Void) {
        completion(.success([]))
    }
}

class MockDatabaseService: DatabaseServiceProtocol {
    var context: NSManagedObjectContext {
        return CoreDataStack.shared.context
    }
    
    func saveContext() {
        CoreDataStack.shared.saveContext()
    }
    
    func fetchCachedWallpapers() -> [Wallpaper] {
        return []
    }
    
    func cacheWallpapers(_ wallpapers: [Wallpaper]) {}
    
    func updateLocalFilePath(for id: String, path: String) {}
    
    func getLocalFilePath(for id: String) -> String? {
        return nil
    }
    
    func clearCache() {}
}
