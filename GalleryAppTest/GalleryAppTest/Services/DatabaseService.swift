//
//  DatabaseService.swift
//  GalleryAppTest
//
//  Created by Romil Dhanani on 30/05/26.
//

import Foundation
import CoreData

class DatabaseService: DatabaseServiceProtocol {
    static let shared = DatabaseService()
    
    var context: NSManagedObjectContext {
        return CoreDataStack.shared.context
    }
    
    private init() {}
    
    func saveContext() {
        CoreDataStack.shared.saveContext()
    }
    
    func fetchCachedWallpapers() -> [Wallpaper] {
        var wallpapers = [Wallpaper]()
        
        context.performAndWait {
            let request = NSFetchRequest<NSManagedObject>(entityName: "CachedWallpaper")
            do {
                let results = try context.fetch(request)
                wallpapers = results.map { obj in
                    Wallpaper(
                        id: obj.value(forKey: "id") as? String ?? "",
                        author: obj.value(forKey: "author") as? String ?? "",
                        width: Int(obj.value(forKey: "width") as? Int64 ?? 0),
                        height: Int(obj.value(forKey: "height") as? Int64 ?? 0),
                        url: obj.value(forKey: "url") as? String ?? "",
                        downloadUrl: obj.value(forKey: "downloadUrl") as? String ?? ""
                    )
                }
            } catch {
                print("[DatabaseService] Error fetching cached wallpapers: \(error)")
            }
        }
        
        return wallpapers
    }
    
    func cacheWallpapers(_ wallpapers: [Wallpaper]) {
        context.perform { [weak self] in
            guard let self = self else { return }
            
            for wp in wallpapers {
                let fetchRequest = NSFetchRequest<NSManagedObject>(entityName: "CachedWallpaper")
                fetchRequest.predicate = NSPredicate(format: "id == %@", wp.id)
                
                do {
                    let results = try self.context.fetch(fetchRequest)
                    let cachedObj: NSManagedObject
                    
                    if let existing = results.first {
                        cachedObj = existing
                    } else {
                        guard let entity = NSEntityDescription.entity(forEntityName: "CachedWallpaper", in: self.context) else { continue }
                        cachedObj = NSManagedObject(entity: entity, insertInto: self.context)
                        cachedObj.setValue(wp.id, forKey: "id")
                    }
                    
                    cachedObj.setValue(wp.author, forKey: "author")
                    cachedObj.setValue(Int64(wp.width), forKey: "width")
                    cachedObj.setValue(Int64(wp.height), forKey: "height")
                    cachedObj.setValue(wp.url, forKey: "url")
                    cachedObj.setValue(wp.downloadUrl, forKey: "downloadUrl")
                    
                } catch {
                    print("[DatabaseService] Error fetching/inserting wallpaper \(wp.id): \(error)")
                }
            }
            
            self.saveContext()
        }
    }
    
    func updateLocalFilePath(for id: String, path: String) {
        context.perform { [weak self] in
            guard let self = self else { return }
            let fetchRequest = NSFetchRequest<NSManagedObject>(entityName: "CachedWallpaper")
            fetchRequest.predicate = NSPredicate(format: "id == %@", id)
            
            do {
                if let existing = try self.context.fetch(fetchRequest).first {
                    existing.setValue(path, forKey: "localFilePath")
                    self.saveContext()
                }
            } catch {
                print("[DatabaseService] Error updating local file path for \(id): \(error)")
            }
        }
    }
    
    func getLocalFilePath(for id: String) -> String? {
        var path: String?
        context.performAndWait {
            let fetchRequest = NSFetchRequest<NSManagedObject>(entityName: "CachedWallpaper")
            fetchRequest.predicate = NSPredicate(format: "id == %@", id)
            
            do {
                if let existing = try context.fetch(fetchRequest).first {
                    path = existing.value(forKey: "localFilePath") as? String
                }
            } catch {
                print("[DatabaseService] Error fetching local file path for \(id): \(error)")
            }
        }
        return path
    }
    
    func clearCache() {
        context.perform { [weak self] in
            guard let self = self else { return }
            let fetchRequest = NSFetchRequest<NSFetchRequestResult>(entityName: "CachedWallpaper")
            let deleteRequest = NSBatchDeleteRequest(fetchRequest: fetchRequest)
            deleteRequest.resultType = .resultTypeObjectIDs
            
            do {
                let result = try self.context.execute(deleteRequest) as? NSBatchDeleteResult
                let objectIDArray = result?.result as? [NSManagedObjectID] ?? []
                let changes = [NSDeletedObjectsKey: objectIDArray]
                NSManagedObjectContext.mergeChanges(fromRemoteContextSave: changes, into: [self.context])
                self.saveContext()
            } catch {
                print("[DatabaseService] Error clearing cache: \(error)")
            }
        }
    }
}
