//
//  SessionManager.swift
//  GalleryAppTest
//
//  Created by Romil Dhanani on 30/05/26.
//

import Foundation

class SessionManager {
    static let shared = SessionManager()
    
    private let userDefaults = UserDefaults.standard
    private let userKey = "current_authenticated_user"
    private let isLoggedInKey = "is_user_logged_in"
    
    private init() {}
    
    var isLoggedIn: Bool {
        return userDefaults.bool(forKey: isLoggedInKey)
    }
    
    var currentUser: User? {
        guard let data = userDefaults.data(forKey: userKey) else { return nil }
        return try? JSONDecoder().decode(User.self, from: data)
    }
    
    func saveSession(for user: User) {
        if let data = try? JSONEncoder().encode(user) {
            userDefaults.set(data, forKey: userKey)
            userDefaults.set(true, forKey: isLoggedInKey)
        }
    }
    
    func clearSession() {
        userDefaults.removeObject(forKey: userKey)
        userDefaults.set(false, forKey: isLoggedInKey)
    }
}
