/// A value in a ticket: the kinds a property list has.
@frozen public enum TicketValue: Equatable, Sendable {
    case integer(Int64)
    case real(Double)
    case flag(Bool)
    case text(String)
    case data([UInt8])
    /// Seconds since the start of 2001.
    case date(Double)
    case list([TicketValue])
    case record([String: TicketValue])

    /// The number this is, if it is one.
    public var number: Double? {
        switch self {
        case .integer(let value): Double(value)
        case .real(let value): value
        default: nil
        }
    }

    /// The numbers of a list that holds nothing else.
    public var numbers: [Double]? {
        guard case .list(let values) = self else { return nil }
        let numbers = values.compactMap(\.number)
        return numbers.count == values.count ? numbers : nil
    }
}

/// Named values: what print settings and page formats are made of, and are saved as.
public struct Ticket: Equatable, Sendable {
    public static let typeKey = "com.apple.print.ticket.type"
    static let versionKey = "com.apple.print.ticket.APIVersion"
    static let creatorKey = "com.apple.print.ticket.creator"
    static let itemsKey = "com.apple.print.ticket.itemArray"
    static let stateKey = "com.apple.print.ticket.stateFlag"

    public var values: [String: TicketValue]

    public init(type: String) { values = [Ticket.typeKey: .text(type)] }

    init(values: [String: TicketValue]) { self.values = values }

    /// A number, or why there is none.
    func number(_ key: String) throws(PrintStatus) -> Double {
        guard let value = values[key] else { throw .keyNotFound }
        guard let number = value.number else { throw .invalidType }
        return number
    }

    // MARK: Saved forms

    /// The two ways a ticket is written down.
    @frozen public enum Form: Sendable {
        /// Every value wrapped in a record of who made it.
        case full
        /// Keys and values only.
        case minimal
    }

    /// The record to save as a property list.
    public func saved(as form: Form) -> [String: TicketValue] {
        var result: [String: TicketValue] = [:]
        for (key, value) in values where key != Ticket.versionKey {
            if key == Ticket.typeKey {
                result[key] = value
            } else if case .record(let inner) = value, inner[Ticket.typeKey] != nil {
                result[key] = .record(Ticket(values: inner).saved(as: form))
            } else if form == .minimal {
                result[key] = value
            } else {
                result[key] = .record([
                    Ticket.creatorKey: .text("com.apple.jobticket"),
                    Ticket.itemsKey: .list([.record([key: value, Ticket.stateKey: .integer(0)])]),
                ])
            }
        }
        result[Ticket.versionKey] = .text(form == .full ? "00.20" : "01.00")
        return result
    }

    /// A ticket from a saved record, in either form. A record that names no type gets the one given.
    public init(saved: [String: TicketValue], type: String) {
        values = [:]
        for (key, value) in saved where key != Ticket.versionKey {
            guard case .record(let inner) = value else {
                values[key] = value
                continue
            }
            if case .list(let items)? = inner[Ticket.itemsKey] {
                if case .record(let item)? = items.first, let unwrapped = item[key] { values[key] = unwrapped }
            } else if case .text(let innerType)? = inner[Ticket.typeKey] {
                values[key] = .record(Ticket(saved: inner, type: innerType).values)
            } else {
                values[key] = value
            }
        }
        if values[Ticket.typeKey] == nil { values[Ticket.typeKey] = .text(type) }
    }
}
