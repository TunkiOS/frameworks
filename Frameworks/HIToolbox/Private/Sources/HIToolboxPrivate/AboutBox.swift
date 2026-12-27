// What the standard about box says: which strings it shows, where each is
// looked for, and how they are laid out.

import GraphiteCore

public struct AboutBox: Equatable {
    public var name = ""
    public var version = ""
    public var copyright = ""
    public var description = ""

    /// HIAboutBox's strings. One in the program's strings file is used first,
    /// then one in the options, then the application's own. Each is asked for
    /// by its key; an application has no description of its own.
    public init(file: (String) -> String?, options: (String) -> String?, information: (String) -> String?) {
        func find(_ key: String, _ own: String?) -> String { file(key) ?? options(key) ?? own.flatMap(information) ?? "" }
        name = find("HIAboutBoxName", "CFBundleName")
        version = find("HIAboutBoxVersion", "CFBundleVersion")
        copyright = find("HIAboutBoxCopyright", "CFBundleGetInfoString")
        description = find("HIAboutBoxDescription", nil)
    }

    /// The content's width. The size and places are our own design.
    public static let width: Int16 = 300
    private static let margin: Int16 = 20, line: Int16 = 16, gap: Int16 = 8

    /// Each string that isn't empty with its place in the window's content,
    /// from the top down, and the content's height. A long string takes as
    /// many lines as it may need.
    public var layout: (lines: [(text: String, bounds: Rect)], height: Int16) {
        var top = Self.margin
        var lines: [(text: String, bounds: Rect)] = []
        for text in [name, version, description, copyright] where !text.isEmpty {
            // About 36 letters of the system font fit across.
            let rows = text.split(whereSeparator: \.isNewline).reduce(0) { $0 + ($1.count + 35) / 36 }
            let bottom = top + Self.line * Int16(max(1, min(rows, 20)))
            lines.append((text, Rect(top: top, left: Self.margin, bottom: bottom, right: Self.width - Self.margin)))
            top = bottom + Self.gap
        }
        return (lines, (lines.last?.bounds.bottom ?? top) + Self.margin)
    }
}
