import Foundation
import Testing
@testable import QuartzCorePrivate

@Suite struct DrawablePoolTests {
    private final class Texture {}
    private let key = DrawablePool<Texture>.Key(width: 4, height: 4, format: 80, usage: 4)

    @Test func takesUpToTheLimit() {
        let pool = DrawablePool<Texture>()
        #expect(pool.take(limit: 2, timeout: 0))
        #expect(pool.take(limit: 2, timeout: 0))
        #expect(!pool.take(limit: 2, timeout: 0.05))
        #expect(pool.out == 2)
    }

    @Test func aGivenBackDrawableFreesASlotAndItsTexture() {
        let pool = DrawablePool<Texture>()
        let texture = Texture()
        #expect(pool.take(limit: 1, timeout: 0))
        pool.give(texture, key: key, limit: 3)
        #expect(pool.out == 0)
        #expect(pool.reuse(key) === texture)
        #expect(pool.reuse(key) == nil)
    }

    @Test func texturesOfAnotherKeyAreLetGo() {
        let pool = DrawablePool<Texture>()
        _ = pool.take(limit: 1, timeout: 0)
        pool.give(Texture(), key: key, limit: 3)
        var other = key
        other.width = 8
        #expect(pool.reuse(other) == nil)
        #expect(pool.reuse(key) == nil)
    }

    @Test func aPresentedDrawableComesFreeAfterTheInterval() {
        let pool = DrawablePool<Texture>()
        #expect(pool.take(limit: 1, timeout: 0))
        pool.givePresented(Texture(), key: key, limit: 3, interval: 50_000_000)
        #expect(pool.take(limit: 1, timeout: 0.5))
    }

    @Test func presentedDrawablesAreSpacedOneIntervalApart() {
        let pool = DrawablePool<Texture>()
        for _ in 0..<2 { #expect(pool.take(limit: 2, timeout: 0)) }
        let start = DispatchTime.now().uptimeNanoseconds
        pool.givePresented(nil, key: key, limit: 3, interval: 40_000_000)
        pool.givePresented(nil, key: key, limit: 3, interval: 40_000_000)
        #expect(pool.take(limit: 1, timeout: nil))
        #expect(DispatchTime.now().uptimeNanoseconds - start >= 35_000_000)
    }

    @Test func waitingTakesAnotherThreadsGiveBack() async {
        let pool = DrawablePool<Texture>()
        #expect(pool.take(limit: 1, timeout: 0))
        Task.detached { try? await Task.sleep(nanoseconds: 50_000_000); pool.give(nil, key: DrawablePool<Texture>.Key(width: 1, height: 1, format: 1, usage: 1), limit: 3) }
        #expect(pool.take(limit: 1, timeout: 2))
    }
}
