import Foundation

#if os(macOS)
import AppKit
import Vision
#endif

public protocol ScreenCaptureServiceProtocol {
    func captureActiveWindowText() async -> ScreenContext?
}

public struct NoOpScreenCaptureService: ScreenCaptureServiceProtocol {
    public init() {}

    public func captureActiveWindowText() async -> ScreenContext? { nil }
}

public final class ScreenCaptureService: ScreenCaptureServiceProtocol {
    private let logger: JarvisLogger

    public init(logger: JarvisLogger) {
        self.logger = logger
    }

    public func captureActiveWindowText() async -> ScreenContext? {
        #if os(macOS)
        return await withCheckedContinuation { continuation in
            Task.detached {
                do {
                    guard let image = CGWindowListCreateImage(
                        .infinite,
                        .optionOnScreenOnly,
                        kCGNullWindowID,
                        [.bestResolution]
                    ) else {
                        continuation.resume(returning: nil)
                        return
                    }

                    let request = VNRecognizeTextRequest()
                    request.recognitionLevel = .accurate

                    let handler = VNImageRequestHandler(cgImage: image, options: [:])
                    try handler.perform([request])

                    let observations = request.results as? [VNRecognizedTextObservation] ?? []
                    let textLines: [String] = observations.compactMap { obs in
                        obs.topCandidates(1).first?.string
                    }

                    let combined = textLines.joined(separator: "\n")
                    if combined.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        continuation.resume(returning: nil)
                    } else {
                        continuation.resume(
                            returning: ScreenContext(rawText: combined, source: "fullScreen")
                        )
                    }
                } catch {
                    self.logger.error("ScreenCaptureService error: \(error.localizedDescription)")
                    continuation.resume(returning: nil)
                }
            }
        }
        #else
        return nil
        #endif
    }
}


