import CoreGraphics
import Foundation
import Testing
@testable import QuartzCorePrivate

@Suite struct TransformPartTests {
    private let identity: [Double] = [1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1]

    @Test func parsesKeyPaths() {
        #expect(TransformPart("transform.rotation") != nil)
        #expect(TransformPart("transform.rotation.x") != nil)
        #expect(TransformPart("transform.scale") != nil)
        #expect(TransformPart("transform.scale.y") != nil)
        #expect(TransformPart("transform.translation.z") != nil)
        #expect(TransformPart("transform.translation") == nil)
        #expect(TransformPart("transform.rotation.w") == nil)
        #expect(TransformPart("position.x") == nil)
        #expect(TransformPart("transform") == nil)
    }

    @Test func readsTheIdentity() throws {
        #expect(try #require(TransformPart("transform.scale")).read(identity) == 1)
        #expect(try #require(TransformPart("transform.rotation.z")).read(identity) == 0)
        #expect(try #require(TransformPart("transform.translation.x")).read(identity) == 0)
    }

    @Test func translationRoundTrips() throws {
        let part = try #require(TransformPart("transform.translation.y"))
        let t = part.write(42, into: identity)
        #expect(t[13] == 42)
        #expect(part.read(t) == 42)
    }

    @Test func scaleRoundTripsAndKeepsOtherAxes() throws {
        let x = try #require(TransformPart("transform.scale.x"))
        let t = x.write(3, into: identity)
        #expect(x.read(t) == 3)
        #expect(try #require(TransformPart("transform.scale.y")).read(t) == 1)
        let all = try #require(TransformPart("transform.scale")).write(2, into: identity)
        #expect(all[0] == 2 && all[5] == 2 && all[10] == 2)
    }

    @Test(arguments: ["transform.rotation.x", "transform.rotation.y", "transform.rotation.z"])
    func rotationRoundTrips(_ keyPath: String) throws {
        let part = try #require(TransformPart(keyPath))
        let t = part.write(0.7, into: identity)
        #expect(abs(part.read(t) - 0.7) < 1e-9)
    }

    @Test func rotationKeepsTranslation() throws {
        var start = identity
        start[12] = 5; start[13] = 6; start[14] = 7
        let t = try #require(TransformPart("transform.rotation.z")).write(1, into: start)
        #expect(t[12] == 5 && t[13] == 6 && t[14] == 7)
    }
}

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
