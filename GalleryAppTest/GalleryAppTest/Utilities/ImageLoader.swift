//
//  ImageLoader.swift
//  GalleryAppTest
//
//  Created by Romil Dhanani on 30/05/26.
//

import UIKit

class ImageLoader {
    static let shared = ImageLoader()
    
    private let cache = NSCache<NSString, UIImage>()
    private var runningTasks = [UUID: URLSessionDataTask]()
    private let lock = NSLock()
    
    private let fileManager = FileManager.default
    private lazy var cacheDirectory: URL = {
        let paths = fileManager.urls(for: .cachesDirectory, in: .userDomainMask)
        let directory = paths[0].appendingPathComponent("WallpaperCache")
        if !fileManager.fileExists(atPath: directory.path) {
            try? fileManager.createDirectory(at: directory, withIntermediateDirectories: true, attributes: nil)
        }
        return directory
    }()
    
    private init() {}
    
    func loadImage(from urlString: String, id: String? = nil, placeholder: UIImage? = nil, completion: @escaping (UIImage?) -> Void) -> UUID? {
        lock.lock()
        if let cachedImage = cache.object(forKey: urlString as NSString) {
            lock.unlock()
            completion(cachedImage)
            return nil
        }
        lock.unlock()
        
        if let id = id {
            let fileURL = cacheDirectory.appendingPathComponent("\(id).jpg")
            if fileManager.fileExists(atPath: fileURL.path) {
                DispatchQueue.global(qos: .userInitiated).async { [weak self] in
                    guard let self = self else { return }
                    if let data = try? Data(contentsOf: fileURL),
                       let image = UIImage(data: data) {
                        
                        self.lock.lock()
                        self.cache.setObject(image, forKey: urlString as NSString)
                        self.lock.unlock()
                        
                        DispatchQueue.main.async {
                            completion(image)
                        }
                    } else {
                        try? self.fileManager.removeItem(at: fileURL)
                        _ = self.downloadImage(from: urlString, id: id, placeholder: placeholder, completion: completion)
                    }
                }
                return nil
            }
        }
        
        return downloadImage(from: urlString, id: id, placeholder: placeholder, completion: completion)
    }
    
    private func downloadImage(from urlString: String, id: String?, placeholder: UIImage?, completion: @escaping (UIImage?) -> Void) -> UUID? {
        guard let url = URL(string: urlString) else {
            completion(placeholder)
            return nil
        }
        
        let taskId = UUID()
        let task = URLSession.shared.dataTask(with: url) { [weak self] data, response, error in
            guard let self = self else { return }
            
            self.lock.lock()
            self.runningTasks.removeValue(forKey: taskId)
            self.lock.unlock()
            
            guard let data = data, let image = UIImage(data: data), error == nil else {
                DispatchQueue.main.async {
                    completion(placeholder)
                }
                return
            }
            
            self.lock.lock()
            self.cache.setObject(image, forKey: urlString as NSString)
            self.lock.unlock()
            
            if let id = id {
                let fileURL = self.cacheDirectory.appendingPathComponent("\(id).jpg")
                DispatchQueue.global(qos: .background).async {
                    do {
                        try data.write(to: fileURL)
                        DatabaseService.shared.updateLocalFilePath(for: id, path: fileURL.path)
                    } catch {
                        print("[ImageLoader] Error writing image data to disk: \(error)")
                    }
                }
            }
            
            DispatchQueue.main.async {
                completion(image)
            }
        }
        
        lock.lock()
        runningTasks[taskId] = task
        lock.unlock()
        
        task.resume()
        return taskId
    }
    
    func cancelLoad(for taskId: UUID?) {
        guard let id = taskId else { return }
        lock.lock()
        runningTasks[id]?.cancel()
        runningTasks.removeValue(forKey: id)
        lock.unlock()
    }
}
