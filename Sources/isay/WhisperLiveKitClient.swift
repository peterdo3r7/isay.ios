import Foundation

protocol WhisperLiveKitClientDelegate: AnyObject {
    func whisperLiveKitClientDidConnect(_ client: WhisperLiveKitClient)
    func whisperLiveKitClient(_ client: WhisperLiveKitClient, didReceiveTranscript text: String)
    func whisperLiveKitClient(_ client: WhisperLiveKitClient, didFailWith error: Error)
}

final class WhisperLiveKitClient {
    weak var delegate: WhisperLiveKitClientDelegate?

    private let url: URL
    private var webSocket: URLSessionWebSocketTask?
    private let session = URLSession(configuration: .default)

    init(wsURL: URL) {
        self.url = wsURL
    }

    func connect() {
        webSocket = session.webSocketTask(with: url)
        listen()
        webSocket?.resume()
    }

    func disconnect() {
        webSocket?.cancel(with: .goingAway, reason: nil)
        webSocket = nil
    }

    func sendAudio(_ pcmData: Data) async throws {
        let message = URLSessionWebSocketTask.Message.data(pcmData)
        try await webSocket?.send(message)
    }

    func ping() async -> Bool {
        guard let webSocket = webSocket else { return false }
        do {
            try await webSocket.sendPing()
            return true
        } catch {
            return false
        }
    }

    private func listen() {
        webSocket?.receive { [weak self] result in
            guard let self = self else { return }
            switch result {
            case .success(.string(let text)):
                self.delegate?.whisperLiveKitClient(self, didReceiveTranscript: text)
                self.listen()
            case .success(.data):
                // ignore binary responses
                self.listen()
            case .failure(let error):
                self.delegate?.whisperLiveKitClient(self, didFailWith: error)
            case .success(.ping), .success(.pong):
                self.listen()
            }
        }
    }
}
