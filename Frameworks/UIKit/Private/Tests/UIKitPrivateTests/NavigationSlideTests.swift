import Testing
@testable import UIKitPrivate

@Suite struct NavigationSlideTests {
    @Test func aPushCoversTheOldView() {
        let push = NavigationSlide(width: 300, isPop: false)
        #expect(push.offsets(at: 0) == (300, 0))
        #expect(push.offsets(at: 1) == (0, -90))
        #expect(push.offsets(at: 2) == (0, -90))
    }

    @Test func aPopUncoversIt() {
        let pop = NavigationSlide(width: 300, isPop: true)
        #expect(pop.offsets(at: 0) == (0, -90))
        #expect(pop.offsets(at: 0.5).upper == 150)
        #expect(pop.offsets(at: 1) == (300, 0))
    }

    @Test func rightToLeftMirrors() {
        let pop = NavigationSlide(width: 300, isPop: true, rightToLeft: true)
        #expect(pop.offsets(at: 1) == (-300, 0))
        #expect(pop.fraction(moved: -150) == 0.5)
        #expect(pop.finishes(moved: -10, velocity: -900))
    }

    @Test func aFingerDecides() {
        let pop = NavigationSlide(width: 300, isPop: true)
        #expect(pop.fraction(moved: -20) == 0)
        #expect(pop.finishes(moved: 160, velocity: 0))
        #expect(!pop.finishes(moved: 140, velocity: 0))
        #expect(pop.finishes(moved: 40, velocity: 800))
        #expect(!pop.finishes(moved: 250, velocity: -800))
        #expect(NavigationSlide.duration(from: 0.5, finishing: true) == 0.175)
        #expect(NavigationSlide.duration(from: 0, finishing: false) == 0.1)
    }
}
