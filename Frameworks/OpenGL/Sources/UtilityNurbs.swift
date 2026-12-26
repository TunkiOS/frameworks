@_implementationOnly import OpenGLEngine
import OpenGLPrivate

/// What a `GLUnurbs` points to.
private final class NurbsObject {
    /// A context to draw in, if it isn't the current one.
    let context: OpaquePointer?
    var callbacks: [UInt32: Callback] = [:]
    var data: UnsafeMutableRawPointer?

    var sampling = Sampling()
    var display = Patch.Display.fill
    var isCulling = false
    /// Whether the matrices are those of OpenGL, and those that are used if not.
    var loadsMatrices = true
    var matrices: Projection?
    /// Whether the program gets what is drawn.
    var givesShapes = false

    var curves: [MapKind: SplineCurve]?
    var surfaces: [MapKind: SplineSurface]?
    var trims: [[Patch.Place]] = []
    var trim: [Patch.Place]?

    init(_ context: OpaquePointer?) { self.context = context }

    static func at(_ object: UnsafeRawPointer?) -> NurbsObject? {
        object.map { Unmanaged<NurbsObject>.fromOpaque($0).takeUnretainedValue() }
    }

    func fail(_ error: SplineError) { call(callbacks[100103], error: error.rawValue) }

    func attempt(_ body: () throws(SplineError) -> Void) { do { try body() } catch { fail(error) } }

    // MARK: What is drawn

    private typealias Numbers = UnsafePointer<Float>

    /// Gives numbers to one of the functions, or to the one of the same purpose that gets the data too.
    private func give(_ which: UInt32, _ numbers: [Double]) {
        let floats = numbers.map { Float($0) }
        if let callback = callbacks[which + 6] {
            unsafeBitCast(callback, to: (@convention(c) (Numbers, UnsafeMutableRawPointer?) -> Void).self)(floats, data)
        } else if let callback = callbacks[which] {
            unsafeBitCast(callback, to: (@convention(c) (Numbers) -> Void).self)(floats)
        }
    }

    private func begin(_ mode: Primitive.Mode) {
        guard givesShapes else { return glBegin(mode.rawValue) }
        if let callback = callbacks[100170] {
            unsafeBitCast(callback, to: (@convention(c) (UInt32, UnsafeMutableRawPointer?) -> Void).self)(mode.rawValue, data)
        } else if let callback = callbacks[100164] {
            unsafeBitCast(callback, to: (@convention(c) (UInt32) -> Void).self)(mode.rawValue)
        }
    }

    private func end() {
        guard givesShapes else { return glEnd() }
        if let callback = callbacks[100175] {
            unsafeBitCast(callback, to: (@convention(c) (UnsafeMutableRawPointer?) -> Void).self)(data)
        } else { callbacks[100169]?() }
    }

    /// One value of a map. Vertices of four numbers are divided for the program, which gets three.
    private func send(_ kind: MapKind, _ value: [Double]) {
        switch kind {
        case .color: givesShapes ? give(100167, value) : glColor4dv(value)
        case .index: if !givesShapes { glIndexdv(value) }
        case .normal: givesShapes ? give(100166, value) : glNormal3dv(value)
        case .texture1, .texture2, .texture3, .texture4:
            givesShapes ? give(100168, value) : glTexCoord4dv(value + [0, 0, 0, 1][value.count...])
        case .vertex3: givesShapes ? give(100165, value) : glVertex3dv(value)
        case .vertex4: givesShapes ? give(100165, value.prefix(3).map { $0 / value[3] }) : glVertex4dv(value)
        }
    }

    private static let before: [MapKind] = [.color, .index, .texture1, .texture2, .texture3, .texture4]

    /// The sampling with the matrices of now.
    private var currentSampling: Sampling {
        var sampling = sampling
        sampling.projection = matrices
        if loadsMatrices, !givesShapes {
            var model = [Double](repeating: 0, count: 16), projection = model, view = [Int32](repeating: 0, count: 4)
            glGetDoublev(0x0BA6, &model)
            glGetDoublev(0x0BA7, &projection)
            glGetIntegerv(0x0BA2, &view)
            if model.contains(where: { $0 != 0 }) { sampling.projection = Projection(model: model, projection: projection, view: view) }
        }
        return sampling
    }

    func drawCurve(_ maps: [MapKind: SplineCurve]) throws(SplineError) {
        // What is said first when nothing that can be drawn came. Observed on macOS 27.0.
        guard let shape = maps[.vertex3] ?? maps[.vertex4], let kind: MapKind = maps[.vertex3] != nil ? .vertex3 : .vertex4 else { throw .noCurve }
        within(context) {
            let sampling = currentSampling
            for (from, to) in zip(shape.knots.pieces, shape.knots.pieces.dropFirst()) {
                let count = sampling.count(length: to - from, steps: sampling.stepsU, control: shape.points, isCurve: true)
                begin(.lineStrip)
                for place in Patch.places(from: from, to: to, count: count) {
                    for other in Self.before + [.normal] { if let map = maps[other] { send(other, map.value(at: place)) } }
                    send(kind, shape.value(at: place))
                }
                end()
            }
        }
    }

    func drawSurface(_ maps: [MapKind: SplineSurface]) throws(SplineError) {
        guard let shape = maps[.vertex3] ?? maps[.vertex4] else { throw .noSurface }
        let kind: MapKind = maps[.vertex3] != nil ? .vertex3 : .vertex4
        let triangles = trims.isEmpty ? nil : try Self.region(trims)
        within(context) {
            let sampling = currentSampling
            // The program always gets normals, and OpenGL those that it is asked for.
            let makesNormals = maps[.normal] == nil && (givesShapes || glIsEnabled(0x0D80) != 0)
            let columns = (0..<shape.v.pointCount).map { index in shape.points.map { $0[index] } }
            func most(_ rows: [[[Double]]], _ length: Double, _ steps: Double) -> Int {
                rows.map { sampling.count(length: length, steps: steps, control: $0, isCurve: false) }.max() ?? 1
            }
            for (left, right) in zip(shape.u.pieces, shape.u.pieces.dropFirst()) {
                let u = Patch.places(from: left, to: right, count: most(columns, right - left, sampling.stepsU))
                for (low, high) in zip(shape.v.pieces, shape.v.pieces.dropFirst()) {
                    let v = Patch.places(from: low, to: high, count: most(shape.points, high - low, sampling.stepsV))
                    let patch = Patch(u: u, v: v)
                    for primitive in triangles.map({ patch.primitives(display, inside: $0) }) ?? patch.primitives(display) {
                        begin(primitive.mode)
                        for place in primitive.places {
                            for other in Self.before { if let map = maps[other] { send(other, map.value(at: place).value) } }
                            if let map = maps[.normal] { send(.normal, map.value(at: place).value) } else if makesNormals { send(.normal, shape.normal(at: place)) }
                            send(kind, shape.value(at: place).value)
                        }
                        end()
                    }
                }
            }
        }
    }

    /// What is inside of the trimming curves, as triangles.
    private static func region(_ trims: [[Patch.Place]]) throws(SplineError) -> [[Patch.Place]] {
        var places = trims.flatMap { $0 }, next = 0
        let contours = trims.map { trim in
            trim.map { place in
                defer { next += 1 }
                return Tessellator.Vertex([place.u, place.v, 0], data: next)
            }
        }
        var tessellator = Tessellator()
        tessellator.normal = [0, 0, 1]
        tessellator.hasEdgeFlags = true                    // which has it give triangles only
        let steps: [Tessellator.Output]
        do {
            steps = try tessellator.tessellate(contours) { place, _ in
                places.append((place[0], place[1]))
                return places.count - 1
            }
        } catch { throw .crossingTrim }
        let corners = steps.compactMap { step -> Patch.Place? in if case .vertex(let index) = step { places[index] } else { nil } }
        return stride(from: 0, to: corners.count, by: 3).map { Array(corners[$0..<$0 + 3]) }
    }
}

private func floats(_ start: UnsafePointer<Float>, _ count: Int) -> [Double] { (0..<count).map { Double(start[$0]) } }

/// Makes an object that draws curves and surfaces of control points.
@_cdecl("gluNewNurbsRenderer") public func newNurbs() -> UnsafeMutableRawPointer? { newNurbs(nil) }
/// `gluNewNurbsRenderer` for a context, in which the object draws.
@_cdecl("gluNewNurbsRendererCTX") public func newNurbs(_ context: OpaquePointer?) -> UnsafeMutableRawPointer? {
    Unmanaged.passRetained(NurbsObject(context)).toOpaque()
}

/// Gives up the object.
@_cdecl("gluDeleteNurbsRenderer") public func deleteNurbs(_ object: UnsafeRawPointer?) {
    if let object { Unmanaged<NurbsObject>.fromOpaque(object).release() }
}

/// Has a function called with a part of the result, or with an error.
@_cdecl("gluNurbsCallback") public func nurbsCallback(_ object: UnsafeRawPointer?, _ which: UInt32, _ callback: (@convention(c) () -> Void)?) {
    guard let object = NurbsObject.at(object) else { return }
    if which == 100103 || (100164...100175).contains(which) { object.callbacks[which] = callback } else {
        call(object.callbacks[100103], error: UtilityError.enumerant.rawValue)
    }
}

/// What functions get beside a part of the result.
@_cdecl("gluNurbsCallbackData") public func nurbsCallbackData(_ object: UnsafeRawPointer?, _ data: UnsafeMutableRawPointer?) { NurbsObject.at(object)?.data = data }
/// The former name of `gluNurbsCallbackData`.
@_cdecl("gluNurbsCallbackDataEXT") public func nurbsCallbackDataEXT(_ object: UnsafeRawPointer?, _ data: UnsafeMutableRawPointer?) { nurbsCallbackData(object, data) }

/// Changes how finely, and in what way, curves and surfaces are drawn.
@_cdecl("gluNurbsProperty") public func setNurbsProperty(_ object: UnsafeRawPointer?, _ which: UInt32, _ value: Float) {
    guard let object = NurbsObject.at(object) else { return }
    func refuse(_ error: UtilityError) { call(object.callbacks[100103], error: error.rawValue) }
    let number = Double(value), choice = Int32(exactly: value.rounded()) ?? 0
    switch which {
    case 100200: object.loadsMatrices = value != 0
    case 100201: object.isCulling = value != 0
    case 100202: object.sampling.parametricTolerance = number
    case 100203: object.sampling.tolerance = number
    case 100204:
        guard let display = Patch.Display(rawValue: choice) else { return refuse(.enumerant) }
        object.display = display
    case 100205:
        guard let method = Sampling.Method(rawValue: choice) else { return refuse(.enumerant) }
        object.sampling.method = method
    case 100206: object.sampling.stepsU = number
    case 100207: object.sampling.stepsV = number
    case 100160:
        guard choice == 100161 || choice == 100162 else { return refuse(.enumerant) }
        object.givesShapes = choice == 100161
    default: refuse(.enumerant)
    }
}

/// A setting of the object. Nothing happens for one that there isn't.
@_cdecl("gluGetNurbsProperty") public func nurbsProperty(_ object: UnsafeRawPointer?, _ which: UInt32, _ value: UnsafeMutablePointer<Float>) {
    guard let object = NurbsObject.at(object) else { return }
    switch which {
    case 100200: value.pointee = object.loadsMatrices ? 1 : 0
    case 100201: value.pointee = object.isCulling ? 1 : 0
    case 100202: value.pointee = Float(object.sampling.parametricTolerance)
    case 100203: value.pointee = Float(object.sampling.tolerance)
    case 100204: value.pointee = Float(object.display.rawValue)
    case 100205: value.pointee = Float(object.sampling.method.rawValue)
    case 100206: value.pointee = Float(object.sampling.stepsU)
    case 100207: value.pointee = Float(object.sampling.stepsV)
    case 100160: value.pointee = object.givesShapes ? 100161 : 100162
    default: call(object.callbacks[100103], error: UtilityError.enumerant.rawValue)
    }
}

/// The matrices and the view by which lengths in pixels are known, when they aren't OpenGL's.
@_cdecl("gluLoadSamplingMatrices") public func loadSamplingMatrices(_ object: UnsafeRawPointer?, _ model: UnsafePointer<Float>, _ projection: UnsafePointer<Float>, _ view: UnsafePointer<Int32>) {
    NurbsObject.at(object)?.matrices = Projection(model: floats(model, 16), projection: floats(projection, 16), view: (0..<4).map { view[$0] })
}

/// Begins a curve.
@_cdecl("gluBeginCurve") public func beginCurve(_ object: UnsafeRawPointer?) {
    guard let object = NurbsObject.at(object) else { return }
    if object.curves != nil {
        object.fail(.curveNotEnded)
        endCurve(Unmanaged.passUnretained(object).toOpaque())
    }
    object.curves = [:]
}

/// Ends a curve, and draws it.
@_cdecl("gluEndCurve") public func endCurve(_ object: UnsafeRawPointer?) {
    guard let object = NurbsObject.at(object) else { return }
    object.attempt { () throws(SplineError) in
        guard let curves = object.curves else { throw .curveNotBegun }
        object.curves = nil
        try object.drawCurve(curves)
    }
}

/// Gives a curve its control points, of vertices, colors, normals or texture coordinates, or a trim a curve.
@_cdecl("gluNurbsCurve") public func nurbsCurve(_ object: UnsafeRawPointer?, _ knotCount: Int32, _ knots: UnsafePointer<Float>, _ stride: Int32, _ control: UnsafePointer<Float>?, _ order: Int32, _ type: UInt32) {
    guard let object = NurbsObject.at(object) else { return }
    object.attempt { () throws(SplineError) in
        guard order >= 1, order <= Knots.highestOrder else { throw .order }
        guard knotCount >= 0 else { throw .negativeCount }
        guard stride >= 0 else { throw .negativeStride }
        let line = try Knots(floats(knots, Int(knotCount)), order: Int(order))
        guard let control else { throw .noControlPoints }
        func curve(_ count: Int) -> SplineCurve {
            SplineCurve(knots: line, points: (0..<line.pointCount).map { floats(control + $0 * Int(stride), count) })
        }
        if type == 100210 || type == 100211 {
            guard object.trim != nil else { throw .noTrim }
            let curve = curve(type == 100210 ? 2 : 3)
            for (from, to) in zip(line.pieces, line.pieces.dropFirst()) {
                // Trims are as fine as the surface could need them, unless they are straight.
                for place in Patch.places(from: from, to: to, count: order == 2 ? 1 : 32) {
                    let point = curve.value(at: place), w = point.count == 3 ? point[2] : 1
                    object.trim!.append((point[0] / w, point[1] / w))
                }
            }
            return
        }
        guard let kind = MapKind(type: type, isSurface: false) else { throw .type }
        // Without a beginning and an end, one call is a curve.
        guard object.curves != nil else { return try object.drawCurve([kind: curve(kind.count)]) }
        guard object.curves![kind] == nil else { throw .repeatedCurve }
        object.curves![kind] = curve(kind.count)
    }
}

/// Begins a surface.
@_cdecl("gluBeginSurface") public func beginSurface(_ object: UnsafeRawPointer?) {
    guard let object = NurbsObject.at(object) else { return }
    if object.surfaces != nil {
        object.fail(.surfaceNotEnded)
        endSurface(Unmanaged.passUnretained(object).toOpaque())
    }
    (object.surfaces, object.trims) = ([:], [])
}

/// Ends a surface, and draws it.
@_cdecl("gluEndSurface") public func endSurface(_ object: UnsafeRawPointer?) {
    guard let object = NurbsObject.at(object) else { return }
    object.attempt { () throws(SplineError) in
        guard let surfaces = object.surfaces else { throw .surfaceNotBegun }
        object.surfaces = nil
        if object.trim != nil {
            object.trim = nil
            throw .trimNotEnded
        }
        try object.drawSurface(surfaces)
    }
}

/// Gives a surface its control points, of vertices, colors, normals or texture coordinates.
@_cdecl("gluNurbsSurface") public func nurbsSurface(_ object: UnsafeRawPointer?, _ uCount: Int32, _ uKnots: UnsafePointer<Float>, _ vCount: Int32, _ vKnots: UnsafePointer<Float>, _ uStride: Int32, _ vStride: Int32, _ control: UnsafePointer<Float>?, _ uOrder: Int32, _ vOrder: Int32, _ type: UInt32) {
    guard let object = NurbsObject.at(object) else { return }
    object.attempt { () throws(SplineError) in
        guard uOrder >= 1, vOrder >= 1, max(uOrder, vOrder) <= Knots.highestOrder else { throw .order }
        guard uCount >= 0, vCount >= 0 else { throw .negativeCount }
        guard uStride >= 0, vStride >= 0 else { throw .negativeStride }
        let u = try Knots(floats(uKnots, Int(uCount)), order: Int(uOrder)), v = try Knots(floats(vKnots, Int(vCount)), order: Int(vOrder))
        guard let control else { throw .noControlPoints }
        guard let kind = MapKind(type: type, isSurface: true) else { throw .type }
        let surface = SplineSurface(u: u, v: v, points: (0..<u.pointCount).map { row in
            (0..<v.pointCount).map { floats(control + row * Int(uStride) + $0 * Int(vStride), kind.count) }
        })
        // Without a beginning and an end, one call is a surface.
        guard object.surfaces != nil else {
            object.trims = []
            return try object.drawSurface([kind: surface])
        }
        guard object.surfaces![kind] == nil else { throw .repeatedSurface }
        object.surfaces![kind] = surface
    }
}

/// Begins a closed outline in the parameters of a surface. What is at its left is drawn.
@_cdecl("gluBeginTrim") public func beginTrim(_ object: UnsafeRawPointer?) {
    guard let object = NurbsObject.at(object) else { return }
    if object.surfaces == nil { object.fail(.trimOutsideSurface) }
    if object.trim != nil { object.fail(.trimNotFinished) }
    object.trim = []
}

/// Ends an outline.
@_cdecl("gluEndTrim") public func endTrim(_ object: UnsafeRawPointer?) {
    guard let object = NurbsObject.at(object) else { return }
    object.attempt { () throws(SplineError) in
        guard let trim = object.trim else { throw .trimNotBegun }
        object.trim = nil
        guard trim.count > 2 else { throw .noTrim }
        object.trims.append(trim)
    }
}

/// Adds points to an outline, which are joined by lines.
@_cdecl("gluPwlCurve") public func pwlCurve(_ object: UnsafeRawPointer?, _ count: Int32, _ points: UnsafePointer<Float>?, _ stride: Int32, _ type: UInt32) {
    guard let object = NurbsObject.at(object) else { return }
    object.attempt { () throws(SplineError) in
        guard object.trim != nil else { throw .pointsOutsideTrim }
        guard type == 100210 || type == 100211 else { throw .trimType }
        guard count >= 0 else { throw .negativeCount }
        guard stride >= 0 else { throw .negativeStride }
        guard let points else { throw .noControlPoints }
        for index in 0..<Int(count) {
            let point = floats(points + index * Int(stride), type == 100210 ? 2 : 3), w = point.count == 3 ? point[2] : 1
            object.trim!.append((point[0] / w, point[1] / w))
        }
    }
}
