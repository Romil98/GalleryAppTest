//
//  LoginViewModel.swift
//  GalleryAppTest
//
//  Created by Romil Dhanani on 30/05/26.
//

import Foundation
import UIKit
import GoogleSignIn

class LoginViewModel {
    let isLoading = Observable<Bool>(false)
    let errorMessage = Observable<String?>(nil)
    let loginSuccess = Observable<Bool>(false)
    
    private let authService: AuthServiceProtocol
    private let sessionManager: SessionManager
    
    init(authService: AuthServiceProtocol = GoogleAuthService(), sessionManager: SessionManager = .shared) {
        self.authService = authService
        self.sessionManager = sessionManager
    }
    
    func signInWithGoogle(presentingViewController: UIViewController) {
        isLoading.value = true
        errorMessage.value = nil
        
        authService.signIn(from: presentingViewController) { [weak self] result in
            guard let self = self else { return }
            self.isLoading.value = false
            
            switch result {
            case .success(let user):
                self.sessionManager.saveSession(for: user)
                self.loginSuccess.value = true
            case .failure(let error):
                let nsError = error as NSError
                // Do not post cancellation error to the UI
                if nsError.domain == kGIDSignInErrorDomain && nsError.code == GIDSignInError.canceled.rawValue {
                    return
                }
                self.errorMessage.value = error.localizedDescription
            }
        }
    }
}
