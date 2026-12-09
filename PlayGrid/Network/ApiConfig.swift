//
//  ApiConfig.swift
//  PlayGrid
//

import Foundation

struct ApiConfig {
    static var baseURL: String = "https://us-central1-playgrid-f16fa.cloudfunctions.net/api"
    static var timeoutInterval: TimeInterval = 30.0
    
    #if DEBUG
    static var isLoggingEnabled: Bool = true
    #else
    static var isLoggingEnabled: Bool = false
    #endif
}
