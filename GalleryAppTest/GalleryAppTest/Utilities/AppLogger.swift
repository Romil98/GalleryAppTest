//
//  AppLogger.swift
//  GalleryAppTest
//
//  Created by Romil Dhanani on 30/05/26.
//

import Foundation
import os

enum LogCategory: String {
    case network = "Network"
    case database = "Database"
    case auth = "Authentication"
    case imageLoader = "ImageLoader"
    case viewModel = "ViewModel"
}

struct AppLogger {
    private static let subsystem = Bundle.main.bundleIdentifier ?? "com.romil.galleryapp"
    
    static func debug(_ message: String, category: LogCategory) {
        log(message, category: category, level: .debug, prefix: "⚙️")
    }
    
    static func info(_ message: String, category: LogCategory) {
        log(message, category: category, level: .info, prefix: "ℹ️")
    }
    
    static func error(_ message: String, category: LogCategory) {
        log(message, category: category, level: .error, prefix: "❌")
    }
    
    static func fault(_ message: String, category: LogCategory) {
        log(message, category: category, level: .fault, prefix: "🚨")
    }
    
    private static func log(_ message: String, category: LogCategory, level: OSLogType, prefix: String) {
        let logger = Logger(subsystem: subsystem, category: category.rawValue)
        let formattedMessage = "\(prefix) \(message)"
        
        switch level {
        case .debug:
            logger.debug("\(formattedMessage, privacy: .public)")
        case .info:
            logger.info("\(formattedMessage, privacy: .public)")
        case .error:
            logger.error("\(formattedMessage, privacy: .public)")
        case .fault:
            logger.fault("\(formattedMessage, privacy: .public)")
        default:
            logger.log("\(formattedMessage, privacy: .public)")
        }
        
        #if DEBUG
        print("[\(category.rawValue)] \(formattedMessage)")
        #endif
    }
}
