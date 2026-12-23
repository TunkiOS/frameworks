import Foundation

/// What is behind nw_content_context_t: what goes with the content that is sent or received.
final class ContentContext: NSObject, OS_nw_content_context {
    struct Settings {
        var expiration: UInt64 = 0
        var priority = 0.5
        var isFinal = false
        var antecedent: ContentContext?
        /// One for each protocol, in the order they were set.
        var metadata: [Metadata] = []
    }
    /// From whom, and to whom, a message of a group is.
    struct Envelope { let remote, local: SocketAddress? }

    let identifier: Text
    let settings: Guarded<Settings>
    let envelope: Envelope?

    init(_ identifier: String, isFinal: Bool = false, metadata: [Metadata] = [], envelope: Envelope? = nil) {
        self.identifier = Text(identifier)
        settings = Guarded(Settings(isFinal: isFinal, metadata: metadata))
        self.envelope = envelope
    }

    static let defaultMessage = ContentContext("Default Message")
    static let finalMessage = ContentContext("Final Message", isFinal: true)
    static let defaultStream = ContentContext("Default Stream", isFinal: true)

    func metadata(_ definition: Definition) -> Metadata? { settings.value.metadata.first { $0.definition.isSame(as: definition) } }
    override var description: String { "<nw_content_context \(identifier.string)>" }
}

@_cdecl("nw_content_context_create") public func createContext(_ identifier: CText?) -> Unmanaged<AnyObject>? {
    owned(identifier.map { ContentContext(String(cString: $0)) })
}
@_cdecl("nw_content_context_get_identifier") public func contextIdentifier(_ object: AnyObject?) -> CText? { (object as? ContentContext)?.identifier.pointer }
@_cdecl("nw_content_context_get_is_final") public func contextIsFinal(_ object: AnyObject?) -> Bool { (object as? ContentContext)?.settings.value.isFinal ?? false }
@_cdecl("nw_content_context_set_is_final") public func setContextIsFinal(_ object: AnyObject?, _ isFinal: Bool) {
    (object as? ContentContext)?.settings.access { $0.isFinal = isFinal }
}
@_cdecl("nw_content_context_get_expiration_milliseconds") public func contextExpiration(_ object: AnyObject?) -> UInt64 {
    (object as? ContentContext)?.settings.value.expiration ?? 0
}
@_cdecl("nw_content_context_set_expiration_milliseconds") public func setContextExpiration(_ object: AnyObject?, _ milliseconds: UInt64) {
    (object as? ContentContext)?.settings.access { $0.expiration = milliseconds }
}
@_cdecl("nw_content_context_get_relative_priority") public func contextPriority(_ object: AnyObject?) -> Double { (object as? ContentContext)?.settings.value.priority ?? 0 }
/// QUIRK: a priority that isn't from 0 to 1 changes nothing. Observed on macOS 27.0; Tests/main.m, "contexts".
@_cdecl("nw_content_context_set_relative_priority") public func setContextPriority(_ object: AnyObject?, _ priority: Double) {
    if 0...1 ~= priority { (object as? ContentContext)?.settings.access { $0.priority = priority } }
}
@_cdecl("nw_content_context_copy_antecedent") public func contextAntecedent(_ object: AnyObject?) -> Unmanaged<AnyObject>? {
    owned((object as? ContentContext)?.settings.value.antecedent)
}
@_cdecl("nw_content_context_set_antecedent") public func setContextAntecedent(_ object: AnyObject?, _ antecedent: AnyObject?) {
    guard let object = object as? ContentContext else { return }
    var settings = object.settings.value
    settings.antecedent = antecedent as? ContentContext
    object.settings.value = settings
}
@_cdecl("nw_content_context_copy_protocol_metadata") public func contextMetadata(_ object: AnyObject?, _ definition: AnyObject?) -> Unmanaged<AnyObject>? {
    owned((definition as? Definition).flatMap { (object as? ContentContext)?.metadata($0) })
}
@_cdecl("nw_content_context_set_metadata_for_protocol") public func setContextMetadata(_ object: AnyObject?, _ metadata: AnyObject?) {
    guard let object = object as? ContentContext, let metadata = metadata as? Metadata else { return }
    var settings = object.settings.value
    settings.metadata.removeAll { $0.definition.isSame(as: metadata.definition) }
    settings.metadata.append(metadata)
    object.settings.value = settings
}
@_cdecl("nw_content_context_foreach_protocol_metadata")
public func eachContextMetadata(_ object: AnyObject?, _ body: @convention(block) (AnyObject, AnyObject) -> Void) {
    (object as? ContentContext)?.settings.value.metadata.forEach { body($0.definition, $0) }
}

/// An object for one of the constants, which keeps it for good.
@_cdecl("NetworkStandardObject") func standardObject(_ number: Int32) -> Unmanaged<AnyObject>? {
    owned([ContentContext.defaultMessage, ContentContext.finalMessage, ContentContext.defaultStream, PrivacyContext.standard][Int(number)])
}
