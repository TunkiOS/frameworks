import Testing
@testable import CoreVideoPrivate

private enum Wish {
    case plain, edges, row96, aligned
    var edges: Edges { self == .edges ? Edges(left: 3, right: 5, top: 2, bottom: 6) : Edges() }
    var rowAlignment: Int { self == .row96 ? 96 : self == .aligned ? 1024 : 1 }
    var planeAlignment: Int { self == .aligned ? 768 : 1 }
}

/// A format, a width and a height, what is asked for, the length of a row and the size, and the length of a row and the offset of each
/// plane. Zeros stand for a picture there is no memory for. Observed on macOS 27.0 with CVPixelBufferCreate.
private let observed: [(String, Int, Int, Wish, Int, Int, [Int])] = [
    ("BGRA", 1, 1, .plain, 64, 64, []),
    ("BGRA", 1, 1, .edges, 64, 52, []),
    ("BGRA", 1, 1, .row96, 192, 192, []),
    ("BGRA", 1, 1, .aligned, 1024, 1024, []),
    ("BGRA", 33, 17, .plain, 192, 3264, []),
    ("BGRA", 33, 17, .edges, 192, 3252, []),
    ("BGRA", 33, 17, .row96, 192, 3264, []),
    ("BGRA", 33, 17, .aligned, 1024, 17408, []),
    ("BGRA", 100, 50, .plain, 448, 22400, []),
    ("BGRA", 100, 50, .edges, 448, 22388, []),
    ("BGRA", 100, 50, .row96, 576, 28800, []),
    ("BGRA", 100, 50, .aligned, 1024, 51200, []),
    ("BGRA", 1920, 1080, .plain, 7680, 8294400, []),
    ("BGRA", 1920, 1080, .edges, 7744, 8363508, []),
    ("BGRA", 1920, 1080, .row96, 7680, 8294400, []),
    ("BGRA", 1920, 1080, .aligned, 8192, 8847360, []),
    ("BGRA", 7, 130, .plain, 64, 8320, []),
    ("BGRA", 7, 130, .edges, 64, 8308, []),
    ("BGRA", 7, 130, .row96, 192, 24960, []),
    ("BGRA", 7, 130, .aligned, 1024, 133120, []),
    ("24", 1, 1, .plain, 192, 192, []),
    ("24", 1, 1, .edges, 192, 183, []),
    ("24", 1, 1, .row96, 192, 192, []),
    ("24", 1, 1, .aligned, 3072, 3072, []),
    ("24", 33, 17, .plain, 192, 3264, []),
    ("24", 33, 17, .edges, 192, 3255, []),
    ("24", 33, 17, .row96, 192, 3264, []),
    ("24", 33, 17, .aligned, 3072, 52224, []),
    ("24", 100, 50, .plain, 384, 19200, []),
    ("24", 100, 50, .edges, 384, 19191, []),
    ("24", 100, 50, .row96, 384, 19200, []),
    ("24", 100, 50, .aligned, 3072, 153600, []),
    ("2vuy", 33, 17, .plain, 128, 2176, []),
    ("2vuy", 33, 17, .edges, 128, 2168, []),
    ("2vuy", 33, 17, .row96, 192, 3264, []),
    ("2vuy", 33, 17, .aligned, 1024, 17408, []),
    ("2vuy", 100, 50, .plain, 256, 12800, []),
    ("2vuy", 100, 50, .edges, 256, 12792, []),
    ("2vuy", 100, 50, .row96, 384, 19200, []),
    ("2vuy", 100, 50, .aligned, 1024, 51200, []),
    ("v210", 1, 1, .plain, 128, 128, []),
    ("v210", 1, 1, .edges, 128, 112, []),
    ("v210", 1, 1, .row96, 384, 384, []),
    ("v210", 1, 1, .aligned, 1024, 1024, []),
    ("v210", 100, 50, .plain, 384, 19200, []),
    ("v210", 100, 50, .edges, 384, 19184, []),
    ("v210", 100, 50, .row96, 384, 19200, []),
    ("v210", 100, 50, .aligned, 1024, 51200, []),
    ("v210", 1920, 1080, .plain, 5120, 5529600, []),
    ("v210", 1920, 1080, .edges, 5248, 5667824, []),
    ("v210", 1920, 1080, .row96, 5376, 5806080, []),
    ("v210", 1920, 1080, .aligned, 5120, 5529600, []),
    ("RGhA", 1, 1, .plain, 128, 128, []),
    ("RGhA", 1, 1, .edges, 128, 104, []),
    ("RGhA", 1, 1, .row96, 192, 192, []),
    ("RGhA", 1, 1, .aligned, 1024, 1024, []),
    ("RGhA", 100, 50, .plain, 896, 44800, []),
    ("RGhA", 100, 50, .edges, 896, 44776, []),
    ("RGhA", 100, 50, .row96, 960, 48000, []),
    ("RGhA", 100, 50, .aligned, 1024, 51200, []),
    ("RGfA", 1, 1, .plain, 256, 256, []),
    ("RGfA", 1, 1, .edges, 256, 208, []),
    ("RGfA", 1, 1, .row96, 384, 384, []),
    ("RGfA", 1, 1, .aligned, 1024, 1024, []),
    ("RGfA", 33, 17, .plain, 768, 13056, []),
    ("RGfA", 33, 17, .edges, 768, 13008, []),
    ("RGfA", 33, 17, .row96, 768, 13056, []),
    ("RGfA", 33, 17, .aligned, 1024, 17408, []),
    ("L008", 1, 1, .plain, 64, 64, []),
    ("L008", 1, 1, .edges, 64, 61, []),
    ("L008", 1, 1, .row96, 192, 192, []),
    ("L008", 1, 1, .aligned, 1024, 1024, []),
    ("L008", 100, 50, .plain, 128, 6400, []),
    ("L008", 100, 50, .edges, 128, 6397, []),
    ("L008", 100, 50, .row96, 192, 9600, []),
    ("L008", 100, 50, .aligned, 1024, 51200, []),
    ("v216", 100, 50, .plain, 448, 22400, []),
    ("v216", 100, 50, .edges, 448, 22384, []),
    ("v216", 100, 50, .row96, 576, 28800, []),
    ("v216", 100, 50, .aligned, 1024, 51200, []),
    ("v216", 7, 130, .plain, 64, 8320, []),
    ("v216", 7, 130, .edges, 128, 16624, []),
    ("v216", 7, 130, .row96, 192, 24960, []),
    ("v216", 7, 130, .aligned, 1024, 133120, []),
    ("420v", 1, 1, .plain, 1280, 1280, [64, 512, 64, 1024]),
    ("420v", 1, 1, .edges, 2624, 2624, [64, 704, 64, 2176]),
    ("420v", 1, 1, .row96, 3840, 3840, [192, 1536, 192, 3072]),
    ("420v", 1, 1, .aligned, 16384, 16384, [1024, 3072, 1024, 12288]),
    ("420v", 33, 17, .plain, 168, 2856, [64, 512, 64, 2048]),
    ("420v", 33, 17, .edges, 248, 4216, [64, 704, 64, 3200]),
    ("420v", 33, 17, .row96, 500, 8500, [192, 1536, 192, 6144]),
    ("420v", 33, 17, .aligned, 2352, 39984, [1024, 3072, 1024, 27648]),
    ("420v", 100, 50, .plain, 228, 11400, [128, 512, 128, 7680]),
    ("420v", 100, 50, .edges, 268, 13400, [128, 832, 128, 9408]),
    ("420v", 100, 50, .row96, 356, 17800, [192, 1536, 192, 12288]),
    ("420v", 100, 50, .aligned, 1804, 90200, [1024, 3072, 1024, 61440]),
    ("420v", 1920, 1080, .plain, 2884, 3114720, [1920, 512, 1920, 2074112]),
    ("420v", 1920, 1080, .edges, 3000, 3240000, [1984, 4544, 1984, 2161664]),
    ("420v", 1920, 1080, .row96, 2884, 3114720, [1920, 1536, 1920, 2075136]),
    ("420v", 1920, 1080, .aligned, 3076, 3322080, [2048, 3072, 2048, 2214912]),
    ("420v", 7, 130, .plain, 108, 14040, [64, 512, 64, 9216]),
    ("420v", 7, 130, .edges, 116, 15080, [64, 704, 64, 10368]),
    ("420v", 7, 130, .row96, 316, 41080, [192, 1536, 192, 27648]),
    ("420v", 7, 130, .aligned, 1648, 214240, [1024, 3072, 1024, 144384]),
    ("422f", 33, 17, .plain, 212, 3604, [64, 512, 64, 2048]),
    ("422f", 33, 17, .edges, 308, 5236, [64, 704, 64, 3264]),
    ("422f", 33, 17, .row96, 636, 10812, [192, 1536, 192, 6144]),
    ("422f", 33, 17, .aligned, 3072, 52224, [1024, 3072, 1024, 27648]),
    ("422f", 100, 50, .plain, 300, 15000, [128, 512, 128, 7680]),
    ("422f", 100, 50, .edges, 352, 17600, [128, 832, 128, 9536]),
    ("422f", 100, 50, .row96, 464, 23200, [192, 1536, 192, 12288]),
    ("422f", 100, 50, .aligned, 2376, 118800, [1024, 3072, 1024, 61440]),
    ("y420", 33, 17, .plain, 228, 3876, [64, 512, 64, 2048, 64, 3072]),
    ("y420", 33, 17, .edges, 336, 5712, [64, 704, 64, 3200, 64, 4736]),
    ("y420", 33, 17, .row96, 680, 11560, [192, 1536, 192, 6144, 192, 9216]),
    ("y420", 33, 17, .aligned, 3072, 52224, [1024, 3072, 1024, 27648, 1024, 39936]),
    ("y420", 100, 50, .plain, 232, 11600, [128, 512, 64, 7680, 64, 9728]),
    ("y420", 100, 50, .edges, 280, 14000, [128, 832, 64, 9344, 64, 11904]),
    ("y420", 100, 50, .row96, 480, 24000, [192, 1536, 192, 12288, 192, 18432]),
    ("y420", 100, 50, .aligned, 2420, 121000, [1024, 3072, 1024, 61440, 1024, 92160]),
    ("y420", 1920, 1080, .plain, 2884, 3114720, [1920, 512, 960, 2074112, 960, 2592768]),
    ("y420", 1920, 1080, .edges, 3032, 3274560, [1984, 4544, 1024, 2160704, 1024, 2718272]),
    ("y420", 1920, 1080, .row96, 2884, 3114720, [1920, 1536, 960, 2075136, 960, 2594304]),
    ("y420", 1920, 1080, .aligned, 3076, 3322080, [2048, 3072, 1024, 2214912, 1024, 2767872]),
    ("v0a8", 100, 50, .plain, 372, 18600, [128, 512, 128, 7680, 128, 11264]),
    ("v0a8", 100, 50, .edges, 444, 22200, [128, 832, 128, 9408, 128, 14144]),
    ("v0a8", 100, 50, .row96, 584, 29200, [192, 1536, 192, 12288, 192, 18432]),
    ("v0a8", 100, 50, .aligned, 2992, 149600, [1024, 3072, 1024, 61440, 1024, 92160]),
    ("x420", 100, 50, .plain, 444, 22200, [256, 512, 256, 14848]),
    ("x420", 100, 50, .edges, 516, 25800, [256, 1088, 256, 17728]),
    ("x420", 100, 50, .row96, 676, 33800, [384, 1536, 384, 23040]),
    ("x420", 100, 50, .aligned, 1804, 90200, [1024, 3072, 1024, 61440]),
    ("x420", 1920, 1080, .plain, 5764, 6225120, [3840, 512, 3840, 4147712]),
    ("x420", 1920, 1080, .edges, 5904, 6376320, [3904, 8384, 3904, 4252544]),
    ("x420", 1920, 1080, .row96, 5764, 6225120, [3840, 1536, 3840, 4148736]),
    ("x420", 1920, 1080, .aligned, 6148, 6639840, [4096, 3072, 4096, 4426752]),
    ("s4as", 100, 50, .plain, 1088, 54400, [256, 512, 448, 14848, 256, 39936]),
    ("s4as", 100, 50, .edges, 1264, 63200, [256, 1088, 448, 18368, 256, 47168]),
    ("s4as", 100, 50, .row96, 1536, 76800, [384, 1536, 576, 23040, 384, 55296]),
    ("s4as", 100, 50, .aligned, 3544, 177200, [1024, 3072, 1024, 61440, 1024, 119808]),
    ("bgg4", 2, 2, .plain, 64, 128, []),
    ("bgg4", 2, 2, .edges, 64, 122, []),
    ("bgg4", 2, 2, .row96, 192, 384, []),
    ("bgg4", 2, 2, .aligned, 1024, 2048, []),
    ("bgg4", 100, 50, .plain, 256, 12800, []),
    ("bgg4", 100, 50, .edges, 256, 12794, []),
    ("bgg4", 100, 50, .row96, 384, 19200, []),
    ("bgg4", 100, 50, .aligned, 1024, 51200, []),
    ("b3a8", 100, 50, .plain, 656, 32800, [448, 512, 128, 25600]),
    ("b3a8", 100, 50, .edges, 760, 38000, [448, 1472, 128, 30016]),
    ("b3a8", 100, 50, .row96, 892, 44600, [576, 1536, 192, 33792]),
    ("b3a8", 100, 50, .aligned, 2376, 118800, [1024, 3072, 1024, 61440]),
]

func format(_ name: String) throws -> PixelFormat {
    let code = UInt32(name).map { PixelFormatCode($0) } ?? PixelFormatCode(stringLiteral: name)
    return try #require(PixelFormat.standard.first { $0.code == code })
}

@Test func layouts() throws {
    for (name, width, height, wish, row, size, planes) in observed {
        let layout = try? BufferLayout(format(name), width: width, height: height, edges: wish.edges, rowAlignment: wish.rowAlignment,
                                       planeAlignment: wish.planeAlignment)
        #expect(layout?.bytesPerRow ?? 0 == row, "\(name) \(width)x\(height) \(wish)")
        #expect(layout?.dataSize ?? 0 == size, "\(name) \(width)x\(height) \(wish)")
        guard let layout else { continue }
        #expect(!layout.isPlanar || layout.planes.flatMap { [$0.bytesPerRow, $0.offset] } == planes, "\(name) \(width)x\(height) \(wish)")
    }
}

@Test func everyRowIsInMemoryAndNoPlaneInAnother() throws {
    for format in PixelFormat.standard {
        for (width, height) in [(2, 2), (6, 4), (34, 18), (641, 482)] {
            for edges in [Edges(), Edges(left: 3, right: 5, top: 2, bottom: 6), Edges(left: 1, right: 1, top: 1, bottom: 1)] {
                let layout = try BufferLayout(format, width: width, height: height, edges: edges)
                var end = layout.header.count
                for plane in layout.planes {
                    let first = plane.offset - plane.edges.top * plane.bytesPerRow - plane.edges.left * plane.bytesPerBlock
                    #expect(first >= end, "\(format.code.text)")
                    #expect((plane.edges.left + plane.blocks + plane.edges.right) * plane.bytesPerBlock <= plane.bytesPerRow, "\(format.code.text)")
                    end = first + (plane.edges.top + plane.rows + plane.edges.bottom) * plane.bytesPerRow
                }
                #expect(end <= layout.allocationSize, "\(format.code.text) \(width)x\(height)")
            }
        }
    }
}

@Test func headersTellWhereThePlanesAre() throws {
    let layout = try BufferLayout(format("420v"), width: 100, height: 50)
    #expect(layout.header == [0, 0, 2, 0, 0, 0, 0, 128, 0, 0, 30, 0, 0, 0, 0, 128])
    #expect(try BufferLayout(format("BGRA"), width: 100, height: 50).header.isEmpty)
}

@Test func impossibleLayouts() throws {
    let bgra = try format("BGRA")
    #expect(throws: LayoutError.badSize) { try BufferLayout(bgra, width: 0, height: 1) }
    #expect(throws: LayoutError.badSize) { try BufferLayout(bgra, width: 1, height: -1) }
    #expect(throws: LayoutError.impossible) { try BufferLayout(bgra, width: 1, height: 1, edges: Edges(left: -1)) }
    #expect(throws: LayoutError.impossible) { try BufferLayout(bgra, width: 1, height: 1, rowAlignment: -1) }
    #expect(throws: LayoutError.impossible) { try BufferLayout(bgra, width: .max, height: .max) }
    #expect(throws: LayoutError.impossible) { try BufferLayout(bgra, width: 1 << 33, height: 1 << 33) }
    #expect(throws: LayoutError.impossible) { try BufferLayout(format("bgg4"), width: 4, height: 3) }
    #expect(throws: LayoutError.impossible) {
        try BufferLayout(PixelFormat("none", [], component: nil, pixel: PlaneFormat(bits: 0)), width: 1, height: 1)
    }
}

@Test func edgesRepeatTheOutermostPixels() throws {
    var layout = try BufferLayout(format("L008"), width: 3, height: 2, edges: Edges(left: 2, right: 1, top: 1, bottom: 2)).planes[0]
    layout.bytesPerRow = 8
    var memory = [UInt8](repeating: 0, count: 5 * 8)
    memory[10...12] = [1, 2, 3]
    memory[18...20] = [4, 5, 6]
    memory.withUnsafeMutableBytes { layout.fillEdges(around: $0.baseAddress! + 10) }
    let rows = stride(from: 0, to: 40, by: 8).map { Array(memory[$0..<$0 + 6]) }
    #expect(rows == [[1, 1, 1, 2, 3, 3], [1, 1, 1, 2, 3, 3], [4, 4, 4, 5, 6, 6], [4, 4, 4, 5, 6, 6], [4, 4, 4, 5, 6, 6]])
}
