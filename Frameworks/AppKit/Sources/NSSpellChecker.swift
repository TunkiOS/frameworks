#if os(macOS)
import Foundation
import AppKitPrivate

// The spell checker checks words against the system's word list
// (/usr/share/dict/words) and the words learned in this process, ignoring
// case. It keeps the words each document ignores by the document's tag.
// Behaviour marked QUIRK was read from the system's NSSpellChecker
// (macOS 27.0.1) through its public API and is pinned by SpellCheckerTests.

/// The checker every caller shares.
nonisolated(unsafe) private var sharedChecker: NSSpellChecker?
/// The last document tag given out.
nonisolated(unsafe) private var lastDocumentTag = 0
/// The English variants that can be checked with the word list.
private let englishLanguages = ["en", "en_AU", "en_CA", "en_GB", "en_US"]

/// The word list, loaded once for the process.
private let systemDictionary = SpellingDictionary.system()

@objc @implementation
extension NSSpellChecker {
    @nonobjc private final var dictionary: SpellingDictionary { systemDictionary }
    @nonobjc private var learned: Set<String> = []
    @nonobjc private var ignored: [Int: [String]] = [:]
    private var checkedLanguage = "en"
    private var identifiesLanguages = true
    private var madeSpellingPanel: NSPanel?
    private var madeSubstitutionsPanel: NSPanel?
    private var accessory: NSView?
    private var substitutionsAccessory: NSViewController?
    private var wordField = ""
    /// The number of the last checking or candidates request.
    private var lastSequenceNumber = 0

    /// A panel that is never shown: the spelling and substitutions panels have no controls here.
    @nonobjc private static func hiddenPanel(_ title: String) -> NSPanel {
        let panel = NSPanel(contentRect: NSRect(x: 0, y: 0, width: 400, height: 300), styleMask: [.titled, .closable, .utilityWindow],
                            backing: .buffered, defer: true)
        panel.title = title
        return panel
    }

    /// The spelling panel, made the first time it is asked for.
    @objc var spellingPanel: NSPanel {
        if let madeSpellingPanel { return madeSpellingPanel }
        let panel = Self.hiddenPanel("Spelling and Grammar")
        madeSpellingPanel = panel
        return panel
    }

    /// The substitutions panel, made the first time it is asked for.
    @objc var substitutionsPanel: NSPanel {
        if let madeSubstitutionsPanel { return madeSubstitutionsPanel }
        let panel = Self.hiddenPanel("Substitutions")
        madeSubstitutionsPanel = panel
        return panel
    }

    /// No correction indicator is shown, so the handler is never called.
    @objc(showCorrectionIndicatorOfType:primaryString:alternativeStrings:forStringInRect:view:completionHandler:)
    func showCorrectionIndicator(of type: NSSpellChecker.CorrectionIndicatorType, primaryString: String, alternativeStrings: [String],
                                 forStringIn rectOfTypedString: NSRect, view: NSView, completionHandler completionBlock: ((String?) -> Void)?) {}

    @nonobjc private static func userSetting(_ key: String) -> Bool { UserDefaults.standard.bool(forKey: key) }

    /// The user's text replacement setting.
    @objc(automaticTextReplacementEnabled) class var isAutomaticTextReplacementEnabled: Bool {
        @objc(isAutomaticTextReplacementEnabled) get { userSetting("NSAutomaticTextReplacementEnabled") }
    }
    /// The user's spelling correction setting.
    @objc(automaticSpellingCorrectionEnabled) class var isAutomaticSpellingCorrectionEnabled: Bool {
        @objc(isAutomaticSpellingCorrectionEnabled) get { userSetting("NSAutomaticSpellingCorrectionEnabled") }
    }
    /// The user's smart quotes setting.
    @objc(automaticQuoteSubstitutionEnabled) class var isAutomaticQuoteSubstitutionEnabled: Bool {
        @objc(isAutomaticQuoteSubstitutionEnabled) get { userSetting("NSAutomaticQuoteSubstitutionEnabled") }
    }
    /// The user's smart dashes setting.
    @objc(automaticDashSubstitutionEnabled) class var isAutomaticDashSubstitutionEnabled: Bool {
        @objc(isAutomaticDashSubstitutionEnabled) get { userSetting("NSAutomaticDashSubstitutionEnabled") }
    }

    /// The shared checker, made the first time it is asked for.
    @objc(sharedSpellChecker) class var shared: NSSpellChecker {
        get {
            if let sharedChecker { return sharedChecker }
            let checker = NSSpellChecker()
            sharedChecker = checker
            return checker
        }
    }

    /// Whether the shared checker was made.
    @objc class var sharedSpellCheckerExists: Bool { sharedChecker != nil }

    /// Tags count up from 1.
    /// QUIRK: the first two tags of a process are 1 and 2; observed on macOS 27.0.1, pinned by SpellCheckerTests.
    @objc class func uniqueSpellDocumentTag() -> Int {
        lastDocumentTag += 1
        return lastDocumentTag
    }

    @nonobjc private final func ignoredSet(_ tag: Int) -> Set<String> { Set((ignored[tag] ?? []).map { $0.lowercased() }) }

    /// The first misspelled word after the offset.
    /// QUIRK: from an offset past 0, a word starting at the offset is skipped, and checked only when wrapping; the word count is
    /// the number of words looked at, or -1 when there were none; observed on macOS 27.0.1, pinned by SpellCheckerTests.
    @objc(checkSpellingOfString:startingAt:language:wrap:inSpellDocumentWithTag:wordCount:)
    func checkSpelling(of stringToCheck: String, startingAt startingOffset: Int, language: String?, wrap wrapFlag: Bool,
                       inSpellDocumentWithTag tag: Int, wordCount: UnsafeMutablePointer<Int>?) -> NSRange {
        let found = dictionary.firstMisspelled(in: stringToCheck, from: startingOffset, wrap: wrapFlag, ignoring: ignoredSet(tag).union(learned))
        wordCount?.pointee = found.count == 0 ? -1 : found.count
        guard let word = found.word else { return NSRange(location: NSNotFound, length: 0) }
        return NSRange(location: word.location, length: word.length)
    }

    /// The first misspelled word after the offset, without wrapping.
    @objc(checkSpellingOfString:startingAt:) func checkSpelling(of stringToCheck: String, startingAt startingOffset: Int) -> NSRange {
        checkSpelling(of: stringToCheck, startingAt: startingOffset, language: nil, wrap: false, inSpellDocumentWithTag: 0, wordCount: nil)
    }

    /// The words, with hyphens and apostrophes joining their parts.
    /// QUIRK: an empty string has -1 words, and "don't stop-it" has 2; observed on macOS 27.0.1, pinned by SpellCheckerTests.
    @objc(countWordsInString:language:) func countWords(in stringToCount: String, language: String?) -> Int {
        let count = SpellingDictionary.words(in: stringToCount).count
        return count == 0 ? -1 : count
    }

    /// Words spelled the same, ignoring case, are ignored in the document.
    /// QUIRK: ignoring "wrold" also ignores "Wrold"; observed on macOS 27.0.1, pinned by SpellCheckerTests.
    @objc(ignoreWord:inSpellDocumentWithTag:) func ignoreWord(_ wordToIgnore: String, inSpellDocumentWithTag tag: Int) {
        if !(ignored[tag] ?? []).contains(wordToIgnore) { ignored[tag, default: []].append(wordToIgnore) }
    }

    /// The ignored words, in alphabetical order.
    /// QUIRK: the words come back sorted, and nil for a document with none; observed on macOS 27.0.1, pinned by SpellCheckerTests.
    @objc(ignoredWordsInSpellDocumentWithTag:) func ignoredWordsInSpellDocument(withTag tag: Int) -> [String]? {
        guard let words = ignored[tag], !words.isEmpty else { return nil }
        return words.sorted()
    }

    @objc(setIgnoredWords:inSpellDocumentWithTag:) func setIgnoredWords(_ words: [String], inSpellDocumentWithTag tag: Int) {
        ignored[tag] = words
    }

    /// The guesses for the word in the range.
    @objc(guessesForWordRange:inString:language:inSpellDocumentWithTag:)
    func guesses(forWordRange range: NSRange, in string: String, language: String?, inSpellDocumentWithTag tag: Int) -> [String]? {
        guard range.length > 0, range.location != NSNotFound, NSMaxRange(range) <= (string as NSString).length else { return nil }
        return dictionary.guesses(for: (string as NSString).substring(with: range))
    }

    /// The first guess for a misspelled word.
    /// QUIRK: a known word has no correction; observed on macOS 27.0.1, pinned by SpellCheckerTests.
    @objc(correctionForWordRange:inString:language:inSpellDocumentWithTag:)
    func correction(forWordRange range: NSRange, in string: String, language: String, inSpellDocumentWithTag tag: Int) -> String? {
        guard range.length > 0, range.location != NSNotFound, NSMaxRange(range) <= (string as NSString).length else { return nil }
        let word = (string as NSString).substring(with: range)
        if dictionary.isKnown(word) || learned.contains(word.lowercased()) || ignoredSet(tag).contains(word.lowercased()) { return nil }
        return dictionary.guesses(for: word).first
    }

    /// The words that start with the partial word.
    @objc(completionsForPartialWordRange:inString:language:inSpellDocumentWithTag:)
    func completions(forPartialWordRange range: NSRange, in string: String, language: String?, inSpellDocumentWithTag tag: Int) -> [String]? {
        guard range.location != NSNotFound, NSMaxRange(range) <= (string as NSString).length else { return nil }
        return dictionary.completions(for: (string as NSString).substring(with: range))
    }

    /// Forgets the document's ignored words.
    /// QUIRK: after closing, the document's ignored words are nil and the words are misspelled again; observed on macOS 27.0.1, pinned by SpellCheckerTests.
    @objc(closeSpellDocumentWithTag:) func closeSpellDocument(withTag tag: Int) { ignored[tag] = nil }

    @objc(dismissCorrectionIndicatorForView:) func dismissCorrectionIndicator(for view: NSView) {}
    @objc(updateSpellingPanelWithMisspelledWord:) func updateSpellingPanel(withMisspelledWord word: String) {}

    /// The English variants.
    @objc var availableLanguages: [String] { englishLanguages }
    /// English.
    @objc var userPreferredLanguages: [String] { ["en"] }
    @objc var automaticallyIdentifiesLanguages: Bool { get { identifiesLanguages } set { identifiesLanguages = newValue } }

    /// Learned words are known for the rest of the process.
    @objc(learnWord:) func learnWord(_ word: String) { learned.insert(word.lowercased()) }
    @objc(hasLearnedWord:) func hasLearnedWord(_ word: String) -> Bool { learned.contains(word.lowercased()) }
    @objc(unlearnWord:) func unlearnWord(_ word: String) { learned.remove(word.lowercased()) }

    /// English by default.
    @objc func language() -> String { checkedLanguage }

    /// Takes an available language; refuses any other.
    /// QUIRK: an unknown language is refused and the language stays; observed on macOS 27.0.1, pinned by SpellCheckerTests.
    @objc(setLanguage:) func setLanguage(_ language: String) -> Bool {
        guard englishLanguages.contains(language) else { return false }
        checkedLanguage = language
        return true
    }

    // MARK: Text checking

    /// No grammar checking is done here.
    /// QUIRK: the system found no problem in "This are a test." either; observed on macOS 27.0.1, pinned by SpellCheckerMoreTests.
    @objc(checkGrammarOfString:startingAt:language:wrap:inSpellDocumentWithTag:details:)
    func checkGrammar(of stringToCheck: String, startingAt startingOffset: Int, language: String?, wrap wrapFlag: Bool,
                      inSpellDocumentWithTag tag: Int, details: AutoreleasingUnsafeMutablePointer<NSArray?>?) -> NSRange {
        details?.pointee = nil
        return NSRange(location: NSNotFound, length: 0)
    }

    @objc(checkString:range:types:options:inSpellDocumentWithTag:orthography:wordCount:)
    func check(_ stringToCheck: String, range: NSRange, types checkingTypes: NSTextCheckingTypes, options: [NSSpellChecker.OptionKey: Any]? = nil,
               inSpellDocumentWithTag tag: Int, orthography: AutoreleasingUnsafeMutablePointer<NSOrthography?>?, wordCount: UnsafeMutablePointer<Int>?) -> [NSTextCheckingResult] {
        let text = stringToCheck as NSString
        guard range.location != NSNotFound, NSMaxRange(range) <= text.length else { return [] }
        let found = NSOrthography.defaultOrthography(forLanguage: checkedLanguage)
        orthography?.pointee = found
        let checked = text.substring(to: NSMaxRange(range))
        wordCount?.pointee = countWords(in: text.substring(with: range), language: nil)
        var results: [NSTextCheckingResult] = []
        if checkingTypes & NSTextCheckingResult.CheckingType.orthography.rawValue != 0 {
            results.append(NSTextCheckingResult.orthographyCheckingResult(range: range, orthography: found))
        }
        if checkingTypes & NSTextCheckingResult.CheckingType.spelling.rawValue != 0 {
            var start = range.location
            while start < NSMaxRange(range) {
                let word = checkSpelling(of: checked, startingAt: start, language: nil, wrap: false, inSpellDocumentWithTag: tag, wordCount: nil)
                guard word.location != NSNotFound, word.length > 0, word.location >= start else { break }
                results.append(NSTextCheckingResult.spellCheckingResult(range: word))
                start = NSMaxRange(word)
            }
        }
        return results
    }

    /// The number of the next request.
    @nonobjc private final func nextSequenceNumber() -> Int {
        lastSequenceNumber += 1
        return lastSequenceNumber
    }

    /// QUIRK: the handler is called on a thread other than the main one; observed on macOS 27.0.1, pinned by SpellCheckerMoreTests.
    @objc(requestCheckingOfString:range:types:options:inSpellDocumentWithTag:completionHandler:)
    func requestChecking(of stringToCheck: String, range: NSRange, types checkingTypes: NSTextCheckingTypes, options: [NSSpellChecker.OptionKey: Any]? = nil,
                         inSpellDocumentWithTag tag: Int, completionHandler: ((Int, [NSTextCheckingResult], NSOrthography, Int) -> Void)? = nil) -> Int {
        let number = nextSequenceNumber()
        var orthography: NSOrthography?
        var words = 0
        let results = check(stringToCheck, range: range, types: checkingTypes, options: options, inSpellDocumentWithTag: tag, orthography: &orthography, wordCount: &words)
        let found = orthography ?? NSOrthography.defaultOrthography(forLanguage: checkedLanguage)
        if let completionHandler {
            DispatchQueue.global().async { completionHandler(number, results, found, words) }
        }
        return number
    }

    @objc(requestCandidatesForSelectedRange:inString:types:options:inSpellDocumentWithTag:completionHandler:)
    func requestCandidates(forSelectedRange selectedRange: NSRange, in stringToCheck: String, types checkingTypes: NSTextCheckingTypes,
                           options: [NSSpellChecker.OptionKey: Any]? = nil, inSpellDocumentWithTag tag: Int,
                           completionHandler: ((Int, [NSTextCheckingResult]) -> Void)? = nil) -> Int {
        let number = nextSequenceNumber()
        let units = Array(stringToCheck.utf16)
        var candidates: [NSTextCheckingResult] = []
        if selectedRange.location != NSNotFound, selectedRange.location <= units.count {
            var start = selectedRange.location
            while start > 0, let scalar = Unicode.Scalar(units[start - 1]), CharacterSet.letters.contains(scalar) { start -= 1 }
            let word = NSRange(location: start, length: selectedRange.location - start)
            if word.length > 0 {
                let guesses = guesses(forWordRange: word, in: stringToCheck, language: nil, inSpellDocumentWithTag: tag) ?? []
                candidates = guesses.map { NSTextCheckingResult.correctionCheckingResult(range: word, replacementString: $0) }
            }
        }
        if let completionHandler {
            DispatchQueue.global().async { completionHandler(number, candidates) }
        }
        return number
    }

    @objc(menuForResult:string:options:atLocation:inView:)
    func menu(for result: NSTextCheckingResult, string checkedString: String, options: [NSSpellChecker.OptionKey: Any]? = nil, atLocation location: NSPoint, in view: NSView) -> NSMenu? { nil }

    @objc(userQuotesArrayForLanguage:) func userQuotesArray(forLanguage language: String) -> [String] { ["\u{201C}", "\u{201D}", "\u{2018}", "\u{2019}"] }

    @objc var userReplacementsDictionary: [String: String] { [:] }

    @objc(updateSpellingPanelWithGrammarString:detail:) func updateSpellingPanel(withGrammarString string: String, detail: [String: Any]) {}

    @objc var accessoryView: NSView? {
        get { accessory }
        set { accessory = newValue }
    }

    @objc var substitutionsPanelAccessoryViewController: NSViewController? {
        get { substitutionsAccessory }
        set { substitutionsAccessory = newValue }
    }

    @objc func updatePanels() {}

    @objc(ignoreGrammarRange:inSentence:inSpellDocumentWithTag:) func ignoreGrammarRange(_ grammarRange: NSRange, inSentence sentence: String, inSpellDocumentWithTag tag: Int) {}

    /// QUIRK: no language is given for a word; observed on macOS 27.0.1, pinned by SpellCheckerMoreTests.
    @objc(languageForWordRange:inString:orthography:) func language(forWordRange range: NSRange, in string: String, orthography: NSOrthography?) -> String? { nil }

    @objc(recordResponse:toCorrection:forWord:language:inSpellDocumentWithTag:)
    func record(_ response: NSSpellChecker.CorrectionResponse, toCorrection correction: String, forWord word: String, language: String?, inSpellDocumentWithTag tag: Int) {}

    @objc(showInlinePredictionForCandidates:client:) func showInlinePrediction(forCandidates candidates: [NSTextCheckingResult], client: any NSTextInputClient) {}

    @objc(preventsAutocorrectionBeforeString:language:) func preventsAutocorrection(before string: String, language: String?) -> Bool { false }

    /// QUIRK: a space goes before ".", ",", ";", ":", "!", "?" and closing brackets and quotes, not before letters; observed on macOS 27.0.1
    /// for "." and "b", pinned by SpellCheckerMoreTests.
    @objc(deletesAutospaceBetweenString:andString:language:)
    func deletesAutospaceBetweenString(_ precedingString: String, andString followingString: String, language: String?) -> Bool {
        guard let first = followingString.unicodeScalars.first else { return false }
        return ".,;:!?)]}\u{201D}\u{2019}".unicodeScalars.contains(first)
    }

    @objc(setWordFieldStringValue:) func setWordFieldStringValue(_ string: String) { wordField = string }

    /// A user setting that is on when it is not set.
    @nonobjc private static func userSettingOn(_ key: String) -> Bool { UserDefaults.standard.object(forKey: key) as? Bool ?? true }

    @objc(automaticCapitalizationEnabled) class var isAutomaticCapitalizationEnabled: Bool {
        @objc(isAutomaticCapitalizationEnabled) get { userSettingOn("NSAutomaticCapitalizationEnabled") }
    }
    @objc(automaticPeriodSubstitutionEnabled) class var isAutomaticPeriodSubstitutionEnabled: Bool {
        @objc(isAutomaticPeriodSubstitutionEnabled) get { userSettingOn("NSAutomaticPeriodSubstitutionEnabled") }
    }
    @objc(automaticTextCompletionEnabled) class var isAutomaticTextCompletionEnabled: Bool {
        @objc(isAutomaticTextCompletionEnabled) get { userSettingOn("NSAutomaticTextCompletionEnabled") }
    }
    @objc(automaticInlinePredictionEnabled) class var isAutomaticInlinePredictionEnabled: Bool {
        @objc(isAutomaticInlinePredictionEnabled) get { userSettingOn("NSAutomaticInlinePredictionEnabled") }
    }
}
#endif
