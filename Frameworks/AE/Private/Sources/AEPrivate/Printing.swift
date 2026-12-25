extension Descriptor {
    private static func quoted(_ code: UInt32) -> String {
        "'" + String(decoding: readingBytes(ofCode: code), as: UTF8.self) + "'"
    }

    private static func escaped(_ text: String) -> String {
        "\"" + text.map { $0 == "\"" ? "\\\"" : String($0) }.joined() + "\""
    }

    private static func hexadecimal(_ bytes: [UInt8]) -> String {
        "$" + bytes.map { ($0 < 16 ? "0" : "") + String($0, radix: 16, uppercase: true) }.joined() + "$"
    }

    private func fieldsText(_ fields: [Field], optional: [UInt32] = [], attributes: [Field] = []) -> String {
        var parts = fields.enumerated().map { place, field in
            (place == 0 && optional.contains(field.key) ? "~" : "") + Descriptor.quoted(field.key) + ":" + field.value.printed
        }
        parts += attributes.map { "&" + Descriptor.quoted($0.key) + ":" + $0.value.printed }
        return "{ " + parts.joined(separator: ", ") + " }"
    }

    /// The descriptor as text that building a descriptor reads back, for the types that have such a form.
    ///
    /// Whole numbers and floating-point numbers are written plainly, text in bytes in quotes, a type or an
    /// enumerator as its code in single quotes, a list in brackets and a record in braces, after its type when it
    /// has one of its own. An event is its class and identifier, then its parameters and, marked `&`, the
    /// attributes it was given beyond those every event has; `~` marks the first parameter when it may be left
    /// unread. Other data is its type and its bytes in hexadecimal.
    // QUIRK: the forms are those AEPrintDescToHandle writes on macOS 27.0, among them `null()`, a boolean as 1 or
    // 0, `'true'("true")`, `'utxt'("…")` beside `'utf8'"…"`, an empty list as `[  ]`, which data
    // of a list's type that is no list gives too, and a quote inside text written `\"` while a backslash stays as
    // it is. Of an event's parameters that may be left unread only the first one is marked, and later ones are
    // written like any other. Pinned by PrintingTests.
    public var printed: String {
        switch content {
        case .list(let items):
            return "[ " + items.map(\.printed).joined(separator: ", ") + " ]"
        case .record(let fields):
            return (type == Code.record ? "" : Descriptor.quoted(type)) + fieldsText(fields)
        case .event(let attributes, let parameters):
            let standard: Set<UInt32> = [
                Code.eventClass, Code.eventID, Code.address, Code.returnID, Code.transactionID, Code.timeout,
                Code.interactionLevel, Code.eventSource, Code.sender, Code.replyRequested, Code.optionalKeywords,
            ]
            let eventClass = (try? attribute(forKey: Code.eventClass))?.codeValue ?? Code.wildcard
            let eventID = (try? attribute(forKey: Code.eventID))?.codeValue ?? Code.wildcard
            return Descriptor.quoted(eventClass) + "\\" + Descriptor.quoted(eventID)
                + fieldsText(parameters, optional: optionalKeywords, attributes: attributes.filter { !standard.contains($0.key) })
        case .data(let bytes):
            return printedData(bytes)
        }
    }

    /// A floating-point number with six digits that count: plainly while its exponent is between -5 and 5, and
    /// with an exponent of at least two digits beyond that. Zeros at the end of a fraction are left out.
    static func general(_ value: Double) -> String {
        guard value.isFinite else { return value.isNaN ? "nan" : (value < 0 ? "-inf" : "inf") }
        guard value != 0 else { return "0" }
        var magnitude = abs(value)
        var exponent = 0
        while magnitude >= 10 {
            magnitude /= 10
            exponent += 1
        }
        while magnitude < 1 {
            magnitude *= 10
            exponent -= 1
        }
        var mantissa = Int((magnitude * 100_000).rounded(.toNearestOrEven))
        if mantissa >= 1_000_000 {
            mantissa /= 10
            exponent += 1
        }
        var digits = Array(String(mantissa))
        while digits.count > 1, digits.last == "0" { digits.removeLast() }
        let sign = value < 0 ? "-" : ""
        if exponent < -4 || exponent >= 6 {
            let fraction = digits.count > 1 ? "." + String(digits.dropFirst()) : ""
            let size = abs(exponent)
            return sign + String(digits[0]) + fraction + "e" + (exponent < 0 ? "-" : "+") + (size < 10 ? "0" : "") + String(size)
        }
        if exponent < 0 {
            return sign + "0." + String(repeating: "0", count: -exponent - 1) + String(digits)
        }
        while digits.count < exponent + 1 { digits.append("0") }
        let whole = String(digits[0...exponent])
        let fraction = digits.count > exponent + 1 ? "." + String(digits[(exponent + 1)...]) : ""
        return sign + whole + fraction
    }

    private func printedData(_ bytes: [UInt8]) -> String {
        switch type {
        case Code.null:
            return "null()"
        case Code.list:
            return "[  ]"
        case Code.record:
            return "{  }"
        case Code.text:
            return Descriptor.escaped(String(decoding: bytes, as: UTF8.self))
        case Code.utf8Text, Code.utf16External:
            guard let string else { break }
            return Descriptor.quoted(type) + Descriptor.escaped(string)
        case Code.unicodeText:
            guard let string else { break }
            return Descriptor.quoted(type) + "(" + Descriptor.escaped(string) + ")"
        case Code.true:
            return "'true'(\"true\")"
        case Code.false:
            return "'fals'(\"false\")"
        case Code.boolean:
            guard let truth else { break }
            return truth ? "1" : "0"
        case Code.type, Code.enumerated:
            guard let codeValue else { break }
            return Descriptor.quoted(codeValue)
        case Code.keyword, Code.property:
            guard let codeValue else { break }
            return Descriptor.quoted(type) + "(\"" + String(decoding: readingBytes(ofCode: codeValue), as: UTF8.self) + "\")"
        case Code.processID:
            guard bytes.count == 4, let codeValue else { break }
            return "'kpid'[pid=\(Int32(bitPattern: codeValue))]"
        default:
            switch number {
            case .signed(let whole): return String(whole)
            case .unsigned(let whole): return String(whole)
            case .real(let fraction): return Descriptor.general(fraction)
            case nil: break
            }
        }
        return Descriptor.quoted(type) + "(" + Descriptor.hexadecimal(bytes) + ")"
    }
}
