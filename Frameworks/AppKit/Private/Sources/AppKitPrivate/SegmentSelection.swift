import Foundation

/// Which segments of a segmented control are selected, and how a selection
/// moves, by the control's tracking mode.
public struct SegmentSelection: Equatable {
    /// How a click changes the selection.
    public enum Mode: Int {
        /// One segment at a time, as in radio buttons.
        case selectOne = 0
        /// Any number of segments, each toggled alone.
        case selectAny = 1
        /// No selection is kept; a segment is pressed only while the mouse is down.
        case momentary = 2
        /// Like momentary, repeating while held.
        case momentaryAccelerator = 3
    }

    /// The tracking mode.
    public private(set) var mode: Mode
    /// The segment flags, one for each segment.
    public private(set) var flags: [Bool]
    /// The segment the control reports as selected, or -1.
    ///
    /// QUIRK: the reported segment is the one most recently selected, and stays reported after that segment is cleared in select-any mode, after the mode changes between select-one and select-any, and while it still exists; observed on macOS 27.0.1 through NSSegmentedControl.selectedSegment, pinned by SegmentTests.
    public private(set) var index: Int

    /// Makes an empty selection.
    public init(mode: Mode = .selectOne) {
        self.mode = mode
        flags = []
        index = -1
    }

    /// The number of segments.
    public var count: Int {
        get { flags.count }
        set {
            let target = max(newValue, 0)
            if target < flags.count { flags.removeLast(flags.count - target) }
            else { flags += Array(repeating: false, count: target - flags.count) }
            if index >= target { index = -1 }
        }
    }

    /// Changes the tracking mode. A momentary mode keeps nothing selected.
    public mutating func setMode(_ newMode: Mode) {
        mode = newMode
        if newMode == .momentary || newMode == .momentaryAccelerator {
            flags = flags.map { _ in false }
            index = -1
        }
    }

    /// Whether a segment is selected; false outside the segments.
    public func isSelected(_ segment: Int) -> Bool { flags.indices.contains(segment) && flags[segment] }

    /// Selects or deselects a segment. Selecting in select-one mode deselects the others; momentary modes keep nothing. A segment outside the range is ignored.
    public mutating func setSelected(_ selected: Bool, segment: Int) {
        guard flags.indices.contains(segment) else { return }
        switch mode {
        case .momentary, .momentaryAccelerator:
            return
        case .selectOne:
            if selected { flags = flags.map { _ in false } }
            flags[segment] = selected
        case .selectAny:
            flags[segment] = selected
        }
        if selected { index = segment }
    }

    /// A click on a segment: select-one selects it, select-any toggles it, and a momentary mode shows it selected until `release()`.
    /// QUIRK: during the action of a click on a momentary control the clicked segment reads as selected and is the selected segment; after the action nothing is selected; observed on macOS 27.0.1 by clicking an NSSegmentedControl, pinned by SegmentTests.
    public mutating func press(_ segment: Int) {
        guard flags.indices.contains(segment) else { return }
        switch mode {
        case .momentary, .momentaryAccelerator:
            flags = flags.map { _ in false }
            flags[segment] = true
            index = segment
        case .selectOne:
            setSelected(true, segment: segment)
        case .selectAny:
            setSelected(!flags[segment], segment: segment)
        }
    }

    /// Ends a click: a momentary mode lets go of the pressed segment; other modes keep their selection.
    public mutating func release() {
        if mode == .momentary || mode == .momentaryAccelerator {
            flags = flags.map { _ in false }
            index = -1
        }
    }

    /// Makes a segment the selected one, or with -1 clears the selection. Other segments selected in select-any mode stay so.
    public mutating func select(_ segment: Int) {
        if segment == -1 {
            flags = flags.map { _ in false }
            index = -1
        } else {
            setSelected(true, segment: segment)
        }
    }
}

/// Where the segments of a segmented control lie across its frame.
public enum SegmentLayout {
    /// Each segment's frame: its own width when it has one, else an even share of what the fixed widths leave.
    public static func frames(widths: [Double], in frame: LayoutRect) -> [LayoutRect] {
        let fixed = widths.reduce(0) { $0 + max($1, 0) }
        let open = widths.filter { $0 <= 0 }.count
        let share = open > 0 ? max(0, frame.width - fixed) / Double(open) : 0
        var x = frame.minX
        return widths.map { width in
            let used = width > 0 ? width : share
            defer { x += used }
            return LayoutRect(x: x, y: frame.minY, width: used, height: frame.height)
        }
    }

    /// The index of the segment under a point, or nil between or outside them.
    public static func segment(at x: Double, y: Double, widths: [Double], in frame: LayoutRect) -> Int? {
        frames(widths: widths, in: frame).firstIndex { $0.contains(x: x, y: y) }
    }
}
