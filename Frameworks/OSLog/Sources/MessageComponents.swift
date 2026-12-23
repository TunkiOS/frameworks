import Foundation
import OSLogPrivate

/// Holds a component's value: a class laid out for its interface can't hold another module's.
final class ComponentContents {
    let component: MessageComponent
    init(_ component: MessageComponent = MessageComponent(text: "")) { self.component = component }
}

@objc @implementation
extension OSLogMessageComponent {
    @nonobjc private final var contents = ComponentContents()

    public override init() { super.init() }

    @nonobjc static func make(_ component: MessageComponent) -> OSLogMessageComponent {
        let object = OSLogMessageComponent()
        object.contents = ComponentContents(component)
        return object
    }

    var formatSubstring: String { contents.component.text }
    var placeholder: String { contents.component.placeholder }

    var argumentCategory: OSLogMessageComponent.ArgumentCategory {
        switch contents.component.argument {
        case .none: .undefined
        case .data: .data
        case .double: .double
        case .signed: .int64
        case .string: .string
        case .unsigned: .uInt64
        }
    }

    var argumentDataValue: Data? {
        if case .data(let bytes) = contents.component.argument { Data(bytes) } else { nil }
    }

    var argumentDoubleValue: Double {
        if case .double(let value) = contents.component.argument { value } else { 0 }
    }

    var argumentInt64Value: Int64 {
        if case .signed(let value) = contents.component.argument { value } else { 0 }
    }

    var argumentStringValue: String? {
        if case .string(let value) = contents.component.argument { value } else { nil }
    }

    var argumentUInt64Value: UInt64 {
        if case .unsigned(let value) = contents.component.argument { value } else { 0 }
    }

    /// The argument when it is a number of any kind.
    var argumentNumberValue: NSNumber? {
        switch contents.component.argument {
        case .double(let value): NSNumber(value: value)
        case .signed(let value): NSNumber(value: value)
        case .unsigned(let value): NSNumber(value: value)
        case .none, .data, .string: nil
        }
    }

    class var supportsSecureCoding: Bool { true }

    @objc(encodeWithCoder:)
    func encode(with coder: NSCoder) {
        coder.encode(formatSubstring, forKey: "formatSubstring")
        coder.encode(placeholder, forKey: "placeholder")
        coder.encode(argumentCategory.rawValue, forKey: "argumentCategory")
        switch contents.component.argument {
        case .none: break
        case .data(let bytes): coder.encode(Data(bytes) as NSData, forKey: "argumentDataValue")
        case .double(let value): coder.encode(value, forKey: "argumentDoubleValue")
        case .signed(let value): coder.encode(value, forKey: "argumentInt64Value")
        case .string(let value): coder.encode(value, forKey: "argumentStringValue")
        case .unsigned(let value): coder.encode(NSNumber(value: value), forKey: "argumentUInt64Value")
        }
    }

    @objc(initWithCoder:)
    public required init?(coder: NSCoder) {
        super.init()
        let argument: MessageComponent.Argument = switch coder.decodeInteger(forKey: "argumentCategory") {
        case 1: .data(coder.decodeObject(of: NSData.self, forKey: "argumentDataValue").map { [UInt8]($0 as Data) } ?? [])
        case 2: .double(coder.decodeDouble(forKey: "argumentDoubleValue"))
        case 3: .signed(coder.decodeInt64(forKey: "argumentInt64Value"))
        case 4: .string(coder.string("argumentStringValue") ?? "")
        case 5: .unsigned(coder.number("argumentUInt64Value"))
        default: .none
        }
        contents = ComponentContents(MessageComponent(text: coder.string("formatSubstring") ?? "",
                                                      placeholder: coder.string("placeholder") ?? "", argument: argument))
    }
}
