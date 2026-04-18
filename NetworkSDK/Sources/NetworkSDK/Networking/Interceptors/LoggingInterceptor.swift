import Foundation

public final class LoggingInterceptor: RequestInterceptor, Sendable {
    public init() {}
    
    public func adapt(_ request: URLRequest) async throws -> URLRequest {
#if DEBUG
        print("\n--- [NETWORK REQUEST] ---")
        print("URL: \(request.url?.absoluteString ?? "Unknown")")
        print("Method: \(request.httpMethod ?? "Unknown")")
        if let headers = request.allHTTPHeaderFields, !headers.isEmpty {
            print("Headers: \(headers)")
        }
        if let body = request.httpBody, let bodyString = String(data: body, encoding: .utf8) {
            print("Body: \(bodyString)")
        }
        print("------------------------\n")
#endif
        return request
    }
    
    public func intercept(response: URLResponse, data: Data?, error: Error?) async {
#if DEBUG
        print("\n--- [NETWORK RESPONSE] ---")
        if let httpResponse = response as? HTTPURLResponse {
            print("Status Code: \(httpResponse.statusCode)")
        }
        
        if let error = error {
            print("Error: \(error.localizedDescription)")
        }
        
        if let data = data, let json = try? JSONSerialization.jsonObject(with: data, options: []),
           let prettyData = try? JSONSerialization.data(withJSONObject: json, options: .prettyPrinted),
           let prettyString = String(data: prettyData, encoding: .utf8) {
            print("Response Body:\n\(prettyString)")
        } else if let data = data, let plainString = String(data: data, encoding: .utf8) {
            print("Response Body: \(plainString)")
        }
        print("------------------------\n")
#endif
    }
}
