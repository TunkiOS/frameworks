import Testing
import Foundation
#if canImport(CoreGraphics)
import CoreGraphics
#endif
@testable import UIKitPrivate

/// Heights read from `UIListContentConfiguration._minimumHeight(for:)` on Mac Catalyst 27.0.
struct ListContentMinimumHeightTests {
    let scale = ListContentMinimumHeight.catalystPadScale

    func height(_ style: ListContentMinimumHeight.Style, _ idiom: ListContentMinimumHeight.Idiom, padScale: CGFloat? = nil) -> CGFloat {
        ListContentMinimumHeight.height(style: style, idiom: idiom, padScale: padScale ?? scale)
    }

    @Test func cellsKeepTheirIdiomsHeight() {
        #expect(height(.cell, .phone) == 52)
        #expect(height(.cell, .mac) == 24)
        #expect(height(.cell, .tv) == 22)
        #expect(height(.cell, .carPlay) == 44)
    }

    @Test func sidebarRowsAreShorterOnAPhone() {
        #expect(height(.sidebar, .phone) == 44)
        #expect(height(.sidebar, .mac) == 24)
        #expect(height(.sidebar, .tv) == 22)
        #expect(height(.sidebar, .carPlay) == 44)
    }

    @Test func theCatalystPadIdiomIsScaled() {
        #expect(abs(height(.cell, .pad) - 40.04) < 0.0001)
        #expect(abs(height(.sidebar, .pad) - 33.88) < 0.0001)
        #expect(abs(height(.cell, .unspecified) - 40.04) < 0.0001)
        #expect(height(.cell, .pad, padScale: 1) == 52)
    }

    @Test func headersAndFootersKeepNothing() {
        for idiom in [ListContentMinimumHeight.Idiom.unspecified, .phone, .pad, .tv, .carPlay, .mac, .vision] {
            #expect(height(.section, idiom) == 0)
        }
    }

    @Test func theVisionIdiomFallsBackToThePhone() {
        #expect(height(.cell, .vision) == 52)
        #expect(height(.sidebar, .vision) == 44)
    }
}
