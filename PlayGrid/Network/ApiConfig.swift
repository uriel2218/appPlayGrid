import Foundation

struct ApiConfig{
    let baseUrl: URL
    let timeout: TimeInterval
    let isLogginENabled: Bool
    
    init(baseURL: URL,
         timeout: TimeInterval = 30,
         isLogginENabled: Bool){
        self.baseUrl = baseURL
        self.timeout = timeout
        self.isLogginENabled = isLogginENabled
    }
         
    
}

extension ApiConfig{
    static let projectID = "ID DEL PROYECTO"
    static let region = "us-central1"
    
    static var production : ApiConfig{
        return .init(baseURL: URL(string: "https://us-central1-proyecto-1-1.cloudfunctions.net")!)
    }
    
    static var isDebugBuild: Bool{
        #if 
    }
}
