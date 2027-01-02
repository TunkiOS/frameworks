import Foundation
#if canImport(CoreGraphics)
import CoreGraphics
#endif
import Testing
@testable import UIKitPrivate

// Timing curves, springs, content modes and view insets, with figures
// recorded from the system's UIKit on Mac Catalyst 27.0.

@Test func namedCurves() {
    #expect(TimingCurve.named(0) == TimingCurve(0.42, 0, 0.58, 1))
    #expect(TimingCurve.named(1) == TimingCurve(0.42, 0, 1, 1))
    #expect(TimingCurve.named(2) == TimingCurve(0, 0, 0.58, 1))
    #expect(TimingCurve.named(3) == TimingCurve(0, 0, 1, 1))
}

@Test func curveValues() {
    let linear = TimingCurve.named(3)
    #expect(abs(linear.value(at: 0.37) - 0.37) < 1e-6)
    let easeInOut = TimingCurve.named(0)
    #expect(abs(easeInOut.value(at: 0.5) - 0.5) < 1e-6)
    #expect(easeInOut.value(at: 0.25) < 0.25)
    #expect(TimingCurve.named(2).value(at: 0.25) > 0.25)
    #expect(easeInOut.value(at: 0) == 0 && easeInOut.value(at: 1) == 1 && easeInOut.value(at: 2) == 1)
}

@Test func aCurveSaysWhenItHasAValue() {
    for curve in (0...3).map(TimingCurve.named) {
        for share in [0.1, 0.25, 0.5, 0.9] { #expect(abs(curve.time(at: curve.value(at: share)) - share) < 1e-6) }
        #expect(curve.time(at: 0) == 0 && curve.time(at: 1) == 1)
        #expect(curve.time(at: -1) == 0 && curve.time(at: 2) == 1)
    }
    #expect(abs(TimingCurve.named(0).time(at: 0.5) - 0.5) < 1e-9)
}

@Test func springForDuration() {
    // Stiffness and damping of the system's spring animations for a duration of 1 at several damping ratios.
    let cases: [(Double, Double, Double)] = [(0.1, 2125.390, 9.2204), (0.3, 367.481, 11.5019), (0.5, 161.720, 12.7169),
                                             (0.7, 96.819, 13.7755), (0.9, 71.925, 15.2655), (1.0, 85.256, 18.4668), (1.5, 85.256, 18.4668)]
    for (ratio, stiffness, damping) in cases {
        let spring = SpringSolver.forDuration(1, dampingRatio: ratio, velocity: 0)
        #expect(abs(spring.stiffness - stiffness) / stiffness < 1e-3)
        #expect(abs(spring.damping - damping) / damping < 1e-3)
    }
    let half = SpringSolver.forDuration(0.5, dampingRatio: 0.5, velocity: 0)
    #expect(abs(half.stiffness - 646.878) < 0.5)
    let moving = SpringSolver.forDuration(0.5, dampingRatio: 0.5, velocity: 2)
    #expect(abs(moving.stiffness - 611.474) < 0.5 && abs(moving.damping - 24.728) < 0.05)
}

@Test func springSettling() {
    // The system's property animator lasts as long as its spring takes to settle.
    let spring = SpringSolver(mass: 1, stiffness: 100, damping: 10, velocity: 0, allowsOverdamping: true)
    #expect(abs(spring.settlingDuration - 1.4727) < 1e-3)
    let perceptual = SpringSolver.perceptual(duration: 0.5, bounce: 0.2)
    #expect(abs(perceptual.stiffness - 157.914) < 1e-2 && abs(perceptual.damping - 20.106) < 1e-2)
    #expect(abs(perceptual.settlingDuration - 0.7714) < 1e-3)
    let overdamped = SpringSolver.perceptual(duration: 0.5, bounce: -0.3)
    #expect(abs(overdamped.damping - 35.904) < 1e-2)
}

@Test func contentModeOfGravity() {
    // The mode given stays while the layer has its gravity; another gravity has the mode that goes with it.
    for mode in 0...12 where mode != 3 { #expect(ContentMode.mode(given: mode, layerGravity: ContentMode.gravity(mode: mode) ?? "") == mode) }
    #expect(ContentMode.mode(given: 3, layerGravity: "center") == 3)
    #expect(ContentMode.mode(given: 0, layerGravity: "resizeAspectFill") == 2)
    #expect(ContentMode.mode(given: 4, layerGravity: "topLeft") == 11)
    #expect(ContentMode.mode(given: 1, layerGravity: "nobody's") == 1)
}

@Test func contentModeGravity() {
    #expect(ContentMode.gravity(mode: 0) == "resize")
    #expect(ContentMode.gravity(mode: 1) == "resizeAspect")
    #expect(ContentMode.gravity(mode: 2) == "resizeAspectFill")
    #expect(ContentMode.gravity(mode: 3) == nil)
    #expect(ContentMode.gravity(mode: 4) == "center")
    #expect(ContentMode.gravity(mode: 6) == "top")
    #expect(ContentMode.gravity(mode: 9) == "bottomLeft")
}

@Test func contentModeRects() {
    let bounds = CGRect(x: 0, y: 0, width: 100, height: 50)
    let content = CGSize(width: 20, height: 20)
    #expect(ContentMode.rect(mode: 0, content: content, in: bounds) == bounds)
    #expect(ContentMode.rect(mode: 1, content: content, in: bounds) == CGRect(x: 25, y: 0, width: 50, height: 50))
    #expect(ContentMode.rect(mode: 2, content: content, in: bounds) == CGRect(x: 0, y: -25, width: 100, height: 100))
    #expect(ContentMode.rect(mode: 4, content: content, in: bounds) == CGRect(x: 40, y: 15, width: 20, height: 20))
    #expect(ContentMode.rect(mode: 12, content: content, in: bounds) == CGRect(x: 80, y: 30, width: 20, height: 20))
    #expect(ContentMode.rect(mode: 5, content: content, in: bounds) == CGRect(x: 40, y: 0, width: 20, height: 20))
}

@Test func inheritedSafeArea() {
    let insets = LayoutInsets(top: 20, left: 0, bottom: 34, right: 0)
    let inside = ViewInsets.inherited(insets, superviewBounds: (0, 0, 400, 800), frame: (0, 10, 400, 100))
    #expect(inside == LayoutInsets(top: 10, left: 0, bottom: 0, right: 0))
    let bottom = ViewInsets.inherited(insets, superviewBounds: (0, 0, 400, 800), frame: (10, 700, 100, 100))
    #expect(bottom == LayoutInsets(top: 0, left: 0, bottom: 34, right: 0))
}

@Test func effectiveMargins() {
    let own = LayoutInsets(top: 8, left: 8, bottom: 8, right: 8)
    let safe = LayoutInsets(top: 20, left: 0, bottom: 0, right: 0)
    #expect(ViewInsets.effectiveMargins(own: own, safeArea: safe, insetFromSafeArea: true, superviewMargins: nil)
            == LayoutInsets(top: 28, left: 8, bottom: 8, right: 8))
    #expect(ViewInsets.effectiveMargins(own: own, safeArea: safe, insetFromSafeArea: false, superviewMargins: LayoutInsets(left: 16))
            == LayoutInsets(top: 8, left: 16, bottom: 8, right: 8))
    #expect(ViewInsets.resolve(top: 1, leading: 2, bottom: 3, trailing: 4, rightToLeft: true) == LayoutInsets(top: 1, left: 4, bottom: 3, right: 2))
}

@Test func dimmedTint() {
    let gray = ViewInsets.dimmed(red: 0.1, green: 0.1, blue: 0.1, alpha: 0.5)
    #expect(gray.white == 0.1 && abs(gray.alpha - 0.4) < 1e-9)
    let blue = ViewInsets.dimmed(red: 0, green: 136.0 / 255, blue: 1, alpha: 1)
    #expect(abs(blue.white - 0.524) < 0.02 && abs(blue.alpha - 0.8) < 1e-9)
    let green = ViewInsets.dimmed(red: 0, green: 1, blue: 0, alpha: 1)
    #expect(abs(green.white - 0.863) < 0.02)
}

@Test func inheritedInsetsAreNoMoreThanTheSuperviews() {
    let insets = LayoutInsets(top: 41, left: 5, bottom: 6, right: 7)
    func inherited(_ x: Double, _ y: Double, _ width: Double, _ height: Double) -> LayoutInsets {
        ViewInsets.inherited(insets, superviewBounds: (0, 0, 600, 500), frame: (x, y, width, height))
    }
    #expect(inherited(0, -10, 100, 100) == LayoutInsets(top: 41, left: 5, bottom: 0, right: 0))
    #expect(inherited(0, 10, 100, 100) == LayoutInsets(top: 31, left: 5, bottom: 0, right: 0))
    #expect(inherited(550, 0, 100, 100) == LayoutInsets(top: 41, left: 0, bottom: 0, right: 7))
    #expect(inherited(0, 450, 100, 100) == LayoutInsets(top: 0, left: 5, bottom: 6, right: 0))
    #expect(inherited(0, -50, 100, 20) == LayoutInsets(top: 41, left: 5, bottom: 0, right: 0))
    #expect(inherited(700, 0, 20, 20) == LayoutInsets(top: 41, left: 0, bottom: 0, right: 7))
}
