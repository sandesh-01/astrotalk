import Foundation

struct NIMConfiguration {
    static let baseURL = "https://integrate.api.nvidia.com/v1"
    static let model = "meta/llama-3.1-70b-instruct"
    static let timeout: TimeInterval = 60
    static var apiKey: String {
        ProcessInfo.processInfo.environment["NIM_API_KEY"] ?? "YOUR_NIM_API_KEY_HERE"
    }
}

enum APIError: LocalizedError {
    case invalidURL
    case noAPIKey
    case networkError(String)
    case invalidResponse
    case serverError(Int, String)
    case decodingError(String)
    case rateLimited
    case unauthorized

    var errorDescription: String? {
        switch self {
        case .invalidURL: return "Invalid API endpoint"
        case .noAPIKey: return "NIM API key not configured"
        case .networkError(let msg): return "Network error: \(msg)"
        case .invalidResponse: return "Invalid response from server"
        case .serverError(let code, let msg): return "Server error (\(code)): \(msg)"
        case .decodingError(let msg): return "Failed to parse: \(msg)"
        case .rateLimited: return "Rate limited. Try again later."
        case .unauthorized: return "Invalid API key"
        }
    }
}

@MainActor
final class NIMAPIClient: ObservableObject {
    static let shared = NIMAPIClient()
    private let session: URLSession
    private let decoder: JSONDecoder
    @Published var isLoading = false
    @Published var lastError: APIError?

    private init() {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = NIMConfiguration.timeout
        config.timeoutIntervalForResource = NIMConfiguration.timeout
        self.session = URLSession(configuration: config)
        self.decoder = JSONDecoder()
        self.decoder.dateDecodingStrategy = .iso8601
    }

    func chatCompletion(messages: [ChatMessage], temperature: Double = 0.7, maxTokens: Int = 2048) async throws -> ChatCompletionResponse {
        guard !NIMConfiguration.apiKey.isEmpty, NIMConfiguration.apiKey != "YOUR_NIM_API_KEY_HERE" else {
            throw APIError.noAPIKey
        }
        isLoading = true; defer { isLoading = false }
        let request = ChatCompletionRequest(model: NIMConfiguration.model, messages: messages, temperature: temperature, maxTokens: maxTokens, stream: false)
        do {
            return try await performRequest(url: "\(NIMConfiguration.baseURL)/chat/completions", method: "POST", body: request)
        } catch { throw error }
    }

    private func performRequest<T: Codable>(url: String, method: String, body: Encodable? = nil) async throws -> T {
        guard let url = URL(string: url) else { throw APIError.invalidURL }
        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = method
        urlRequest.setValue("Bearer \(NIMConfiguration.apiKey)", forHTTPHeaderField: "Authorization")
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        urlRequest.setValue("application/json", forHTTPHeaderField: "Accept")
        if let body = body { urlRequest.httpBody = try JSONEncoder().encode(body) }
        let (data, response) = try await session.data(for: urlRequest)
        guard let httpResponse = response as? HTTPURLResponse else { throw APIError.invalidResponse }
        guard (200...299).contains(httpResponse.statusCode) else {
            if httpResponse.statusCode == 401 { throw APIError.unauthorized }
            if httpResponse.statusCode == 429 { throw APIError.rateLimited }
            throw APIError.serverError(httpResponse.statusCode, "HTTP \(httpResponse.statusCode)")
        }
        do { return try decoder.decode(T.self, from: data) }
        catch { throw APIError.decodingError(error.localizedDescription) }
    }
}

struct ChatMessage: Codable { let role: String; let content: String }
struct ChatCompletionRequest: Codable {
    let model: String; let messages: [ChatMessage]; let temperature: Double
    let maxTokens: Int; let stream: Bool
    enum CodingKeys: String, CodingKey { case model, messages, temperature; case maxTokens = "max_tokens"; case stream }
}
struct ChatCompletionResponse: Codable {
    let id: String; let choices: [ChatChoice]; let usage: Usage?
}
struct ChatChoice: Codable {
    let index: Int; let message: ChatMessage; let finishReason: String?
    enum CodingKeys: String, CodingKey { case index, message; case finishReason = "finish_reason" }
}
struct Usage: Codable {
    let promptTokens: Int; let completionTokens: Int; let totalTokens: Int
    enum CodingKeys: String, CodingKey {
        case promptTokens = "prompt_tokens"
        case completionTokens = "completion_tokens"
        case totalTokens = "total_tokens"
    }
}