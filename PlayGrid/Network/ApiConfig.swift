import Foundation

struct ApiConfig {
    let baseUrl: URL
    let timeout: TimeInterval
    let isLogginENabled: Bool
    
    init(baseURL: URL,
         timeout: TimeInterval = 30,
         isLogginENabled: Bool = false) {
        self.baseUrl = baseURL
        self.timeout = timeout
        self.isLogginENabled = isLogginENabled
    }
}

extension ApiConfig {
    static let projectID = "playgrid-f16fa"
    static let region = "us-central1"
    
    static var production: ApiConfig {
        return .init(baseURL: URL(string: "https://us-central1-\(projectID).cloudfunctions.net/api")!, isLogginENabled: false)
    }
    
    static var emulator: ApiConfig {
        return .init(baseURL: URL(string: "http://localhost:5001/\(projectID)/\(region)/api")!, isLogginENabled: true)
    }
    
    static var isDebugBuild: Bool {
        #if DEBUG
        return true
        #else
        return false
        #endif
    }
}
