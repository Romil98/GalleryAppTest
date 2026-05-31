//
//  GalleryViewModel.swift
//  GalleryAppTest
//
//  Created by Romil Dhanani on 30/05/26.
//

import Foundation

class GalleryViewModel {
    let wallpapers = Observable<[Wallpaper]>([])
    let isLoading = Observable<Bool>(false)
    let isPageLoading = Observable<Bool>(false)
    let errorMessage = Observable<String?>(nil)
    let state = Observable<GalleryState>(.loading)
    
    private let networkService: NetworkServiceProtocol
    private let databaseService: DatabaseServiceProtocol
    
    private var currentPage = 1
    private let limit = 20
    private var isFetching = false
    private var hasMorePages = true
    private var paginationFailed = false
    
    init(networkService: NetworkServiceProtocol, databaseService: DatabaseServiceProtocol) {
        self.networkService = networkService
        self.databaseService = databaseService
    }
    
    func fetchWallpapers(isFirstLoad: Bool = false) {
        guard !isFetching else { return }
        
        if isFirstLoad {
            currentPage = 1
            hasMorePages = true
            isLoading.value = true
            state.value = .loading
            paginationFailed = false
            
            let cached = databaseService.fetchCachedWallpapers()
            if !cached.isEmpty {
                self.wallpapers.value = cached
                state.value = .content
            }
        } else {
            guard hasMorePages, !paginationFailed else { return }
            isPageLoading.value = true
        }
        
        isFetching = true
        errorMessage.value = nil
        
        networkService.fetchWallpapers(page: currentPage, limit: limit) { [weak self] result in
            guard let self = self else { return }
            self.isFetching = false
            self.isLoading.value = false
            self.isPageLoading.value = false
            
            switch result {
            case .success(let data):
                self.paginationFailed = false
                if isFirstLoad {
                    self.wallpapers.value = data
                    
                    DispatchQueue.global(qos: .background).async {
                        self.databaseService.clearCache()
                        self.databaseService.cacheWallpapers(data)
                    }
                    
                    if data.isEmpty {
                        self.state.value = .empty
                    } else {
                        self.state.value = .content
                    }
                } else {
                    self.wallpapers.value.append(contentsOf: data)
                    
                    DispatchQueue.global(qos: .background).async {
                        self.databaseService.cacheWallpapers(data)
                    }
                }
                
                if data.count < self.limit {
                    self.hasMorePages = false
                } else {
                    self.currentPage += 1
                }
            case .failure(let error):
                if isFirstLoad {
                    if self.wallpapers.value.isEmpty {
                        if let apiError = error as? APIError, case .noInternet = apiError {
                            self.state.value = .noInternet
                        } else if (error as NSError).code == NSURLErrorNotConnectedToInternet {
                            self.state.value = .noInternet
                        } else {
                            self.state.value = .error(error.localizedDescription)
                        }
                    } else {
                        print("[GalleryViewModel] Network failed, showing cached wallpapers: \(error.localizedDescription)")
                    }
                } else {
                    self.paginationFailed = true
                    self.errorMessage.value = error.localizedDescription
                }
            }
        }
    }
    
    func retryPagination() {
        paginationFailed = false
        fetchWallpapers(isFirstLoad: false)
    }
}
