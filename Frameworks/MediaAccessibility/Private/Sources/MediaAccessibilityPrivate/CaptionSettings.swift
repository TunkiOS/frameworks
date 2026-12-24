import Synchronization

// What a process has chosen about captions: the profile in use, when captions show, and the languages picked for them.
// Nothing here outlives the process or reaches another one: there is no preference store behind it.

/// When captions are shown. The numbers are the public interface's.
public enum CaptionDisplay: Int, Sendable {
    /// Only the captions a program marks as forced, such as a translation of a line in another language.
    case forcedOnly = 0
    /// When the spoken language is not one the listener understands.
    case automatic = 1
    /// Always.
    case alwaysOn = 2
}

/// The caption choices of one process.
public final class CaptionSettings: Sendable {
    /// The settings every caller in the process shares.
    public static let shared = CaptionSettings()

    private struct State {
        var activeID = CaptionProfile.defaultID
        var scoped: [String] = []
        var display: [Bool: CaptionDisplay] = [:]
        var languages: [Bool: [String]] = [:]
    }

    private let state = Mutex(State())

    /// Settings as a system starts with them.
    public init() {}

    /// Whether a domain is the user's. Domain 0 is the system's defaults; every other number is answered as the user's.
    @inlinable public static func isUser(domain: Int) -> Bool { domain != 0 }

    /// The identifier of the profile in use: the one of the innermost scope, or else the one set.
    public var activeProfileID: String {
        state.withLock { $0.scoped.last ?? $0.activeID }
    }

    /// Makes a profile the one in use. An identifier no profile has is kept too, and stands for the bare style.
    public func setActiveProfile(id: String) {
        state.withLock { $0.activeID = id }
    }

    /// Runs `body` with a profile in use for its length, then puts back the one before.
    public func withProfile<Result>(id: String, _ body: () throws -> Result) rethrows -> Result {
        state.withLock { $0.scoped.append(id) }
        defer { state.withLock { _ = $0.scoped.popLast() } }
        return try body()
    }

    /// The style a domain is answered with: the profile in use for the user's, and the starting style with every value
    /// used as it is for the system's.
    public func style(domain: Int) -> CaptionProfile {
        guard Self.isUser(domain: domain) else { return CaptionProfile.transparentBackground.withoutContentPreference }
        return CaptionProfile.named(activeProfileID)
    }

    /// When a domain shows captions; forced ones only until something else is set.
    public func display(domain: Int) -> CaptionDisplay {
        state.withLock { $0.display[Self.isUser(domain: domain)] ?? .forcedOnly }
    }

    /// Sets when a domain shows captions.
    public func setDisplay(_ display: CaptionDisplay, domain: Int) {
        state.withLock { $0.display[Self.isUser(domain: domain)] = display }
    }

    /// The languages picked for captions in a domain, the latest first.
    public func languages(domain: Int) -> [String] {
        state.withLock { $0.languages[Self.isUser(domain: domain)] ?? [] }
    }

    /// Puts a language in front of the ones picked, once. Answers false for text that can't be a language tag.
    public func addLanguage(_ language: String, domain: Int) -> Bool {
        guard Self.isLanguageTag(language) else { return false }
        state.withLock { state in
            var list = state.languages[Self.isUser(domain: domain)] ?? []
            list.removeAll { $0 == language }
            list.insert(language, at: 0)
            state.languages[Self.isUser(domain: domain)] = list
        }
        return true
    }

    /// Whether text has the shape of a BCP 47 tag: parts of one to eight letters or digits between hyphens, the first
    /// of them letters only.
    public static func isLanguageTag(_ text: String) -> Bool {
        let parts = text.utf8.split(separator: UInt8(ascii: "-"), omittingEmptySubsequences: false)
        guard let first = parts.first, (2...8).contains(first.count), first.allSatisfy(isLetter) else { return false }
        return parts.dropFirst().allSatisfy { (1...8).contains($0.count) && $0.allSatisfy { isLetter($0) || isDigit($0) } }
    }

    private static func isLetter(_ byte: UInt8) -> Bool {
        (UInt8(ascii: "a")...UInt8(ascii: "z")).contains(byte | 0x20)
    }

    private static func isDigit(_ byte: UInt8) -> Bool {
        (UInt8(ascii: "0")...UInt8(ascii: "9")).contains(byte)
    }
}
