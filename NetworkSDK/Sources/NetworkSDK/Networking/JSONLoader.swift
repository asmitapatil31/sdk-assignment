import Foundation

struct JSONLoader {
    static func load<T: Decodable>(_ filename: String) throws -> T {
        let bundle = Bundle.module
        guard let url = bundle.url(forResource: filename, withExtension: "json") else {
            throw SDKError.unknown
        }
        
        let data = try Data(contentsOf: url)
        return try JSONDecoder.default.decode(T.self, from: data)
    }
}
