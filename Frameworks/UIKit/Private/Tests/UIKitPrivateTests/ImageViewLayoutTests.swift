import Testing
@testable import UIKitPrivate

// Gravity frames and animation timing of image views.

@Test func gravityFrames() {
    let bounds = LayoutRect(x: 0, y: 0, width: 100, height: 50)
    #expect(ContentGravity.frame(size: (10, 10), bounds: bounds, gravity: "resize") == bounds)
    #expect(ContentGravity.frame(size: (20, 20), bounds: bounds, gravity: "resizeAspect") == LayoutRect(x: 25, y: 0, width: 50, height: 50))
    #expect(ContentGravity.frame(size: (20, 20), bounds: bounds, gravity: "resizeAspectFill") == LayoutRect(x: 0, y: -25, width: 100, height: 100))
    #expect(ContentGravity.frame(size: (10, 10), bounds: bounds, gravity: "center") == LayoutRect(x: 45, y: 20, width: 10, height: 10))
    // Bottom is the top of a view.
    #expect(ContentGravity.frame(size: (10, 10), bounds: bounds, gravity: "bottomLeft") == LayoutRect(x: 0, y: 0, width: 10, height: 10))
    #expect(ContentGravity.frame(size: (10, 10), bounds: bounds, gravity: "topRight") == LayoutRect(x: 90, y: 40, width: 10, height: 10))
    #expect(ContentGravity.frame(size: (0, 0), bounds: bounds, gravity: "resizeAspect") == bounds)
}

@Test func animationTiming() {
    let defaulted = ImageAnimation(frameCount: 3, duration: 0, repeatCount: 0)
    #expect(defaulted.cycle == 0.1)
    #expect(defaulted.frame(at: 0) == 0)
    #expect(defaulted.frame(at: 0.05) == 1)
    #expect(defaulted.frame(at: 0.25) == 1)
    let once = ImageAnimation(frameCount: 2, duration: 1, repeatCount: 1)
    #expect(once.frame(at: 0.6) == 1)
    #expect(once.frame(at: 1) == nil)
    #expect(ImageAnimation(frameCount: 0, duration: 1, repeatCount: 0).frame(at: 0) == nil)
}
