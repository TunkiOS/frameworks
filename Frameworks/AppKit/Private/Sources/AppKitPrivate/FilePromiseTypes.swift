/// The pasteboard types a file promise is written as, in the order they are
/// offered, and which of them are promised rather than given at once.
public enum FilePromiseTypes {
    /// A dictionary of the promise's details, its content type among them.
    public static let metadata = "com.apple.NSFilePromiseItemMetaData"
    /// The file's name, known only once the drop's destination asks.
    public static let fileName = "com.apple.pasteboard.promised-file-name"
    /// The name the provider's delegate suggests.
    public static let suggestedFileName = "com.apple.pasteboard.promised-suggested-file-name"
    /// The type of the file's content.
    public static let contentType = "com.apple.pasteboard.promised-file-content-type"
    /// The promise's identity.
    public static let promiseID = "com.apple.pasteboard.NSFilePromiseID"

    /// Every type, in order.
    public static let all = [metadata, fileName, suggestedFileName, contentType, promiseID]

    /// Whether the type's value is given only when asked for.
    public static func isPromised(_ type: String) -> Bool { type == fileName || type == suggestedFileName }
}
