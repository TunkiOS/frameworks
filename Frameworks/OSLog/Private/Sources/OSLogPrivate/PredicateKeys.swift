extension LogRecord {
    /// The names a store's predicate can use for what a message has.
    public static let predicateKeys: Set<String> = [
        "category", "composedMessage", "date", "eventMessage", "formatString", "logType", "messageType", "process",
        "processIdentifier", "sender", "subsystem", "threadIdentifier",
    ]
}
