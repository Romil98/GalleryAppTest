//
//  ProfileViewModel.swift
//  GalleryAppTest
//
//  Created by Romil Dhanani on 30/05/26.
//

import Foundation

class ProfileViewModel {
    let username = Observable<String>("")
    let email = Observable<String>("")
    let profileImageUrl = Observable<String?>(nil)
    let isLoggedOut = Observable<Bool>(false)
    
    private let authService: AuthServiceProtocol
    private let sessionManager: SessionManager
    
    init(authService: AuthServiceProtocol, sessionManager: SessionManager = .shared) {
        self.authService = authService
        self.sessionManager = sessionManager
    }
    
    func loadUserProfile() {
        if let currentUser = sessionManager.currentUser {
            username.value = currentUser.name
            email.value = currentUser.email
            profileImageUrl.value = currentUser.profileImageURL
        }
    }
    
    func logout() {
        sessionManager.clearSession()
        authService.signOut()
        isLoggedOut.value = true
    }
}
