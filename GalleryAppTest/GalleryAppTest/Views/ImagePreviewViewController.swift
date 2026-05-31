//
//  ImagePreviewViewController.swift
//  GalleryAppTest
//
//  Created by Romil Dhanani on 30/05/26.
//

import UIKit

class ImagePreviewViewController: UIViewController, UIScrollViewDelegate {
    
    var wallpaper: Wallpaper!
    
    @IBOutlet weak var scrollView: UIScrollView!
    @IBOutlet weak var imageView: UIImageView!
    @IBOutlet weak var closeButton: UIButton!
    @IBOutlet weak var authorLabel: UILabel!
    @IBOutlet weak var activityIndicator: UIActivityIndicatorView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        loadImage()
    }
    
    private func setupUI() {
        view.backgroundColor = .black
        scrollView.delegate = self
        
        authorLabel.text = "by \(wallpaper.author)"
        
        // Double tap to zoom gesture
        let doubleTap = UITapGestureRecognizer(target: self, action: #selector(handleDoubleTap(_:)))
        doubleTap.numberOfTapsRequired = 2
        view.addGestureRecognizer(doubleTap)
    }
    
    private func loadImage() {
        activityIndicator.startAnimating()
        
        // Use full image resolution for preview
        let previewURL = wallpaper.downloadUrl
        
        _ = ImageLoader.shared.loadImage(from: previewURL, id: wallpaper.id) { [weak self] image in
            guard let self = self else { return }
            self.activityIndicator.stopAnimating()
            if let image = image {
                self.imageView.image = image
            } else {
                // Fallback to thumbnail size if full download fails
                let thumbnailURL = "https://picsum.photos/id/\(self.wallpaper.id)/300/300"
                _ = ImageLoader.shared.loadImage(from: thumbnailURL, id: self.wallpaper.id) { [weak self] thumbImage in
                    self?.imageView.image = thumbImage
                }
            }
        }
    }
    
    @IBAction private func closeButtonTapped(_ sender: Any) {
        dismiss(animated: true)
    }
    
    @objc private func handleDoubleTap(_ gesture: UITapGestureRecognizer) {
        if scrollView.zoomScale > 1.0 {
            scrollView.setZoomScale(1.0, animated: true)
        } else {
            let point = gesture.location(in: imageView)
            let zoomRect = CGRect(x: point.x - 50, y: point.y - 50, width: 100, height: 100)
            scrollView.zoom(to: zoomRect, animated: true)
        }
    }
    
    // MARK: - UIScrollViewDelegate
    func viewForZooming(in scrollView: UIScrollView) -> UIView? {
        return imageView
    }
    
    func scrollViewDidZoom(_ scrollView: UIScrollView) {
        // Keep image centered during zoom
        let offsetX = max((scrollView.bounds.width - scrollView.contentSize.width) * 0.5, 0.0)
        let offsetY = max((scrollView.bounds.height - scrollView.contentSize.height) * 0.5, 0.0)
        imageView.center = CGPoint(x: scrollView.contentSize.width * 0.5 + offsetX, y: scrollView.contentSize.height * 0.5 + offsetY)
    }
}
