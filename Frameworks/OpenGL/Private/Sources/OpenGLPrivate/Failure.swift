/// What a function of CGL can fail with. The numbers are those of `CGLError`.
public enum Failure: Int32, Error, Sendable, CaseIterable {
    case attribute = 10000, property, pixelFormat, rendererInfo, context, drawable, display, state, value, match, enumeration
    case offScreen, fullScreen, window, address, codeModule, allocation, connection
}

/// What the libraries say of an error.
public enum ErrorText {
    /// The text of a number of `CGLError`.
    public static func ofCGL(_ code: Int32) -> String {
        if code == 0 { return "no error" }
        switch Failure(rawValue: code) {
        case .attribute: return "invalid pixel format attribute"
        case .property: return "invalid renderer property"
        case .pixelFormat: return "invalid pixel format"
        case .rendererInfo: return "invalid renderer info"
        case .context: return "invalid context"
        case .drawable: return "invalid drawable"
        case .display: return "invalid display"
        case .state: return "invalid context state"
        case .value: return "invalid numerical value"
        case .match: return "invalid share context"
        case .enumeration: return "invalid enumeration"
        case .offScreen: return "invalid offscreen drawable"
        case .fullScreen: return "invalid fullscreen drawable"
        case .window: return "invalid window"
        case .address: return "invalid address"
        case .codeModule: return "invalid code module"
        case .allocation: return "invalid memory allocation"
        case .connection: return "invalid CoreGraphics connection"
        case nil: return "no such error code"
        }
    }

    private static let general: [Int32: String] = [
        0: "no error",
        0x500: "invalid enumerant", 0x501: "invalid value", 0x502: "invalid operation", 0x503: "stack overflow",
        0x504: "stack underflow", 0x505: "out of memory", 0x506: "invalid framebuffer operation", 0x8031: "table too large",
        100900: "invalid enumerant", 100901: "invalid value", 100902: "out of memory",
        100904: "invalid operation",
        100151: "gluTessBeginPolygon() must precede a gluTessEndPolygon()",
        100152: "gluTessBeginContour() must precede a gluTessEndContour()",
        100153: "gluTessEndPolygon() must follow a gluTessBeginPolygon()",
        100154: "gluTessEndContour() must follow a gluTessBeginContour()",
        100155: "a coordinate is too large",
        100156: "need combine callback",
    ]

    private static let nurbs = [
        "spline order un-supported", "too few knots", "valid knot range is empty", "decreasing knot sequence",
        "knot multiplicity greater than order of spline", "gluEndCurve() must follow gluBeginCurve()",
        "gluBeginCurve() must precede gluEndCurve()", "missing or extra geometric data", "can't draw piecewise linear curves",
        "missing or extra domain data", "missing or extra domain data", "gluEndTrim() must precede gluEndSurface()",
        "gluBeginSurface() must precede gluEndSurface()", "curve of improper type passed as trim curve",
        "gluBeginSurface() must precede gluBeginTrim()", "gluEndTrim() must follow gluBeginTrim()",
        "gluBeginTrim() must precede gluEndTrim()", "invalid or missing trim curve", "gluBeginTrim() must precede gluPwlCurve()",
        "piecewise linear trimming curve referenced twice", "piecewise linear trimming curve and nurbs curve mixed",
        "improper usage of trim data type", "nurbs curve referenced twice", "nurbs curve and piecewise linear trimming curve mixed",
        "nurbs surface referenced twice", "invalid property", "gluEndSurface() must follow gluBeginSurface()",
        "intersecting or misoriented trim curves", "intersecting trim curves", "unused", "unconnected trim curves",
        "unknown knot error", "negative vertex count encountered", "negative byte-stride encountered", "unknown type descriptor",
        "null control point reference", "duplicate point on piecewise linear trimming curve",
    ]

    /// The text of an error of OpenGL or GLU, or nil for a number that is neither's.
    public static func ofGLU(_ code: Int32) -> String? {
        if let text = general[code] { return text }
        let index = Int(code) - 100251
        return nurbs.indices.contains(index) ? nurbs[index] : nil
    }
}
