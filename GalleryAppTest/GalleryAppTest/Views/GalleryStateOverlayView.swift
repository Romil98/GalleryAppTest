//
//  GalleryStateOverlayView.swift
//  GalleryAppTest
//
//  Created by Romil Dhanani on 30/05/26.
//

import UIKit

enum GalleryState {
    case loading
    case empty
    case noInternet
    case error(String)
    case content
}

protocol GalleryStateOverlayViewDelegate: AnyObject {
    func stateOverlayViewDidTapAction(_ overlayView: GalleryStateOverlayView)
}

class GalleryStateOverlayView: UIView {
    
    weak var delegate: GalleryStateOverlayViewDelegate?
    
    @IBOutlet weak var stackView: UIStackView!
    @IBOutlet weak var iconImageView: UIImageView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var messageLabel: UILabel!
    @IBOutlet weak var actionButton: UIButton!
    @IBOutlet weak var activityIndicator: UIActivityIndicatorView!
    
    @IBAction private func actionButtonTapped(_ sender: Any) {
        // Micro-animation for action button press
        UIView.animate(withDuration: 0.1, animations: {
            self.actionButton.transform = CGAffineTransform(scaleX: 0.95, y: 0.95)
        }) { _ in
            UIView.animate(withDuration: 0.1) {
                self.actionButton.transform = .identity
            }
            self.delegate?.stateOverlayViewDidTapAction(self)
        }
    }
    
    func configure(for state: GalleryState) {
        // Default clean state
        activityIndicator.stopAnimating()
        iconImageView.isHidden = false
        titleLabel.isHidden = false
        messageLabel.isHidden = false
        actionButton.isHidden = false
        isHidden = false
        
        switch state {
        case .loading:
            iconImageView.isHidden = true
            titleLabel.isHidden = true
            messageLabel.isHidden = true
            actionButton.isHidden = true
            activityIndicator.startAnimating()
            
        case .empty:
            let config = UIImage.SymbolConfiguration(pointSize: 48, weight: .regular)
            iconImageView.image = UIImage(systemName: "photo.on.rectangle.angled", withConfiguration: config)
            iconImageView.tintColor = .systemGray
            titleLabel.text = "No Wallpapers Found"
            messageLabel.text = "The gallery is empty right now. Check back later!"
            actionButton.setTitle("Refresh", for: .normal)
            
        case .noInternet:
            let config = UIImage.SymbolConfiguration(pointSize: 48, weight: .regular)
            iconImageView.image = UIImage(systemName: "wifi.slash", withConfiguration: config)
            iconImageView.tintColor = .systemRed
            titleLabel.text = "No Internet Connection"
            messageLabel.text = "Please check your network connection and try again."
            actionButton.setTitle("Retry", for: .normal)
            
        case .error(let message):
            let config = UIImage.SymbolConfiguration(pointSize: 48, weight: .regular)
            iconImageView.image = UIImage(systemName: "exclamationmark.triangle", withConfiguration: config)
            iconImageView.tintColor = .systemOrange
            titleLabel.text = "Something Went Wrong"
            messageLabel.text = message
            actionButton.setTitle("Retry", for: .normal)
            
        case .content:
            isHidden = true
        }
        
        // Dynamic layout adjustment
        layoutIfNeeded()
    }
}
