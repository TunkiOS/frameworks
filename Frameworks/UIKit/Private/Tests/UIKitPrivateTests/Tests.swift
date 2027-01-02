import Foundation
import Testing
@testable import UIKitPrivate

private func resized(_ start: CGFloat, _ length: CGFloat, _ old: CGFloat, _ new: CGFloat, _ flexible: String) -> [CGFloat] {
    let span = Autoresizing.resize(.init(start: start, length: length), from: old, to: new, leadingFlexible: flexible.contains("L"),
                                   lengthFlexible: flexible.contains("W"), trailingFlexible: flexible.contains("R"))
    return [span.start, span.length]
}

@Test func flexLength() { #expect(resized(5, 10, 20, 40, "W") == [5, 30]) }
@Test func emptyFlexibleMargins() { #expect(resized(0, 10, 10, 18, "LR") == [4, 10]) }

/// Measured on Mac Catalyst 27.0, as the values of the two tests below it.
@Test func emptyPartBesideAFullOne() {
    #expect(resized(0, 30, 100, 110, "LR") == [80, 30])
    #expect(resized(20, 0, 100, 110, "WR") == [20, 90])
    #expect(resized(0, 30, 100, 110, "LW") == [0, 40])
    #expect(resized(0, 30, 100, 110, "LWR") == [0, 33])
    #expect(resized(70, 30, 100, 110, "LR") == [80, 30])
}
@Test func negativeParts() {
    #expect(resized(-10, 120, 100, 110, "LR") == [-5, 120])
    #expect(resized(-10, 30, 100, 110, "LW") == [-15, 45])
    #expect(resized(10, 40, 80, 0, "W") == [10, 0])
    #expect(resized(-10, 50, 50, 60, "LR") == [5, 50])
}
@Test func wholePixels() {
    func shown(_ start: CGFloat, _ length: CGFloat, _ old: CGFloat, _ new: CGFloat, _ flexible: String, scale: CGFloat = 2) -> [CGFloat] {
        let span = resized(start, length, old, new, flexible)
        let whole = Autoresizing.Span(start: span[0], length: span[1]).onPixels(scale: scale)
        return [whole.start, whole.length].map { ($0 * 1000).rounded() / 1000 }
    }
    #expect(shown(20, 40, 70, 80, "LWR") == [22.5, 46])
    #expect(shown(20, 40, 70, 65, "LWR") == [18.5, 37])
    #expect(shown(20, 40, 70, 73, "LWR") == [20.5, 42])
    #expect(shown(20, 40, 70, 75, "LWR", scale: 3) == [21.333, 42.667])
    #expect(shown(20, 40, 70, 76, "LWR", scale: 1) == [21, 44])
    #expect(shown(10.3, 40.2, 80, 75, "L") == [5, 40.5])
    #expect(shown(-10, 30, 100, 110, "LR") == [-11.5, 30])
}
