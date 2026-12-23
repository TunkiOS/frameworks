import Foundation

// The conversation a reply is written in, for the keyboard's reply
// suggestions. Every property is plain storage, nil until set; strings and
// collections are copied as they are set (Swift's bridged values are copies).

@objc @implementation
extension UIConversationContext {
    @nonobjc final var thread: String?
    @nonobjc final var messages: [UIConversationContext.Entry]?
    @nonobjc final var selves: Set<String>?
    @nonobjc final var recipients: Set<String>?
    @nonobjc final var names: NSDictionary?

    @objc var threadIdentifier: String! {
        get { thread }
        set { thread = newValue }
    }

    @objc var entries: [UIConversationContext.Entry]! {
        get { messages }
        set { messages = newValue }
    }

    @objc var selfIdentifiers: Set<String>! {
        get { selves }
        set { selves = newValue }
    }

    @objc var responsePrimaryRecipientIdentifiers: Set<String>! {
        get { recipients }
        set { recipients = newValue }
    }

    @objc var participantNameByIdentifier: [String: PersonNameComponents]! {
        get { names as? [String: PersonNameComponents] }
        set { names = newValue as NSDictionary? }
    }
}

@objc @implementation
extension UIConversationContext.Entry {
    @nonobjc final var body: String?
    @nonobjc final var sender: String?
    @nonobjc final var date: NSDate?
    @nonobjc final var identifier: String?
    @nonobjc final var replyThread: String?
    @nonobjc final var recipients: Set<String>?

    @objc var text: String! {
        get { body }
        set { body = newValue }
    }

    @objc var senderIdentifier: String! {
        get { sender }
        set { sender = newValue }
    }

    @objc var sentDate: Date! {
        get { date as Date? }
        set { date = newValue as NSDate? }
    }

    @objc var entryIdentifier: String! {
        get { identifier }
        set { identifier = newValue }
    }

    @objc var replyThreadIdentifier: String? {
        get { replyThread }
        set { replyThread = newValue }
    }

    @objc var primaryRecipientIdentifiers: Set<String>! {
        get { recipients }
        set { recipients = newValue }
    }
}

@objc @implementation
extension UIMailConversationContext {
    @nonobjc final var subject: String?
    @nonobjc final var customSignature = false
    @nonobjc final var secondary: Set<String>?

    @objc var responseSubject: String! {
        get { subject }
        set { subject = newValue }
    }

    @objc var responseHasCustomSignature: Bool {
        get { customSignature }
        set { customSignature = newValue }
    }

    @objc var responseSecondaryRecipientIdentifiers: Set<String>! {
        get { secondary }
        set { secondary = newValue }
    }
}

@objc @implementation
extension UIMailConversationContext.MailEntry {
    @nonobjc final var mailKind: UIMailConversationContext.MailEntry.Kind = .none
    @nonobjc final var secondary: Set<String>?

    @objc var kind: UIMailConversationContext.MailEntry.Kind {
        get { mailKind }
        set { mailKind = newValue }
    }

    @objc var responseSecondaryRecipientIdentifiers: Set<String>! {
        get { secondary }
        set { secondary = newValue }
    }
}

@objc @implementation
extension UIMessageConversationContext {
    @nonobjc final var junk = false

    @objc var isJunk: Bool {
        get { junk }
        set { junk = newValue }
    }
}

@objc @implementation
extension UIMessageConversationContext.MessageEntry {
    @nonobjc final var kind: UIMessageConversationContext.MessageEntry.DataKind = .text
    @nonobjc final var fromSelf = false

    @objc var dataKind: UIMessageConversationContext.MessageEntry.DataKind {
        get { kind }
        set { kind = newValue }
    }

    @objc var wasSentBySelf: Bool {
        get { fromSelf }
        set { fromSelf = newValue }
    }
}
