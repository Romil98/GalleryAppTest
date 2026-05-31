//
//  GalleryViewController.swift
//  GalleryAppTest
//
//  Created by Romil Dhanani on 30/05/26.
//

import UIKit

class GalleryViewController: UIViewController {
    
    @IBOutlet weak var collectionView: UICollectionView!
    @IBOutlet weak var activityIndicator: UIActivityIndicatorView!
    
    var viewModel: GalleryViewModel!
    
    private let refreshControl = UIRefreshControl()
    @IBOutlet weak var stateOverlayView: GalleryStateOverlayView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupBindings()
        viewModel.fetchWallpapers(isFirstLoad: true)
    }
    
    private func setupUI() {
        title = "Gallery"
        
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.alwaysBounceVertical = true
        
        // Register Supplementary Loading Footer
        collectionView.register(LoadingCell.self, forCellWithReuseIdentifier: "LoadingCell")
        
        refreshControl.addTarget(self, action: #selector(refreshData), for: .valueChanged)
        collectionView.refreshControl = refreshControl
        
        stateOverlayView.delegate = self
        
        activityIndicator.hidesWhenStopped = true
    }
    
    private func setupBindings() {
        viewModel.wallpapers.bind { [weak self] _ in
            DispatchQueue.main.async {
                self?.refreshControl.endRefreshing()
                self?.collectionView.reloadData()
            }
        }
        
        viewModel.isLoading.bind { [weak self] isLoading in
            DispatchQueue.main.async {
                if isLoading {
                    if self?.refreshControl.isRefreshing == false {
                        self?.activityIndicator.startAnimating()
                    }
                } else {
                    self?.activityIndicator.stopAnimating()
                }
            }
        }
        
        viewModel.isPageLoading.bind { [weak self] _ in
            DispatchQueue.main.async {
                self?.collectionView.reloadData()
            }
        }
        
        viewModel.errorMessage.bind { [weak self] message in
            guard let self = self, let message = message else { return }
            DispatchQueue.main.async {
                self.showErrorAlert(message: message)
            }
        }
        
        viewModel.state.bind { [weak self] state in
            DispatchQueue.main.async {
                self?.stateOverlayView.configure(for: state)
            }
        }
    }
    
    @objc private func refreshData() {
        viewModel.fetchWallpapers(isFirstLoad: true)
    }
    
    private func showErrorAlert(message: String) {
        let alert = UIAlertController(title: "Error Loading Gallery", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Retry", style: .default) { [weak self] _ in
            self?.viewModel.retryPagination()
        })
        present(alert, animated: true)
    }
    
    @IBAction func profileButtonTapped(_ sender: UIBarButtonItem) {
        performSegue(withIdentifier: "showProfile", sender: self)
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "showProfile",
           let profileVC = segue.destination as? ProfileViewController {
            profileVC.viewModel = ProfileViewModel(authService: GoogleAuthService())
        }
    }
}

// MARK: - UICollectionViewDataSource, UICollectionViewDelegateFlowLayout
extension GalleryViewController: UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        let count = viewModel.wallpapers.value.count
        return viewModel.isPageLoading.value ? count + 1 : count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let count = viewModel.wallpapers.value.count
        if indexPath.item == count {
            guard let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "LoadingCell", for: indexPath) as? LoadingCell else {
                return UICollectionViewCell()
            }
            cell.startAnimating()
            return cell
        }
        
        guard let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "WallpaperCell", for: indexPath) as? WallpaperCell else {
            return UICollectionViewCell()
        }
        let wallpaper = viewModel.wallpapers.value[indexPath.item]
        cell.configure(with: wallpaper)
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let count = viewModel.wallpapers.value.count
        if indexPath.item == count {
            return CGSize(width: collectionView.frame.size.width - 32, height: 50)
        }
        
        let padding: CGFloat = 16
        let collectionViewSize = collectionView.frame.size.width - (padding * 3)
        let itemWidth = collectionViewSize / 2
        return CGSize(width: itemWidth, height: itemWidth + 40)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, insetForSectionAt section: Int) -> UIEdgeInsets {
        return UIEdgeInsets(top: 16, left: 16, bottom: 16, right: 16)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 16
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 16
    }
    
    // MARK: Scroll Pagination triggers
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let offsetY = scrollView.contentOffset.y
        let contentHeight = scrollView.contentSize.height
        let height = scrollView.frame.size.height
        
        if offsetY > contentHeight - height - 100 {
            viewModel.fetchWallpapers(isFirstLoad: false)
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let count = viewModel.wallpapers.value.count
        guard indexPath.item < count else { return }
        
        let wallpaper = viewModel.wallpapers.value[indexPath.item]
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        guard let previewVC = storyboard.instantiateViewController(withIdentifier: "ImagePreviewViewController") as? ImagePreviewViewController else { return }
        previewVC.wallpaper = wallpaper
        previewVC.modalPresentationStyle = .fullScreen
        previewVC.modalTransitionStyle = .crossDissolve
        present(previewVC, animated: true)
    }
}

// MARK: - LoadingCell
class LoadingCell: UICollectionViewCell {
    private let activityIndicator = UIActivityIndicatorView(style: .medium)
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }
    
    private func setupUI() {
        contentView.addSubview(activityIndicator)
        activityIndicator.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            activityIndicator.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: contentView.centerYAnchor)
        ])
        activityIndicator.hidesWhenStopped = true
    }
    
    func startAnimating() {
        activityIndicator.startAnimating()
    }
    
    func stopAnimating() {
        activityIndicator.stopAnimating()
    }
}

// MARK: - GalleryStateOverlayViewDelegate
extension GalleryViewController: GalleryStateOverlayViewDelegate {
    func stateOverlayViewDidTapAction(_ overlayView: GalleryStateOverlayView) {
        viewModel.fetchWallpapers(isFirstLoad: true)
    }
}
