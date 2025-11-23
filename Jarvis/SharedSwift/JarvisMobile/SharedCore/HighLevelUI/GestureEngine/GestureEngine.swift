import SwiftUI
import Combine
#if canImport(UIKit)
import UIKit
#endif

public enum GestureEvent {
    case tap(count: Int)
    case longPress
    case edgeSwipeUp
    case edgeSwipeDown
}

@MainActor
public final class GestureEngine: ObservableObject {
    public let gesturePublisher = PassthroughSubject<GestureEvent, Never>()

    public var openOverlay: (() -> Void)?
    public var closeOverlay: (() -> Void)?

    public init() {}

    func handle(_ event: GestureEvent) {
        gesturePublisher.send(event)

        switch event {
        case .tap(let count):
            if count >= 2 {
                openOverlay?()
            }
        case .longPress, .edgeSwipeUp:
            openOverlay?()
        case .edgeSwipeDown:
            closeOverlay?()
        }
    }
}

public struct GestureEngineModifier: ViewModifier {
    @ObservedObject var engine: GestureEngine

    public init(engine: GestureEngine) {
        self.engine = engine
    }

    public func body(content: Content) -> some View {
        content
            .onTapGesture(count: 2) {
                engine.handle(.tap(count: 2))
            }
            .simultaneousGesture(
                LongPressGesture(minimumDuration: 0.4).onEnded { _ in
                    engine.handle(.longPress)
                }
            )
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 20, coordinateSpace: .local)
                    .onEnded { value in
                        // Edge swipe approximation: start near screen edge (best-effort, mobile only).
                        let startY = value.startLocation.y
                        #if canImport(UIKit)
                        let screenHeight = UIScreen.main.bounds.height
                        if startY < 40 && value.translation.height > 40 {
                            engine.handle(.edgeSwipeDown)
                        } else if startY > screenHeight - 60 && value.translation.height < -40 {
                            engine.handle(.edgeSwipeUp)
                        }
                        #endif
                    }
            )
    }
}

public extension View {
    func gestureEngine(_ engine: GestureEngine) -> some View {
        modifier(GestureEngineModifier(engine: engine))
    }
}

