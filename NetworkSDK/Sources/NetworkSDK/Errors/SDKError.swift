import Foundation

/// Standardized error types thrown by the NetworkSDK.
public enum SDKError: Error, LocalizedError {
    case invalidURL
    case networkError(Error)
    case decodingError
    case invalidResponse
    case unauthorized
    case sessionExpired
    case statusCode(Int, Data?)
    case serverError(Int)
    case unknown
    case noInternetConnection
    
    public var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Something went wrong. Please try again."
        case .networkError:
            return "Unable to connect. Please check your internet and try again."
        case .decodingError:
            return "We received an unexpected response. Please try again later."
        case .unauthorized:
            return "Invalid username or password. Please try again."
        case .sessionExpired:
            return "Your session has expired. Please log in to continue."
        case .serverError:
            return "Our servers are having trouble right now. Please try again later."
        case .unknown:
            return "Something went wrong. Please try again."
        case .noInternetConnection:
            return "No internet connection. Please check your network settings."
        case .invalidResponse:
            return "We received an unexpected response. Please try again later."
        case .statusCode(let code, _):
            return "Request failed (Error \(code)). Please try again."
        }
    }
}
