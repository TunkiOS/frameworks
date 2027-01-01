/// The number of a four-character code: its first character in the highest byte. Shorter text is filled up with
/// spaces, and longer text is cut.
public func fourCharCode(_ text: String) -> UInt32 {
    var bytes = Array(text.utf8.prefix(4))
    while bytes.count < 4 { bytes.append(0x20) }
    return bytes.reduce(0) { $0 << 8 | UInt32($1) }
}

/// Whether the processor keeps a number's highest byte first, as the PowerPC does. A descriptor's numbers and
/// codes lie in its data as they lie in memory, so their bytes go by this.
let highByteFirst = Int(1).bigEndian == 1

/// Bytes in the order memory has them, from bytes with the highest first, and back.
func memoryOrder<Bytes: BidirectionalCollection>(_ bytes: Bytes) -> [UInt8] where Bytes.Element == UInt8 {
    highByteFirst ? Array(bytes) : bytes.reversed()
}

/// The number whose bytes lie in memory as given.
func memoryValue<Bytes: BidirectionalCollection>(_ bytes: Bytes) -> UInt64 where Bytes.Element == UInt8 {
    memoryOrder(bytes).reduce(0) { $0 << 8 | UInt64($1) }
}

/// The lowest bytes of a number, as they lie in memory.
func memoryBytes(_ value: UInt64, count: Int) -> [UInt8] {
    memoryOrder((0..<count).reversed().map { UInt8(truncatingIfNeeded: value >> (8 * UInt64($0))) })
}

/// The four bytes of a code in reading order: its first character first.
func readingBytes(ofCode code: UInt32) -> [UInt8] {
    [UInt8(truncatingIfNeeded: code >> 24), UInt8(truncatingIfNeeded: code >> 16), UInt8(truncatingIfNeeded: code >> 8), UInt8(truncatingIfNeeded: code)]
}

/// The four bytes of a code as it lies in memory: the last character first where the lowest byte comes first.
func memoryBytes(ofCode code: UInt32) -> [UInt8] { memoryOrder(readingBytes(ofCode: code)) }

/// The types of descriptor and the keywords that have a meaning here.
public enum Code {
    /// No value.
    public static let null = fourCharCode("null")
    /// Any type.
    public static let wildcard = fourCharCode("****")
    /// A list.
    public static let list = fourCharCode("list")
    /// A record.
    public static let record = fourCharCode("reco")
    /// An Apple event.
    public static let appleEvent = fourCharCode("aevt")
    /// A four-character code that names a type.
    public static let type = fourCharCode("type")
    /// A four-character code that is one of several choices.
    public static let enumerated = fourCharCode("enum")
    /// A keyword.
    public static let keyword = fourCharCode("keyw")
    /// The name of a property.
    public static let property = fourCharCode("prop")
    /// One byte that is zero or not.
    public static let boolean = fourCharCode("bool")
    /// Truth, with no data.
    public static let `true` = fourCharCode("true")
    /// Falsehood, with no data.
    public static let `false` = fourCharCode("fals")
    /// A signed number of 16 bits.
    public static let int16 = fourCharCode("shor")
    /// A signed number of 32 bits.
    public static let int32 = fourCharCode("long")
    /// A signed number of 64 bits.
    public static let int64 = fourCharCode("comp")
    /// An unsigned number of 16 bits.
    public static let uint16 = fourCharCode("ushr")
    /// An unsigned number of 32 bits.
    public static let uint32 = fourCharCode("magn")
    /// An unsigned number of 64 bits.
    public static let uint64 = fourCharCode("ucom")
    /// A floating-point number of 32 bits.
    public static let float = fourCharCode("sing")
    /// A floating-point number of 64 bits.
    public static let double = fourCharCode("doub")
    /// Text in bytes.
    public static let text = fourCharCode("TEXT")
    /// Text in UTF-8.
    public static let utf8Text = fourCharCode("utf8")
    /// Text in UTF-16, in the machine's byte order.
    public static let unicodeText = fourCharCode("utxt")
    /// Text in UTF-16 for other machines: a byte order mark, or the high byte first.
    public static let utf16External = fourCharCode("ut16")
    /// A process by its number in the system.
    public static let processID = fourCharCode("kpid")
    /// A process by its serial number.
    public static let processSerialNumber = fourCharCode("psn ")
    /// An object specifier.
    public static let objectSpecifier = fourCharCode("obj ")
    /// A range of objects.
    public static let range = fourCharCode("rang")
    /// A comparison.
    public static let comparison = fourCharCode("cmpd")
    /// Comparisons joined by a logical operator.
    public static let logical = fourCharCode("logi")

    /// The attribute for an event's class.
    public static let eventClass = fourCharCode("evcl")
    /// The attribute for an event's identifier.
    public static let eventID = fourCharCode("evid")
    /// The attribute for where an event goes.
    public static let address = fourCharCode("addr")
    /// The attribute that pairs a reply with its event.
    public static let returnID = fourCharCode("rtid")
    /// The attribute for an event's transaction.
    public static let transactionID = fourCharCode("tran")
    /// The attribute for how long an answer is waited for.
    public static let timeout = fourCharCode("timo")
    /// The attribute for how far the receiver may talk to the user.
    public static let interactionLevel = fourCharCode("inte")
    /// The attribute for where an event came from.
    public static let eventSource = fourCharCode("esrc")
    /// The attribute for the sender.
    public static let sender = fourCharCode("from")
    /// The attribute for whether an answer is wanted.
    public static let replyRequested = fourCharCode("repq")
    /// The attribute that lists the parameters a receiver may leave unread.
    public static let optionalKeywords = fourCharCode("optk")
    /// The class of the events the system defines.
    public static let coreEventClass = fourCharCode("aevt")
    /// The identifier of an answer.
    public static let answer = fourCharCode("ansr")
    /// The parameter an event is mainly about.
    public static let directObject = fourCharCode("----")
}

/// What goes wrong, with the numbers the functions answer.
public enum Failure: Int16, Error, Sendable {
    /// An argument makes no sense.
    case parameter = -50
    /// Data ended before it was whole.
    case truncated = -108
    /// No process is there to take an event.
    case processNotFound = -600
    /// A value can't be had as the type asked for.
    case coercion = -1700
    /// No item, keyword or attribute is there.
    case notFound = -1701
    /// Bytes that should stand for a descriptor don't.
    case corruptData = -1702
    /// A descriptor is not of the kind the operation is for.
    case wrongDataType = -1703
    /// A descriptor that has keywords was needed.
    case notADescriptor = -1704
    /// Something that is no Apple event was used as one.
    case notAnAppleEvent = -1707
    /// No handler took the event.
    case eventNotHandled = -1708
    /// No handler is installed.
    case handlerNotFound = -1717
    /// A place in a list does not exist.
    case illegalIndex = -1719
    /// No accessor is installed for an object.
    case accessorNotFound = -1723
    /// A descriptor that is no object specifier was to be resolved.
    case notAnObjectSpecifier = -1727
    /// A stream was written to in an order it does not allow.
    case streamBadNesting = -1737
    /// Text for building a descriptor could not be read.
    case buildSyntax = -1740
    /// A place for data is too small, or a range is outside the data.
    case bufferTooSmall = -1741
}
