import Foundation
import AVFoundation

protocol AudioCaptureDelegate: AnyObject {
    /// PCM16LE @ 16kHz, mono
    func audioCapture(_ capture: AudioCapture, didOutput pcmBuffer: Data)
}

final class AudioCapture {
    private let engine = AVAudioEngine()
    private let session = AVAudioSession.sharedInstance()
    private let converter: AVAudioConverter

    weak var delegate: AudioCaptureDelegate?

    init(delegate: AudioCaptureDelegate? = nil) {
        self.delegate = delegate

        let inputFormat = engine.inputNode.inputFormat(forBus: 0)
        let outputFormat = AVAudioFormat(commonFormat: .pcmFormatInt16, sampleRate: 16000, channels: 1, interleaved: true)!
        converter = AVAudioConverter(from: inputFormat, to: outputFormat)!

        engine.inputNode.installTap(onBus: 0, bufferSize: 1024, format: inputFormat) { [weak self] buffer, _ in
            self?.process(buffer: buffer, outputFormat: outputFormat)
        }
    }

    func start() {
        Task {
            try await session.setCategory(.playAndRecord, mode: .default, options: [.mixWithOthers, .defaultToSpeaker])
            try await session.setActive(true, options: [])
            engine.prepare()
            try engine.start()
        }
    }

    func stop() {
        engine.stop()
        engine.inputNode.removeTap(onBus: 0)
        try? session.setActive(false)
    }

    private func process(buffer: AVAudioPCMBuffer, outputFormat: AVAudioFormat) {
        guard let converter = converter.copy() as? AVAudioConverter else { return }

        let outBuffer = AVAudioPCMBuffer(pcmFormat: outputFormat, frameCapacity: AVAudioFrameCount(outputFormat.sampleRate) * 1)!

        let inputBlock: AVAudioConverterInputBlock = { inNumPackets, outStatus in
            outStatus.pointee = .haveData
            return buffer
        }

        try? converter.convert(to: outBuffer, error: nil, withInputFrom: inputBlock)

        guard let int16ChannelData = outBuffer.int16ChannelData else { return }
        let frameLength = Int(outBuffer.frameLength)

        let data = Data(bytes: int16ChannelData[0], count: frameLength * MemoryLayout<Int16>.size)
        delegate?.audioCapture(self, didOutput: data)
    }
}
