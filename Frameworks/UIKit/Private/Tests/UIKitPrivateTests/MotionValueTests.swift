import Testing
@testable import UIKitPrivate

@Test func motionValuesInterpolateByComponent() {
    let from = MotionValue(kind: .point, components: [-2, -4]), to = MotionValue(kind: .point, components: [2, 4])
    #expect(MotionValue.interpolate(from, to, fraction: 0.75) == MotionValue(kind: .point, components: [1, 2]))
    #expect(MotionValue.interpolate(from, MotionValue(kind: .number, components: [1]), fraction: 0.5) == nil)
}

@Test func motionValuesAddByComponent() {
    let a = MotionValue(kind: .number, components: [3]), b = MotionValue(kind: .number, components: [-1])
    #expect(MotionValue.add(a, b) == MotionValue(kind: .number, components: [2]))
    #expect(MotionValue.add(a, MotionValue(kind: .size, components: [1, 1])) == nil)
}

@Test func tiltsAreHeldAtTheEnds() {
    #expect(MotionTilt.fraction(offset: -1) == 0 && MotionTilt.fraction(offset: 0) == 0.5 && MotionTilt.fraction(offset: 1) == 1)
    #expect(MotionTilt.fraction(offset: 2) == 1 && MotionTilt.fraction(offset: -0.5) == 0.25 && MotionTilt.fraction(offset: .nan) == 0.5)
}
