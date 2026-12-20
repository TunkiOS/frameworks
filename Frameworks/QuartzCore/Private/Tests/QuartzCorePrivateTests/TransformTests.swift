import CoreGraphics
import Foundation
import Testing
@testable import QuartzCorePrivate


@Suite struct StructureTests {
    @Test func readsPartsOfAPoint() throws {
        let s = try #require(Structure(boxedValue(CGPoint(x: 3, y: 4))))
        #expect((s.part(["x"]) as? NSNumber)?.doubleValue == 3)
        #expect((s.part(["y"]) as? NSNumber)?.doubleValue == 4)
        #expect(s.part(["z"]) == nil)
    }

    @Test func readsNestedPartsOfARect() throws {
        let s = try #require(Structure(boxedValue(CGRect(x: 1, y: 2, width: 30, height: 40))))
        #expect((s.part(["size", "width"]) as? NSNumber)?.doubleValue == 30)
        #expect((s.part(["origin", "y"]) as? NSNumber)?.doubleValue == 2)
    }

    @Test func replacingAPartKeepsTheRest() throws {
        let s = try #require(Structure(boxedValue(CGSize(width: 10, height: 20))))
        let changed = try #require(s.replacing(["width"], with: NSNumber(value: 99)))
        let unboxed = try #require(Structure(changed.boxed))
        #expect((unboxed.part(["width"]) as? NSNumber)?.doubleValue == 99)
        #expect((unboxed.part(["height"]) as? NSNumber)?.doubleValue == 20)
    }

    #if os(macOS)
    @Test func readsFoundationGeometryValues() throws {
        let point = try #require(Structure(NSValue(point: CGPoint(x: 3, y: 4))))
        #expect((point.part(["x"]) as? NSNumber)?.doubleValue == 3)
        let rect = try #require(Structure(NSValue(rect: CGRect(x: 1, y: 2, width: 30, height: 40))))
        #expect((rect.part(["size", "width"]) as? NSNumber)?.doubleValue == 30)
        let size = try #require(Structure(NSValue(size: CGSize(width: 10, height: 20))))
        let changed = try #require(size.replacing(["width"], with: NSNumber(value: 99)))
        #expect(changed.boxed.sizeValue == CGSize(width: 99, height: 20))
    }
    #endif

    @Test func rejectsOtherValues() {
        #expect(Structure(NSNumber(value: 1)) == nil)
        #expect(Structure(nil) == nil)
        #expect(Structure("text") == nil)
    }
}
