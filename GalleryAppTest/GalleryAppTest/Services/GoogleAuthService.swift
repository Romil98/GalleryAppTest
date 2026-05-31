//
//  GoogleAuthService.swift
//  GalleryAppTest
//
//  Created by Romil Dhanani on 30/05/26.
//

import Foundation
import UIKit
import GoogleSignIn

class GoogleAuthService: AuthServiceProtocol {
    func signIn(from presentingViewController: UIViewController, completion: @escaping (Result<User, Error>) -> Void) {
        GIDSignIn.sharedInstance.signIn(withPresenting: presentingViewController) { result, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            
            guard let signInResult = result else {
                let unknownError = NSError(
                    domain: "GoogleAuthService",
                    code: -2,
                    userInfo: [NSLocalizedDescriptionKey: "Unknown error occurred during authentication."]
                )
                completion(.failure(unknownError))
                return
            }
            
            let user = signInResult.user
            guard let profile = user.profile else {
                let noProfileError = NSError(
                    domain: "GoogleAuthService",
                    code: -1,
                    userInfo: [NSLocalizedDescriptionKey: "Failed to retrieve user profile details."]
                )
                completion(.failure(noProfileError))
                return
            }
            
            let authenticatedUser = User(
                userId: user.userID ?? "",
                name: profile.name,
                email: profile.email,
                profileImageURL: profile.imageURL(withDimension: 200)?.absoluteString
            )
            
            AppLogger.info("Google Sign-In Success -> User ID: \(authenticatedUser.userId), Name: \(authenticatedUser.name), Email: \(authenticatedUser.email), Profile Image URL: \(authenticatedUser.profileImageURL ?? "nil")", category: .auth)
            
            completion(.success(authenticatedUser))
        }
    }
    
    func signOut() {
        GIDSignIn.sharedInstance.signOut()
    }
}
