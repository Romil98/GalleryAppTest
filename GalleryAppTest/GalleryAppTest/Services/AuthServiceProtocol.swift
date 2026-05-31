//
//  AuthServiceProtocol.swift
//  GalleryAppTest
//
//  Created by Romil Dhanani on 30/05/26.
//

import Foundation
import UIKit

protocol AuthServiceProtocol {
    func signIn(from presentingViewController: UIViewController, completion: @escaping (Result<User, Error>) -> Void)
    func signOut()
}
