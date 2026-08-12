import Foundation

final class NetworkManager {
    static let shared = NetworkManager()

    private init() {}

    enum NetworkError: Error {
        case invalidURL
        case invalidResponse
        case serverError(Int)
        case emptyData
    }

    func postRequest<T: Decodable>(
        urlString: String,
        parameters: [String: Any]?,
        responseType: T.Type
    ) async throws -> T {

        guard let url = URL(string: urlString) else {
            throw NetworkError.invalidURL
        }

        var request = URLRequest(url: url)

        request.httpMethod = "POST"
        request.timeoutInterval = 15
        request.setValue(
            "application/json",
            forHTTPHeaderField: "Content-Type"
        )

        if let parameters {
            request.httpBody =
            try JSONSerialization.data(
                withJSONObject: parameters,
                options: []
            )
        }

        let (data,response) = try await URLSession.shared.data(for: request)
        guard let httpResponse =
                response as? HTTPURLResponse
        else {
            throw NetworkError.invalidResponse
        }

        guard 200...299 ~= httpResponse.statusCode
        else {
            throw NetworkError.serverError(
                httpResponse.statusCode
            )
        }

        guard !data.isEmpty else {
            throw NetworkError.emptyData
        }

        let decoder = JSONDecoder()

        return try decoder.decode(T.self, from: data)
    }
}
