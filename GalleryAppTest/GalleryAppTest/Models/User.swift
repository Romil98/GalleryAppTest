//
//  User.swift
//  GalleryAppTest
//
//  Created by Romil Dhanani on 30/05/26.
//

import Foundation

struct User: Codable {
    let userId: String
    let name: String
    let email: String
    let profileImageURL: String?
}
