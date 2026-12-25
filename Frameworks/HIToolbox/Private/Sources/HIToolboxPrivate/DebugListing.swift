import GraphiteCore

/// The text the debugging calls print: windows, window groups, controls
/// and dialogs described from plain facts, one line each, what is inside
/// another indented under it. The wording is ours; programs read it with
/// their eyes, not their code.
public enum DebugListing {

    /// A window as DebugPrintWindow describes it.
    public struct WindowFacts: Equatable, Sendable {
        public var address: UInt
        public var title: String
        public var windowClass: UInt32
        public var attributes: UInt32
        public var bounds: GraphiteCore.Rect
        public var isVisible: Bool
        public var isActive: Bool

        public init(address: UInt, title: String, windowClass: UInt32, attributes: UInt32, bounds: GraphiteCore.Rect,
                    isVisible: Bool, isActive: Bool) {
            self.address = address
            self.title = title
            self.windowClass = windowClass
            self.attributes = attributes
            self.bounds = bounds
            self.isVisible = isVisible
            self.isActive = isActive
        }
    }

    /// A window group, the windows in it front to back and the groups in it.
    public struct GroupFacts: Equatable, Sendable {
        public var address: UInt
        public var name: String?
        public var level: Int32
        public var attributes: UInt32
        public var windows: [WindowFacts]
        public var groups: [GroupFacts]

        public init(address: UInt, name: String?, level: Int32, attributes: UInt32, windows: [WindowFacts],
                    groups: [GroupFacts]) {
            self.address = address
            self.name = name
            self.level = level
            self.attributes = attributes
            self.windows = windows
            self.groups = groups
        }
    }

    /// A control and the controls embedded in it.
    public struct ControlFacts: Equatable, Sendable {
        public var address: UInt
        public var kind: UInt32
        public var title: String
        public var bounds: GraphiteCore.Rect
        public var value: Int32
        public var minimum: Int32
        public var maximum: Int32
        public var isVisible: Bool
        public var isActive: Bool
        public var embedded: [ControlFacts]

        public init(address: UInt, kind: UInt32, title: String, bounds: GraphiteCore.Rect, value: Int32, minimum: Int32,
                    maximum: Int32, isVisible: Bool, isActive: Bool, embedded: [ControlFacts] = []) {
            self.address = address
            self.kind = kind
            self.title = title
            self.bounds = bounds
            self.value = value
            self.minimum = minimum
            self.maximum = maximum
            self.isVisible = isVisible
            self.isActive = isActive
            self.embedded = embedded
        }
    }

    /// A dialog's item: its number from 1, its item type byte and its box.
    public struct ItemFacts: Equatable, Sendable {
        public var number: Int
        public var type: UInt8
        public var bounds: GraphiteCore.Rect
        public var text: String

        public init(number: Int, type: UInt8, bounds: GraphiteCore.Rect, text: String) {
            self.number = number
            self.type = type
            self.bounds = bounds
            self.text = text
        }
    }

    /// A dialog: its window, the items Return, Escape and the keyboard
    /// have (0 for none), and its items.
    public struct DialogFacts: Equatable, Sendable {
        public var window: WindowFacts
        public var defaultItem: Int
        public var cancelItem: Int
        public var focusItem: Int
        public var items: [ItemFacts]

        public init(window: WindowFacts, defaultItem: Int, cancelItem: Int, focusItem: Int, items: [ItemFacts]) {
            self.window = window
            self.defaultItem = defaultItem
            self.cancelItem = cancelItem
            self.focusItem = focusItem
            self.items = items
        }
    }

    /// A four-character code in quotes when its bytes can be printed, in
    /// hexadecimal when they can't.
    public static func code(_ value: UInt32) -> String {
        let bytes = [UInt8(value >> 24), UInt8(value >> 16 & 0xff), UInt8(value >> 8 & 0xff), UInt8(value & 0xff)]
        guard bytes.allSatisfy({ (0x20...0x7e).contains($0) }) else { return "0x" + hexadecimal(UInt(value)) }
        return "'" + String(decoding: bytes, as: UTF8.self) + "'"
    }

    private static func hexadecimal(_ value: UInt) -> String { String(value, radix: 16) }

    private static func box(_ rect: GraphiteCore.Rect) -> String {
        "(\(rect.left), \(rect.top))-(\(rect.right), \(rect.bottom))"
    }

    private static func pad(_ depth: Int) -> String { String(repeating: "  ", count: depth) }

    /// One window, on one line.
    public static func text(window: WindowFacts, depth: Int = 0) -> String {
        pad(depth) + "Window 0x\(hexadecimal(window.address)) \"\(window.title)\" class \(window.windowClass) "
            + "attributes 0x\(hexadecimal(UInt(window.attributes))) \(box(window.bounds)) "
            + "\(window.isVisible ? "visible" : "hidden"), \(window.isActive ? "active" : "inactive")\n"
    }

    /// The window list, front to back.
    public static func text(windowList windows: [WindowFacts]) -> String {
        "Window list: \(windows.count) window\(windows.count == 1 ? "" : "s")\n"
            + windows.map { text(window: $0, depth: 1) }.joined()
    }

    /// A group, its windows and the groups in it, each a step further in.
    public static func text(group: GroupFacts, depth: Int = 0) -> String {
        var text = pad(depth) + "Window group 0x\(hexadecimal(group.address))"
        if let name = group.name { text += " \"\(name)\"" }
        text += " level \(group.level) attributes 0x\(hexadecimal(UInt(group.attributes)))\n"
        text += group.windows.map { self.text(window: $0, depth: depth + 1) }.joined()
        text += group.groups.map { self.text(group: $0, depth: depth + 1) }.joined()
        return text
    }

    /// One control, and those embedded in it when asked.
    public static func text(control: ControlFacts, depth: Int = 0, embedded: Bool) -> String {
        var text = pad(depth) + "Control 0x\(hexadecimal(control.address)) kind \(code(control.kind)) \"\(control.title)\" "
            + "\(box(control.bounds)) value \(control.value) in \(control.minimum)...\(control.maximum) "
            + "\(control.isVisible ? "visible" : "hidden"), \(control.isActive ? "active" : "inactive")\n"
        if embedded { text += control.embedded.map { self.text(control: $0, depth: depth + 1, embedded: true) }.joined() }
        return text
    }

    /// A dialog: its window, then its items.
    public static func text(dialog: DialogFacts) -> String {
        var text = "Dialog: default item \(dialog.defaultItem), cancel item \(dialog.cancelItem), "
            + "keyboard focus item \(dialog.focusItem), \(dialog.items.count) item\(dialog.items.count == 1 ? "" : "s")\n"
        text += self.text(window: dialog.window, depth: 1)
        for item in dialog.items {
            text += pad(1) + "Item \(item.number) type \(item.type) \(box(item.bounds)) \"\(item.text)\"\n"
        }
        return text
    }
}

/// Which Carbon events are traced as the dispatcher gets them: tracing
/// is on or off as a whole, and each class and kind is marked or not.
public final class EventTrace {

    public nonisolated(unsafe) static let shared = EventTrace()

    /// DebugSetEventTraceEnabled's setting.
    public var isEnabled = false
    private var kinds: Set<UInt64> = []
    private var names: Set<String> = []

    public init() {}

    private func key(_ eventClass: UInt32, _ kind: UInt32) -> UInt64 { UInt64(eventClass) << 32 | UInt64(kind) }

    /// DebugTraceEvent: marks or unmarks one kind of event.
    public func setTraced(_ traced: Bool, eventClass: UInt32, kind: UInt32) {
        if traced { kinds.insert(key(eventClass, kind)) } else { kinds.remove(key(eventClass, kind)) }
    }

    /// DebugTraceEventByName: marks or unmarks a name. Which events a name
    /// stands for isn't known here, so a name is kept and listed and
    /// traces nothing.
    public func setTraced(_ traced: Bool, name: String) {
        if traced { names.insert(name) } else { names.remove(name) }
    }

    /// Whether an event of a class and kind is to be printed now.
    public func traces(eventClass: UInt32, kind: UInt32) -> Bool {
        isEnabled && kinds.contains(key(eventClass, kind))
    }

    /// DebugPrintTracedEvents's text: whether tracing is on, then what is
    /// marked, by class and kind and then by name, each in order.
    public var text: String {
        var text = "Event tracing is \(isEnabled ? "on" : "off"): \(kinds.count + names.count) traced\n"
        for key in kinds.sorted() {
            text += "  \(DebugListing.code(UInt32(key >> 32))) kind \(UInt32(truncatingIfNeeded: key))\n"
        }
        for name in names.sorted() { text += "  \(name) (by name, not matched to events)\n" }
        return text
    }
}
