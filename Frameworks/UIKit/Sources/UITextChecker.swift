import Foundation
import UIKitPrivate

// Spell checking against the system's word list (/usr/share/dict/words),
// through UIKitPrivate's SpellingDictionary. It is an English list, so
// English is the only language; another language finds nothing. Learned
// words are kept for the life of the process.

private let systemDictionary = SpellingDictionary.system()
nonisolated(unsafe) private var learnedWords = Set<String>()
private let learnedLock = NSLock()

/// The checker's ignored words, in an object of their own.
final class CheckerValues {
    var ignored: [String]?
}

@objc @implementation
extension UITextChecker {
    @nonobjc private let checker = CheckerValues()

    /// QUIRK: an unknown language finds no misspelled word, and an offset before the range starts at the range's start;
    /// observed on Mac Catalyst 27.0, pinned by TextTests.
    @objc(rangeOfMisspelledWordInString:range:startingAt:wrap:language:)
    func rangeOfMisspelledWord(in stringToCheck: String, range: NSRange, startingAt startingOffset: Int, wrap wrapFlag: Bool, language: String) -> NSRange {
        let notFound = NSRange(location: NSNotFound, length: 0)
        let text = stringToCheck as NSString
        let clamped = NSIntersectionRange(range, NSRange(location: 0, length: text.length))
        guard UITextChecker.knows(language), clamped.length > 0 else { return notFound }
        let part = text.substring(with: clamped)
        let start = max(startingOffset - clamped.location, 0)
        let ignored = Set((checker.ignored ?? []).map { $0.lowercased() }).union(UITextChecker.learned)
        guard let word = systemDictionary.firstMisspelled(in: part, from: start, wrap: wrapFlag, ignoring: ignored).word else { return notFound }
        return NSRange(location: clamped.location + word.location, length: word.length)
    }

    @objc(guessesForWordRange:inString:language:)
    func guesses(forWordRange range: NSRange, in string: String, language: String) -> [String]? {
        guard UITextChecker.knows(language), NSMaxRange(range) <= (string as NSString).length else { return nil }
        return systemDictionary.guesses(for: (string as NSString).substring(with: range))
    }

    @objc(completionsForPartialWordRange:inString:language:)
    func completions(forPartialWordRange range: NSRange, in string: String, language: String) -> [String]? {
        guard UITextChecker.knows(language), NSMaxRange(range) <= (string as NSString).length else { return nil }
        return systemDictionary.completions(for: (string as NSString).substring(with: range))
    }

    @objc(ignoreWord:) func ignoreWord(_ wordToIgnore: String) {
        var words = checker.ignored ?? []
        if !words.contains(wordToIgnore) { words.append(wordToIgnore) }
        checker.ignored = words
    }

    @objc var ignoredWords: [String]? {
        get { checker.ignored }
        set { checker.ignored = newValue }
    }

    @objc(learnWord:) class func learnWord(_ word: String) {
        learnedLock.withLock { _ = learnedWords.insert(word.lowercased()) }
    }

    @objc(hasLearnedWord:) class func hasLearnedWord(_ word: String) -> Bool {
        learnedLock.withLock { learnedWords.contains(word.lowercased()) }
    }

    @objc(unlearnWord:) class func unlearnWord(_ word: String) {
        learnedLock.withLock { _ = learnedWords.remove(word.lowercased()) }
    }

    /// English, when the system has a word list.
    @objc class var availableLanguages: [String] { systemDictionary.words.isEmpty ? [] : ["en_US"] }

    @objc(requestGrammarCheckingOfString:range:waitForAllResults:completionHandler:)
    func requestGrammarChecking(of stringToCheck: String, range: NSRange, waitForAllResults: Bool, completionHandler: (([NSTextCheckingResult]) -> Void)?) {
        completionHandler?([])
    }

    @objc(ignoreGrammarRange:inSentence:) func ignoreGrammarRange(_ grammarRange: NSRange, inSentence sentence: String) {}
}

extension UITextChecker {
    @nonobjc fileprivate static var learned: Set<String> { learnedLock.withLock { learnedWords } }

    @nonobjc fileprivate static func knows(_ language: String) -> Bool {
        !systemDictionary.words.isEmpty && (language.hasPrefix("en") || language.isEmpty)
    }
}
