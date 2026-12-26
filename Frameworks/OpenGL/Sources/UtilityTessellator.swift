import OpenGLPrivate

/// What a `GLUtesselator` points to.
private final class TessellatorObject {
    enum State { case idle, polygon, contour }

    var tessellator = Tessellator()
    var tolerance = 0.0
    var callbacks: [UInt32: Callback] = [:]
    var state = State.idle
    var contours: [[Tessellator.Vertex]] = []
    /// What the program knows the polygon by.
    var polygon: UnsafeMutableRawPointer?

    static func at(_ object: UnsafeRawPointer?) -> TessellatorObject? {
        object.map { Unmanaged<TessellatorObject>.fromOpaque($0).takeUnretainedValue() }
    }

    typealias Pointer = UnsafeMutableRawPointer

    /// The function for one of the numbers of GLU, or the one of the same purpose that gets the polygon too.
    private func call(_ which: UInt32, plain: (Callback) -> Void, withPolygon: (Callback) -> Void) {
        if let callback = callbacks[which + 6] { withPolygon(callback) } else if let callback = callbacks[which] { plain(callback) }
    }

    func fail(_ code: Int32) {
        let code = UInt32(bitPattern: code)
        call(100103) { unsafeBitCast($0, to: (@convention(c) (UInt32) -> Void).self)(code) } withPolygon: {
            unsafeBitCast($0, to: (@convention(c) (UInt32, Pointer?) -> Void).self)(code, polygon)
        }
    }

    /// Goes on as if the program had made the calls that are missing, after an error for each.
    func reach(_ wanted: State) {
        while state != wanted {
            switch (state, wanted) {
            case (.idle, _): fail(100151); beginPolygon(nil)
            case (.polygon, .contour): fail(100152); beginContour()
            case (.polygon, _): fail(100153); endPolygon()
            case (.contour, _): fail(100154); state = .polygon
            }
        }
    }

    func beginPolygon(_ data: Pointer?) {
        reach(.idle)
        (state, contours, polygon) = (.polygon, [], data)
    }

    func beginContour() {
        reach(.polygon)
        contours.append([])
        state = .contour
    }

    func endContour() {
        reach(.contour)
        state = .polygon
    }

    func endPolygon() {
        reach(.polygon)
        state = .idle
        let contours = contours
        self.contours = []
        tessellator.hasEdgeFlags = callbacks[100104] != nil || callbacks[100110] != nil
        do {
            let hasCombine = callbacks[100105] != nil || callbacks[100111] != nil
            for step in try tessellator.tessellate(contours, combine: hasCombine ? combine : nil) { send(step) }
        } catch { fail(100156) }
        polygon = nil
    }

    private func combine(_ place: [Double], _ from: [(data: Int, weight: Float)]) -> Int {
        var place = place, made: Pointer?
        var data: [Pointer?] = from.map { Pointer(bitPattern: $0.data) }, weights = from.map(\.weight)
        while data.count < 4 { data.append(nil); weights.append(0) }
        typealias Combine = @convention(c) (UnsafeMutablePointer<Double>, UnsafeMutablePointer<Pointer?>, UnsafeMutablePointer<Float>, UnsafeMutablePointer<Pointer?>) -> Void
        typealias CombineData = @convention(c) (UnsafeMutablePointer<Double>, UnsafeMutablePointer<Pointer?>, UnsafeMutablePointer<Float>, UnsafeMutablePointer<Pointer?>, Pointer?) -> Void
        call(100105) { unsafeBitCast($0, to: Combine.self)(&place, &data, &weights, &made) } withPolygon: {
            unsafeBitCast($0, to: CombineData.self)(&place, &data, &weights, &made, polygon)
        }
        return Int(bitPattern: made)
    }

    private func send(_ step: Tessellator.Output) {
        switch step {
        case .begin(let mode):
            call(100100) { unsafeBitCast($0, to: (@convention(c) (UInt32) -> Void).self)(mode.rawValue) } withPolygon: {
                unsafeBitCast($0, to: (@convention(c) (UInt32, Pointer?) -> Void).self)(mode.rawValue, polygon)
            }
        case .vertex(let data):
            let data = Pointer(bitPattern: data)
            call(100101) { unsafeBitCast($0, to: (@convention(c) (Pointer?) -> Void).self)(data) } withPolygon: {
                unsafeBitCast($0, to: (@convention(c) (Pointer?, Pointer?) -> Void).self)(data, polygon)
            }
        case .edgeFlag(let isEdge):
            let flag: UInt8 = isEdge ? 1 : 0
            call(100104) { unsafeBitCast($0, to: (@convention(c) (UInt8) -> Void).self)(flag) } withPolygon: {
                unsafeBitCast($0, to: (@convention(c) (UInt8, Pointer?) -> Void).self)(flag, polygon)
            }
        case .end:
            call(100102) { $0() } withPolygon: { unsafeBitCast($0, to: (@convention(c) (Pointer?) -> Void).self)(polygon) }
        }
    }
}

/// Makes an object that cuts polygons of any shape into triangles.
@_cdecl("gluNewTess") public func newTessellator() -> UnsafeMutableRawPointer? { Unmanaged.passRetained(TessellatorObject()).toOpaque() }
/// `gluNewTess` for a context.
@_cdecl("gluNewTessCTX") public func newTessellator(_ context: OpaquePointer?) -> UnsafeMutableRawPointer? { newTessellator() }

/// Gives up the object.
@_cdecl("gluDeleteTess") public func deleteTessellator(_ object: UnsafeRawPointer?) {
    guard let object else { return }
    if let tessellator = TessellatorObject.at(object), tessellator.state != .idle {
        // What was begun isn't finished, only told.
        tessellator.fail(100153)
    }
    Unmanaged<TessellatorObject>.fromOpaque(object).release()
}

/// Has a function called with a part of the result, or with an error.
@_cdecl("gluTessCallback") public func tessellatorCallback(_ object: UnsafeRawPointer?, _ which: UInt32, _ callback: (@convention(c) () -> Void)?) {
    guard let object = TessellatorObject.at(object) else { return }
    if (100100...100111).contains(which) { object.callbacks[which] = callback } else { object.fail(UtilityError.enumerant.rawValue) }
}

/// Changes what is inside, whether only outlines come, or how close vertices may be.
@_cdecl("gluTessProperty") public func setTessellatorProperty(_ object: UnsafeRawPointer?, _ which: UInt32, _ value: Double) {
    guard let object = TessellatorObject.at(object) else { return }
    switch which {
    case 100140:
        guard let number = UInt32(exactly: value) else { return object.fail(UtilityError.value.rawValue) }
        if let rule = Tessellator.Rule(rawValue: Int32(truncatingIfNeeded: number)) {
            object.tessellator.rule = rule
        } else {
            // QUIRK: a whole number that is no rule is taken for GLU_TESS_BOUNDARY_ONLY, without an error. Observed on macOS 27.0 with
            // gluTessProperty and gluGetTessProperty; pinned by TestTessellator in Tests/main.m.
            object.tessellator.isBoundaryOnly = number != 0
        }
    case 100141: object.tessellator.isBoundaryOnly = value != 0
    case 100142:
        guard value >= 0, value <= 1 else { return object.fail(UtilityError.value.rawValue) }
        object.tolerance = value
    default: object.fail(UtilityError.enumerant.rawValue)
    }
}

/// A setting of the object.
@_cdecl("gluGetTessProperty") public func tessellatorProperty(_ object: UnsafeRawPointer?, _ which: UInt32, _ value: UnsafeMutablePointer<Double>) {
    guard let object = TessellatorObject.at(object) else { return }
    value.pointee = 0
    switch which {
    case 100140: value.pointee = Double(object.tessellator.rule.rawValue)
    case 100141: value.pointee = object.tessellator.isBoundaryOnly ? 1 : 0
    case 100142: value.pointee = object.tolerance
    default: object.fail(UtilityError.enumerant.rawValue)
    }
}

/// Has polygons face a direction. All zeros has it found from the contours.
@_cdecl("gluTessNormal") public func tessellatorNormal(_ object: UnsafeRawPointer?, _ x: Double, _ y: Double, _ z: Double) {
    TessellatorObject.at(object)?.tessellator.normal = [x, y, z]
}

/// Begins a polygon, which the functions get as `data`.
@_cdecl("gluTessBeginPolygon") public func beginPolygon(_ object: UnsafeRawPointer?, _ data: UnsafeMutableRawPointer?) { TessellatorObject.at(object)?.beginPolygon(data) }

/// Begins a contour of the polygon.
@_cdecl("gluTessBeginContour") public func beginContour(_ object: UnsafeRawPointer?) { TessellatorObject.at(object)?.beginContour() }

/// Adds a vertex to the contour, which the functions get as `data`.
@_cdecl("gluTessVertex") public func addVertex(_ object: UnsafeRawPointer?, _ place: UnsafePointer<Double>, _ data: UnsafeMutableRawPointer?) {
    guard let object = TessellatorObject.at(object) else { return }
    object.reach(.contour)
    let most = 1e150
    let given = [place[0], place[1], place[2]], fitted = given.map { min(max($0, -most), most) }
    if fitted != given { object.fail(100155) }
    object.contours[object.contours.count - 1].append(Tessellator.Vertex(fitted, data: Int(bitPattern: data)))
}

/// Ends the contour.
@_cdecl("gluTessEndContour") public func endContour(_ object: UnsafeRawPointer?) { TessellatorObject.at(object)?.endContour() }

/// Ends the polygon, and calls the functions with what it is made of.
@_cdecl("gluTessEndPolygon") public func endPolygon(_ object: UnsafeRawPointer?) { TessellatorObject.at(object)?.endPolygon() }

/// Begins a polygon and its first contour.
@_cdecl("gluBeginPolygon") public func beginOldPolygon(_ object: UnsafeRawPointer?) {
    beginPolygon(object, nil)
    beginContour(object)
}

/// Begins the next contour. Which kind it is comes from its direction.
@_cdecl("gluNextContour") public func nextContour(_ object: UnsafeRawPointer?, _ kind: UInt32) {
    endContour(object)
    beginContour(object)
}

/// Ends the last contour and the polygon.
@_cdecl("gluEndPolygon") public func endOldPolygon(_ object: UnsafeRawPointer?) {
    endContour(object)
    endPolygon(object)
}
