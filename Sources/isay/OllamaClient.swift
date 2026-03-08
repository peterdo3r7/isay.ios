import Foundation

struct OllamaChatRequest: Encodable {
    let model: String
    let messages: [OllamaChatMessage]
    let top_p: Double?
    let temperature: Double?
}

struct OllamaChatMessage: Encodable {
    let role: String
    let content: String
}

struct OllamaChatResponse: Decodable {
    struct Choice: Decodable {
        struct Message: Decodable {
            let role: String
            let content: String
        }
        let message: Message
    }

    let choices: [Choice]
}

final class OllamaClient {
    private let baseURL: URL
    private let session: URLSession

    init(baseURL: URL) {
        self.baseURL = baseURL
        self.session = URLSession(configuration: .default)
    }

    func ping() async -> Bool {
        guard let url = URL(string: "v1/models", relativeTo: baseURL) else { return false }
        var req = URLRequest(url: url)
        req.httpMethod = "GET"
        do {
            let (data, response) = try await session.data(for: req)
            guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else { return false }
            return !data.isEmpty
        } catch {
            return false
        }
    }

    func generateReply(prompt: String) async throws -> String {
        let url = URL(string: "v1/chat/completions", relativeTo: baseURL)!

        let request = OllamaChatRequest(
            model: "llama2", // change as needed
            messages: [
                OllamaChatMessage(role: "user", content: prompt)
            ],
            top_p: 0.9,
            temperature: 0.7
        )

        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.httpBody = try JSONEncoder().encode(request)

        let (data, response) = try await session.data(for: req)
        guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
            throw URLError(.badServerResponse)
        }

        let decoded = try JSONDecoder().decode(OllamaChatResponse.self, from: data)
        return decoded.choices.first?.message.content ?? ""
    }
}
