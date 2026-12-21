import Foundation

/// The speech settings of a synthesizer and the conversions to a speech engine's scales.
public struct SpeechSettings: Equatable, Sendable {
    /// Words a minute; 175 is the normal speed.
    public var rate: Float = 175
    /// Loudness from 0 to 1.
    public var volume: Float = 1
    /// The base pitch, as a note number; 44 is normal.
    public var pitchBase: Float = 44
    /// How far the pitch moves, as a note number range.
    public var pitchModulation: Float = 20
    /// How characters are read: "NORM" as words, "LTRL" letter by letter.
    public var characterMode = "NORM"
    /// How numbers are read: "NORM" as numbers, "LTRL" digit by digit.
    public var numberMode = "NORM"
    /// Whether the input is text ("TEXT") or phonemes ("PHON").
    public var inputMode = "TEXT"

    /// The normal settings.
    public init() {}

    /// The words a minute of normal speech.
    public static let normalRate: Float = 175

    /// The rate on a scale from 0 to 1 where 0.5 is normal speech, kept within the scale.
    public var engineRate: Float { min(1, max(0, 0.5 * rate / Self.normalRate)) }

    /// The pitch as a multiple of the normal pitch, kept between half and double.
    public var enginePitch: Float { min(2, max(0.5, pitchBase / 44)) }
}

/// The text of a speech dictionary's entries: each word with the way to say it.
public struct SpeechDictionary: Equatable, Sendable {
    /// The words and their pronunciations, by word.
    public private(set) var pronunciations: [String: String] = [:]
    /// The abbreviations and their spoken forms, by abbreviation.
    public private(set) var abbreviations: [String: String] = [:]

    /// An empty dictionary.
    public init() {}

    /// Adds the entries of a dictionary in the documented form: lists of
    /// entries under "Pronunciations" and "Abbreviations", each with a
    /// "Spelling" and a "Phonemes".
    public mutating func add(_ dictionary: [String: Any]) {
        for (key, entries) in [("Pronunciations", true), ("Abbreviations", false)] {
            for entry in dictionary[key] as? [[String: Any]] ?? [] {
                guard let spelling = entry["Spelling"] as? String, let phonemes = entry["Phonemes"] as? String else { continue }
                if entries { pronunciations[spelling] = phonemes } else { abbreviations[spelling] = phonemes }
            }
        }
    }

    /// The text with each abbreviation written out as it is spoken.
    public func expanded(_ text: String) -> String {
        guard !abbreviations.isEmpty else { return text }
        return text.split(separator: " ", omittingEmptySubsequences: false).map { word in
            abbreviations[String(word)] ?? String(word)
        }.joined(separator: " ")
    }
}

/// The ranges of the words of a text, for the boundaries speech stops at.
public enum SpeechBoundaries {
    /// The end of the word or sentence that contains or follows a position:
    /// `sentence` false for a word, true for a sentence.
    public static func end(of text: String, after location: Int, sentence: Bool) -> Int {
        let characters = Array(text.utf16)
        var index = max(0, min(location, characters.count))
        func isSpace(_ unit: UInt16) -> Bool { unit == 32 || unit == 9 || unit == 10 || unit == 13 }
        func isStop(_ unit: UInt16) -> Bool { unit == 46 || unit == 33 || unit == 63 }
        while index < characters.count {
            if sentence ? isStop(characters[index]) : isSpace(characters[index]) { return sentence ? index + 1 : index }
            index += 1
        }
        return characters.count
    }
}

/// What listens for spoken commands: the platform's speech recognition.
/// AppKit hands it the commands of each recognizer that listens.
public protocol SpeechCommandListener: AnyObject {
    /// Starts or changes listening for a recognizer, by number; `heard` is called with each command recognized.
    func listen(_ recognizer: Int, commands: [String], heard: @escaping (String) -> Void)
    /// Stops listening for a recognizer.
    func stopListening(_ recognizer: Int)
}

/// Where the command listener is installed. With none, nothing is heard.
public enum SpeechCommandListeners {
    nonisolated(unsafe) private static var installed: SpeechCommandListener?

    /// The listener recognizers use, nil when there is none.
    public static var current: SpeechCommandListener? {
        get { installed }
        set { installed = newValue }
    }
}
