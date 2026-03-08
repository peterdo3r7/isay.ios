import Foundation
import Combine
import AVFoundation

@MainActor
final class IsayModel: ObservableObject {
    @Published var wlkWsUrl = "ws://localhost:8000/asr"
    @Published var ollamaUrl = "http://localhost:11434"
    @Published var autoStart = false

    @Published private(set) var messages: [ConversationMessage] = []
    @Published private(set) var isRunning = false
    @Published private(set) var isConnected = false

    @Published var showError = false
    @Published var errorMessage = ""

    private var speechClient: WhisperLiveKitClient?
    private var ollamaClient: OllamaClient?
    private var audioCapturer: AudioCapture?

    func start() {
        guard !isRunning else { return }

        speechClient = WhisperLiveKitClient(wsURL: URL(string: wlkWsUrl)!)
        ollamaClient = OllamaClient(baseURL: URL(string: ollamaUrl)!)
        audioCapturer = AudioCapture(delegate: self)

        speechClient?.delegate = self
        speechClient?.connect()

        audioCapturer?.start()
        isRunning = true
    }

    func stop() {
        isRunning = false
        audioCapturer?.stop()
        speechClient?.disconnect()
        speechClient = nil
        ollamaClient = nil
        audioCapturer = nil
    }

    func clear() {
        messages.removeAll()
    }

    func pingServers() {
        Task {
            let wlkOk = await speechClient?.ping() ?? false
            let ollamaOk = await ollamaClient?.ping() ?? false
            await MainActor.run {
                isConnected = (wlkOk && ollamaOk)
                if !isConnected {
                    errorMessage = "Unable to reach wlk or Ollama. Make sure both servers are running."
                    showError = true
                }
            }
        }
    }

    private func append(_ message: ConversationMessage) {
        messages.append(message)
    }

    private func reportError(_ text: String) {
        errorMessage = text
        showError = true
    }
}

extension IsayModel: AudioCaptureDelegate {
    func audioCapture(_ capture: AudioCapture, didOutput pcmBuffer: Data) {
        Task {
            try await speechClient?.sendAudio(pcmBuffer)
        }
    }
}

extension IsayModel: WhisperLiveKitClientDelegate {
    func whisperLiveKitClientDidConnect(_ client: WhisperLiveKitClient) {
        isConnected = true
        append(.system("Connected to wlk"))
    }

    func whisperLiveKitClient(_ client: WhisperLiveKitClient, didReceiveTranscript text: String) {
        append(.user(text))

        Task {
            guard let response = try await ollamaClient?.generateReply(prompt: text) else { return }
            append(.assistant(response))
        }
    }

    func whisperLiveKitClient(_ client: WhisperLiveKitClient, didFailWith error: Error) {
        reportError("wlk error: \(error.localizedDescription)")
    }
}

struct ConversationMessage: Hashable {
    enum Role: String {
        case user
        case assistant
        case system
    }

    let role: Role
    let text: String

    static func user(_ text: String) -> ConversationMessage { .init(role: .user, text: text) }
    static func assistant(_ text: String) -> ConversationMessage { .init(role: .assistant, text: text) }
    static func system(_ text: String) -> ConversationMessage { .init(role: .system, text: text) }
}
