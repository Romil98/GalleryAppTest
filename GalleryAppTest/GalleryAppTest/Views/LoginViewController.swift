//
//  LoginViewController.swift
//  GalleryAppTest
//
//  Created by Romil Dhanani on 30/05/26.
//

import UIKit

class LoginViewController: UIViewController {
    
    @IBOutlet weak var googleSignInButton: UIButton!
    @IBOutlet weak var activityIndicator: UIActivityIndicatorView!
    
    var viewModel = LoginViewModel()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupBindings()
    }
    
    private func setupUI() {
        title = "Gallery Login"
        activityIndicator.hidesWhenStopped = true
    }
    
    private func setupBindings() {
        viewModel.isLoading.bind { [weak self] isLoading in
            DispatchQueue.main.async {
                self?.googleSignInButton.isEnabled = !isLoading
                if isLoading {
                    self?.activityIndicator.startAnimating()
                } else {
                    self?.activityIndicator.stopAnimating()
                }
            }
        }
        
        viewModel.errorMessage.bind { [weak self] message in
            guard let self = self, let message = message else { return }
            DispatchQueue.main.async {
                self.showErrorAlert(message: message)
            }
        }
        
        viewModel.loginSuccess.bind { [weak self] success in
            guard let self = self, success else { return }
            DispatchQueue.main.async {
                self.navigateToGallery()
            }
        }
    }
    
    @IBAction func googleSignInButtonTapped(_ sender: UIButton) {
        viewModel.signInWithGoogle(presentingViewController: self)
    }
    
    private func showErrorAlert(message: String) {
        let alert = UIAlertController(title: "Authentication Error", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
    
    private func navigateToGallery() {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        guard let galleryVC = storyboard.instantiateViewController(withIdentifier: "GalleryViewController") as? GalleryViewController else { return }
        
        let networkService = NetworkService()
        let databaseService = DatabaseService.shared
        galleryVC.viewModel = GalleryViewModel(networkService: networkService, databaseService: databaseService)
        
        self.navigationController?.setViewControllers([galleryVC], animated: true)
    }
}
