//
//  APIClient.swift
//  PlayGrid
//

import Foundation

protocol APIClientProtocol {
    func request<T: Decodable>(_ endpoint: Endpoint) async throws -> T
}

final class APIClient: APIClientProtocol {
    private let session: URLSession
    private let tokenProvider: TokenProviderProtocol
    private let jsonEncoder: JSONEncoder
    private let jsonDecoder: JSONDecoder

    init(session: URLSession = .shared,
         tokenProvider: TokenProviderProtocol = FirebaseTokenProvider.shared,
         jsonEncoder: JSONEncoder = .playGrid,
         jsonDecoder: JSONDecoder = .playGrid) {
        self.session = session
        self.tokenProvider = tokenProvider
        self.jsonEncoder = jsonEncoder
        self.jsonDecoder = jsonDecoder
    }

    func request<T: Decodable>(_ endpoint: Endpoint) async throws -> T {
        return try await performRequest(endpoint, isRetry: false)
    }

    private func performRequest<T: Decodable>(_ endpoint: Endpoint, isRetry: Bool) async throws -> T {
        guard let url = URL(string: ApiConfig.baseURL + endpoint.path) else {
            throw APIError.notFound
        }

        var request = URLRequest(url: url)
        request.httpMethod = endpoint.method.rawValue
        request.timeoutInterval = ApiConfig.timeoutInterval
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        if let customHeaders = endpoint.headers {
            for (key, value) in customHeaders {
                request.setValue(value, forHTTPHeaderField: key)
            }
        }

        if endpoint.requiresAuth {
            let token = try await tokenProvider.getToken(forceRefresh: isRetry)
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        if let body = endpoint.body {
            let encodable = AnyEncodable(body)
            request.httpBody = try jsonEncoder.encode(encodable)
        }

        #if DEBUG
        if ApiConfig.isLoggingEnabled {
            printCurlLog(request)
        }
        #endif

        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(for: request)
        } catch {
            throw APIError.networkError(error.localizedDescription)
        }

        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.networkError("Respuesta de servidor inválida.")
        }

        if httpResponse.statusCode == 401 && endpoint.requiresAuth && !isRetry {
            return try await performRequest(endpoint, isRetry: true)
        }

        guard (200...299).contains(httpResponse.statusCode) else {
            throw parseBackendError(data: data, statusCode: httpResponse.statusCode)
        }

        if T.self == EmptyResponse.self {
            return EmptyResponse() as! T
        }

        do {
            return try jsonDecoder.decode(T.self, from: data)
        } catch let decodingError as DecodingError {
            let detail = describeDecodingError(decodingError)
            #if DEBUG
            print("[APIClient] Error de decodificación: \(detail)")
            #endif
            throw APIError.decodingError(detail)
        } catch {
            throw APIError.decodingError(error.localizedDescription)
        }
    }

    private func parseBackendError(data: Data, statusCode: Int) -> APIError {
        struct BackendErrorResponse: Decodable {
            let code: String?
            let error: String?
            let message: String?
        }
        let decoded = try? JSONDecoder().decode(BackendErrorResponse.self, from: data)
        let codeString = decoded?.code ?? decoded?.error ?? ""
        let message = decoded?.message ?? decoded?.error ?? ""
        return APIError.from(codeString: codeString, statusCode: statusCode, message: message)
    }

    private func describeDecodingError(_ error: DecodingError) -> String {
        switch error {
        case .typeMismatch(let type, let context):
            let path = context.codingPath.map { $0.stringValue }.joined(separator: ".")
            return "Type mismatch for type \(type) at path '\(path)': \(context.debugDescription)"
        case .valueNotFound(let type, let context):
            let path = context.codingPath.map { $0.stringValue }.joined(separator: ".")
            return "Value of type \(type) not found at path '\(path)': \(context.debugDescription)"
        case .keyNotFound(let key, let context):
            let path = (context.codingPath + [key]).map { $0.stringValue }.joined(separator: ".")
            return "Key '\(key.stringValue)' not found at path '\(path)'"
        case .dataCorrupted(let context):
            let path = context.codingPath.map { $0.stringValue }.joined(separator: ".")
            return "Data corrupted at path '\(path)': \(context.debugDescription)"
        @unknown default:
            return error.localizedDescription
        }
    }

    #if DEBUG
    private func printCurlLog(_ request: URLRequest) {
        guard let url = request.url else { return }
        var components = ["curl -v -X \(request.httpMethod ?? "GET")"]
        for (header, value) in request.allHTTPHeaderFields ?? [:] {
            if header.lowercased() == "authorization" {
                components.append("-H \"\(header): Bearer [REDACTED]\"")
            } else {
                components.append("-H \"\(header): \(value)\"")
            }
        }
        if let body = request.httpBody, let bodyString = String(data: body, encoding: .utf8) {
            components.append("-d '\(bodyString)'")
        }
        components.append("\"\(url.absoluteString)\"")
        print("[cURL] \(components.joined(separator: " "))")
    }
    #endif
}
