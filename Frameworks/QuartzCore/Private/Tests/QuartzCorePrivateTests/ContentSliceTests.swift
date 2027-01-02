import Testing
@testable import QuartzCorePrivate

// The middles of a row of six pixels, as the system's layers show them at several widths.
private func parts(_ start: Double, _ length: Double, scale: Double = 1, over width: Double) -> [[Double]] {
    ContentSlice.slices(center: (start / 6, length / 6), pixels: 6, scale: scale, over: (10, width)).map {
        [$0.source.start, $0.source.length, $0.target.start, $0.target.length].map { ($0 * 1000).rounded() / 1000 }
    }
}

@Test func contentSlicesKeepTheEnds() {
    #expect(parts(1, 3, over: 12) == [[0, 1, 10, 1], [1, 3, 11, 9], [4, 2, 20, 2]])
    #expect(parts(1, 3, scale: 2, over: 12) == [[0, 1, 10, 0.5], [1, 3, 10.5, 10.5], [4, 2, 21, 1]])
    #expect(parts(0, 6, over: 12) == [[0, 6, 10, 12]])
    #expect(parts(0, 3, over: 12) == [[0, 3, 10, 9], [3, 3, 19, 3]])
    #expect(parts(3, 3, over: 12) == [[0, 3, 10, 3], [3, 3, 13, 9]])
}

@Test func contentSlicesWithoutRoomOrMiddle() {
    // Three points for three pixels at the ends leave nothing for the middle, and two are shared.
    #expect(parts(1, 3, over: 3) == [[0, 1, 10, 1], [4, 2, 11, 2]])
    #expect(parts(1, 3, over: 1.5) == [[0, 1, 10, 0.5], [4, 2, 10.5, 1]])
    #expect(parts(3, 0, over: 12) == [[0, 3, 10, 3], [2.99, 0.02, 13, 6], [3, 3, 19, 3]])
    // A middle that reaches past the image ends with it.
    #expect(parts(2, 6, over: 12) == [[0, 2, 10, 2], [2, 4, 12, 10]])
    #expect(parts(1, 3, over: 0).isEmpty)
}
