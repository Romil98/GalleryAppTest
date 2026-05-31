//
//  WallpaperCell.swift
//  GalleryAppTest
//
//  Created by Romil Dhanani on 30/05/26.
//

import UIKit

class WallpaperCell: UICollectionViewCell {
    
    @IBOutlet weak var imageView: UIImageView!
    @IBOutlet weak var authorLabel: UILabel!
    
    private var imageLoadTaskId: UUID?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        imageView.layer.cornerRadius = 12
        imageView.clipsToBounds = true
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        ImageLoader.shared.cancelLoad(for: imageLoadTaskId)
        imageView.image = nil
        authorLabel.text = ""
        imageLoadTaskId = nil
    }
    
    func configure(with wallpaper: Wallpaper) {
        authorLabel.text = wallpaper.author
        
        let placeholderImage = UIImage(systemName: "photo")
        imageView.image = placeholderImage
        imageView.tintColor = .systemGray4
        imageView.contentMode = .center
        
        let thumbnailURL = "https://picsum.photos/id/\(wallpaper.id)/300/300"
        
        imageLoadTaskId = ImageLoader.shared.loadImage(from: thumbnailURL, id: wallpaper.id, placeholder: placeholderImage) { [weak self] image in
            guard let self = self else { return }
            self.imageView.image = image
            if image == placeholderImage {
                self.imageView.contentMode = .center
            } else {
                self.imageView.contentMode = .scaleAspectFill
            }
        }
    }
}
