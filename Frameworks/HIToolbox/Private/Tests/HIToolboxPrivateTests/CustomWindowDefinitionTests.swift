import Testing
import GraphiteCore
import Graphite2D
import GraphiteWindows
@testable import HIToolboxPrivate

// A program's own definition, standing in for a C function: a frame of
// 3 pixels with a 20-pixel title bar, around the content as the window
// has it now.
@Suite struct CustomWindowDefinitionTests {

    private let manager = WindowManager(quickDraw: QuickDraw(screens: [GraphicsDevice.screen(width: 640, height: 480)]))

    private func definition(calls: Counter = Counter(), reentering: Bool = false) -> CustomWindowDefinition {
        CustomWindowDefinition(messages: .init(
            features: { _ in [.canGrow] },
            region: { window, code in
                calls.count += 1
                if reentering { _ = window.region(.titleBar) }
                let content = window.uncollapsedContentBounds
                let structure = Rect(top: content.top - 20, left: content.left - 3,
                                     bottom: content.bottom + 3, right: content.right + 3)
                switch code {
                case .structure: return Region(rect: structure)
                case .content: return Region(rect: content)
                case .titleBar: return Region(rect: Rect(top: structure.top, left: structure.left,
                                                         bottom: content.top, right: structure.right))
                default: return nil
                }
            },
            hitTest: { window, point in
                window.uncollapsedContentBounds.contains(point) ? .content : nil
            }))
    }

    final class Counter { var count = 0 }

    @Test func theFrameIsLearntFromTheDefinition() throws {
        let custom = definition()
        let content = Rect(top: 100, left: 100, bottom: 200, right: 300)
        let window = try manager.newWindow(windowClass: .document, bounds: content, definition: custom)
        #expect(custom.insets(of: window) == nil)
        custom.reshape(window)
        try window.setBounds(content, region: .content)
        #expect(custom.insets(of: window) == .init(top: 20, left: 3, bottom: 3, right: 3))
        #expect(window.contentBounds == content)
        #expect(window.structureBounds == Rect(top: 80, left: 97, bottom: 203, right: 303))
        #expect(window.region(.titleBar).bounds == Rect(top: 80, left: 97, bottom: 100, right: 303))
        #expect(window.features == [.canGrow])
        #expect(window.hitTest(Point(v: 150, h: 150)) == .content)
        custom.forget(window)
        #expect(custom.insets(of: window) == nil)
    }

    @Test func whatTheDefinitionDoesNotAnswerIsTheStandardOnes() throws {
        let custom = definition()
        let window = try manager.newWindow(windowClass: .document, bounds: Rect(top: 100, left: 100, bottom: 200, right: 300),
                                           definition: custom)
        custom.reshape(window)
        let standard = StandardWindowDefinition()
        #expect(window.region(.closeBox) == standard.region(.closeBox, of: window.structureBounds, kind: window.kind, isCollapsed: false))
    }

    @Test func theDefinitionsOwnCallsBackAreNotSentToIt() throws {
        let calls = Counter()
        let custom = definition(calls: calls, reentering: true)
        let window = try manager.newWindow(windowClass: .document, bounds: Rect(top: 100, left: 100, bottom: 200, right: 300),
                                           definition: custom)
        custom.reshape(window)
        #expect(calls.count == 2)
        #expect(custom.insets(of: window) != nil)
    }
}
