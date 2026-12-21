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
