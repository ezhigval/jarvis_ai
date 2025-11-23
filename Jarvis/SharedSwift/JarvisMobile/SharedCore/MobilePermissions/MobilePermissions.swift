import Foundation

#if canImport(AVFoundation)
import AVFoundation
#endif

#if canImport(Speech)
import Speech
#endif

#if canImport(UserNotifications)
import UserNotifications
#endif

public enum MobilePermissionType {
    case microphone
    case speech
    case notifications
    case camera
}

public final class MobilePermissions {

    public init() {}

    public func request(_ type: MobilePermissionType) async {
        switch type {
        case .microphone:
            await requestMicrophone()
        case .speech:
            await requestSpeech()
        case .notifications:
            await requestNotifications()
        case .camera:
            // Пока заглушка; позже будет расширена.
            break
        }
    }

    private func requestMicrophone() async {
        #if os(iOS) || os(tvOS) || os(watchOS)
        #if canImport(AVFoundation)
        let session = AVAudioSession.sharedInstance()
        _ = try? session.setCategory(.playAndRecord, options: [.defaultToSpeaker])
        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            session.requestRecordPermission { _ in
                continuation.resume()
            }
        }
        #endif
        #endif
    }

    private func requestSpeech() async {
        #if os(iOS) || os(tvOS) || os(watchOS)
        #if canImport(Speech)
        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            SFSpeechRecognizer.requestAuthorization { _ in
                continuation.resume()
            }
        }
        #endif
        #endif
    }

    private func requestNotifications() async {
        #if canImport(UserNotifications)
        let center = UNUserNotificationCenter.current()
        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            center.requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in
                continuation.resume()
            }
        }
        #endif
    }
}

