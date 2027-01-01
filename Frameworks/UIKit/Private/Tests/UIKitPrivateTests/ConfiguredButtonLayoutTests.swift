import Foundation
#if canImport(CoreGraphics)
import CoreGraphics
#endif
import Testing
@testable import UIKitPrivate

// An image 20 points square, a title of 34.5 by 20.5 and a subtitle of 73.5 by 16, 3 points under it, in a button of 200 by
// 100 whose content insets are 7 and 12. The frames were read on Mac Catalyst 27.0, which has two pixels to a point.
@Suite struct ConfiguredButtonLayoutTests {
    let content = CGRect(x: 12, y: 7, width: 176, height: 86)

    func layout(_ placement: ConfiguredButtonLayout.Placement, subtitle: Bool = true, padding: Double = 8, _ horizontal: Int = 0, _ vertical: Int = 0) -> ConfiguredButtonLayout {
        var layout = ConfiguredButtonLayout()
        (layout.placement, layout.imagePadding, layout.titlePadding, layout.scale) = (placement, padding, 3, 2)
        layout.image = CGSize(width: 20, height: 20)
        layout.title = CGSize(width: 34.5, height: 20.5)
        layout.subtitle = subtitle ? CGSize(width: 73.5, height: 16) : nil
        (layout.horizontalAlignment, layout.verticalAlignment) = (horizontal, vertical)
        return layout
    }

    func origins(_ layout: ConfiguredButtonLayout) -> [CGPoint] {
        let frames = layout.frames(in: content)
        return [frames.image, frames.title, frames.subtitle].compactMap { $0?.origin }
    }

    func points(_ values: [(Double, Double)]) -> [CGPoint] { values.map { CGPoint(x: $0.0, y: $0.1) } }

    @Test func anImageBesideTheTitles() {
        #expect(origins(layout(.leading, subtitle: false)) == points([(68.5, 40), (96.5, 39.5)]))
        #expect(origins(layout(.leading, subtitle: false, padding: 0, 3)) == points([(12, 40), (153.5, 39.5)]))
        #expect(origins(layout(.leading)) == points([(49, 40), (77, 30), (77, 53.5)]))
        #expect(origins(layout(.leading, 1)) == points([(12, 40), (40, 30), (40, 53.5)]))
        #expect(origins(layout(.leading, 2, 1)) == points([(86.5, 17), (114.5, 7), (114.5, 30.5)]))
        #expect(origins(layout(.leading, 3)) == points([(12, 40), (114.5, 30), (114.5, 53.5)]))
        #expect(origins(layout(.trailing)) == points([(130.5, 40), (88, 30), (49, 53.5)]))
        #expect(origins(layout(.trailing, 3)) == points([(168, 40), (51, 30), (12, 53.5)]))
    }

    @Test func anImageOverOrUnderTheTitles() {
        #expect(origins(layout(.top)) == points([(89.5, 16), (82.5, 44), (63, 67.5)]))
        #expect(origins(layout(.top, 1)) == points([(38.5, 16), (31.5, 44), (12, 67.5)]))
        #expect(origins(layout(.top, 2, 1)) == points([(141, 7), (134, 35), (114.5, 58.5)]))
        #expect(origins(layout(.bottom)) == points([(89.5, 63.5), (82.5, 16), (63, 39.5)]))
        #expect(origins(layout(.bottom, 3, 1)) == points([(89.5, 54.5), (82.5, 7), (63, 30.5)]))
    }

    @Test func titleAlignments() {
        // In a button of 240 by 80 with insets of 20 before, 5 after and 3 over and under, and a subtitle of 104 by 16.
        func title(_ alignment: ConfiguredButtonLayout.TitleAlignment, _ placement: ConfiguredButtonLayout.Placement = .leading) -> Double? {
            var made = layout(placement)
            made.titlePadding = 1
            made.subtitle = CGSize(width: 104, height: 16)
            made.titleAlignment = alignment
            return made.frames(in: CGRect(x: 20, y: 3, width: 215, height: 74)).title.map { Double($0.minX) }
        }
        #expect(title(.automatic) == 89.5 && title(.center) == 124 && title(.trailing) == 159)
        #expect(title(.automatic, .trailing) == 131 && title(.leading, .trailing) == 61.5)
        #expect(title(.automatic, .top) == 110 && title(.leading, .top) == 75.5)
    }

    @Test func rightToLeftIsTheMirrorImage() {
        for placement in [ConfiguredButtonLayout.Placement.leading, .trailing, .top, .bottom] {
            for (alignment, other) in [(0, 0), (1, 2), (2, 1), (3, 3)] {
                let usual = layout(placement, alignment).frames(in: content)
                var turned = layout(placement, other)
                turned.rightToLeft = true
                let made = turned.frames(in: content)
                for (a, b) in [(usual.image, made.image), (usual.title, made.title), (usual.subtitle, made.subtitle)] {
                    #expect(a.map { 200 - $0.maxX } == b?.minX && a?.minY == b?.minY)
                }
            }
        }
    }

    @Test func itReachesOutOfASmallButton() {
        let frames = layout(.leading, subtitle: false, padding: 0).frames(in: CGRect(x: 12, y: 7, width: 16, height: 16))
        #expect(frames.image?.origin == CGPoint(x: -7.5, y: 5) && frames.title?.origin == CGPoint(x: 12.5, y: 4.5))
    }
}
