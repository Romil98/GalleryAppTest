//
//  ProfileViewController.swift
//  GalleryAppTest
//
//  Created by Romil Dhanani on 30/05/26.
//

import UIKit

class ProfileViewController: UIViewController {
    
    @IBOutlet weak var profileImageView: UIImageView!
    @IBOutlet weak var usernameLabel: UILabel!
    @IBOutlet weak var emailLabel: UILabel!
    @IBOutlet weak var logoutButton: UIButton!
    
    var viewModel: ProfileViewModel!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupBindings()
        viewModel.loadUserProfile()
    }
    
    private func setupUI() {
        profileImageView.layer.cornerRadius = 60
        profileImageView.clipsToBounds = true
        profileImageView.contentMode = .scaleAspectFill
        profileImageView.backgroundColor = .systemGray6
    }
    
    private func setupBindings() {
        viewModel.username.bind { [weak self] username in
            DispatchQueue.main.async {
                self?.usernameLabel.text = username
            }
        }
        
        viewModel.email.bind { [weak self] email in
            DispatchQueue.main.async {
                self?.emailLabel.text = email
            }
        }
        
        viewModel.profileImageUrl.bind { [weak self] urlString in
            guard let self = self else { return }
            let placeholder = UIImage(systemName: "person.circle.fill")
            guard let urlString = urlString else {
                DispatchQueue.main.async {
                    self.profileImageView.image = placeholder
                    self.profileImageView.tintColor = .systemGray4
                }
                return
            }
            
            _ = ImageLoader.shared.loadImage(from: urlString, placeholder: placeholder) { [weak self] image in
                DispatchQueue.main.async {
                    self?.profileImageView.image = image
                    if image == placeholder {
                        self?.profileImageView.tintColor = .systemGray4
                    }
                }
            }
        }
        
        viewModel.isLoggedOut.bind { [weak self] isLoggedOut in
            guard let self = self, isLoggedOut else { return }
            DispatchQueue.main.async {
                self.navigateToLogin()
            }
        }
    }
    
    @IBAction func logoutButtonTapped(_ sender: UIButton) {
        viewModel.logout()
    }
    
    private func navigateToLogin() {
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let sceneDelegate = windowScene.delegate as? SceneDelegate else {
            self.navigationController?.popToRootViewController(animated: true)
            return
        }
        
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        guard let navigationController = storyboard.instantiateInitialViewController() as? UINavigationController else { return }
        
        if let loginVC = navigationController.viewControllers.first as? LoginViewController {
            loginVC.viewModel = LoginViewModel(authService: GoogleAuthService())
        }
        
        sceneDelegate.window?.rootViewController = navigationController
        UIView.transition(with: sceneDelegate.window!, duration: 0.3, options: .transitionCrossDissolve, animations: nil, completion: nil)
    }
}
