#if os(macOS)
import AppKitPrivate
import AVFAudio
import Foundation

/// How many synthesizers of the application are speaking.
nonisolated(unsafe) private var speakingSynthesizers = 0

/// Hears the speech engine and tells the synthesizer.
private final class SpeechEngineObserver: NSObject, AVSpeechSynthesizerDelegate {
    weak var owner: NSSpeechSynthesizer?

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, willSpeakRangeOfSpeechString characterRange: NSRange, utterance: AVSpeechUtterance) {
        owner?.engineWillSpeak(characterRange)
    }

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        owner?.engineDidEnd(finished: true)
    }

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        owner?.engineDidEnd(finished: false)
    }
}

private final class SpeechState {
    var voice: String?
    var settings = SpeechSettings()
    var dictionary = SpeechDictionary()
    var usesFeedbackWindow = false
    weak var delegate: NSSpeechSynthesizerDelegate?
    var engine: AVSpeechSynthesizer?
    let observer = SpeechEngineObserver()
    var speaking = false
    var paused = false
    var text = ""
    var spokenUpTo = 0
    /// Where to stop or pause when a word or sentence ends: the position and whether to pause.
    var pending: (location: Int, pause: Bool)?
    var file: AVAudioFile?
}

/// The identifiers and names of the system's voices, by name.
private func systemVoices() -> [AVSpeechSynthesisVoice] {
    AVSpeechSynthesisVoice.speechVoices().sorted { ($0.name, $0.identifier) < ($1.name, $1.identifier) }
}

@objc @implementation
extension NSSpeechSynthesizer {
    @nonobjc private var speech = SpeechState()

    /// A synthesizer of the voice, or of the default voice.
    /// QUIRK: a voice the system does not have is accepted and kept, as on macOS 27.0.1; pinned by SpeechTests.
    @objc(initWithVoice:) init?(voice: NSSpeechSynthesizer.VoiceName?) {
        super.init()
        speech.voice = voice?.rawValue
        speech.observer.owner = self
    }

    /// Speaks the text aloud.
    @objc(startSpeakingString:) func startSpeaking(_ string: String) -> Bool {
        begin(string, file: nil)
    }

    /// Speaks the text into an audio file at the URL.
    @objc(startSpeakingString:toURL:) func startSpeaking(_ string: String, to url: URL) -> Bool {
        begin(string, file: url)
    }

    @nonobjc private final func begin(_ string: String, file url: URL?) -> Bool {
        if speech.speaking { stopSpeaking() }
        let engine = AVSpeechSynthesizer()
        engine.delegate = speech.observer
        speech.engine = engine
        speech.text = string
        speech.spokenUpTo = 0
        speech.pending = nil
        speech.paused = false
        let utterance = AVSpeechUtterance(string: speech.dictionary.expanded(string))
        utterance.voice = currentVoice
        utterance.rate = min(AVSpeechUtteranceMaximumSpeechRate, max(AVSpeechUtteranceMinimumSpeechRate, speech.settings.engineRate))
        utterance.volume = speech.settings.volume
        utterance.pitchMultiplier = speech.settings.enginePitch
        setSpeaking(true)
        if let url {
            speech.file = nil
            try? FileManager.default.removeItem(at: url)
            engine.write(utterance) { [weak self] buffer in
                guard let self, let pcm = buffer as? AVAudioPCMBuffer else { return }
                if pcm.frameLength == 0 {
                    self.speech.file = nil
                    DispatchQueue.main.async { self.engineDidEnd(finished: true) }
                    return
                }
                if self.speech.file == nil {
                    self.speech.file = try? AVAudioFile(forWriting: url, settings: pcm.format.settings,
                                                        commonFormat: pcm.format.commonFormat, interleaved: pcm.format.isInterleaved)
                }
                try? self.speech.file?.write(from: pcm)
            }
        } else {
            engine.speak(utterance)
        }
        return true
    }

    @nonobjc private final var currentVoice: AVSpeechSynthesisVoice? {
        if let voice = speech.voice, let found = AVSpeechSynthesisVoice(identifier: voice) { return found }
        return AVSpeechSynthesisVoice(identifier: NSSpeechSynthesizer.defaultVoice.rawValue)
    }

    @nonobjc private final func setSpeaking(_ speaking: Bool) {
        guard speech.speaking != speaking else { return }
        speech.speaking = speaking
        speakingSynthesizers += speaking ? 1 : -1
    }

    /// The engine is about to speak a range: the delegate hears of the word, and a pending stop or pause happens.
    @nonobjc fileprivate final func engineWillSpeak(_ range: NSRange) {
        if let pending = speech.pending, range.location >= pending.location {
            speech.pending = nil
            if pending.pause {
                speech.paused = true
                speech.engine?.pauseSpeaking(at: .immediate)
            } else {
                speech.engine?.stopSpeaking(at: .immediate)
            }
            return
        }
        speech.spokenUpTo = range.location
        let text = speech.text as NSString
        if NSMaxRange(range) <= text.length {
            delegate?.speechSynthesizer?(self, willSpeakWord: range, of: speech.text)
        }
    }

    /// The engine finished or was cancelled.
    @nonobjc fileprivate final func engineDidEnd(finished: Bool) {
        guard speech.speaking else { return }
        setSpeaking(false)
        speech.paused = false
        speech.engine = nil
        delegate?.speechSynthesizer?(self, didFinishSpeaking: finished)
    }

    /// Whether the synthesizer is speaking, a paused one included.
    @objc(speaking) var isSpeaking: Bool {
        @objc(isSpeaking) get { speech.speaking }
    }

    /// Stops at once; the delegate hears that speech did not finish.
    @objc func stopSpeaking() {
        guard speech.speaking else { return }
        if let engine = speech.engine, engine.isSpeaking || engine.isPaused {
            engine.stopSpeaking(at: .immediate)
        }
        engineDidEnd(finished: false)
    }

    /// Stops at once or when the word or sentence being spoken ends.
    @objc(stopSpeakingAtBoundary:) func stopSpeaking(at boundary: NSSpeechSynthesizer.Boundary) {
        guard boundary != .immediateBoundary else { return stopSpeaking() }
        speech.pending = (SpeechBoundaries.end(of: speech.text, after: speech.spokenUpTo, sentence: boundary == .sentenceBoundary), false)
    }

    /// Pauses at once or when the word or sentence being spoken ends.
    @objc(pauseSpeakingAtBoundary:) func pauseSpeaking(at boundary: NSSpeechSynthesizer.Boundary) {
        guard speech.speaking else { return }
        if boundary == .immediateBoundary {
            speech.paused = true
            speech.engine?.pauseSpeaking(at: .immediate)
        } else {
            speech.pending = (SpeechBoundaries.end(of: speech.text, after: speech.spokenUpTo, sentence: boundary == .sentenceBoundary), true)
        }
    }

    /// Goes on after a pause.
    @objc func continueSpeaking() {
        guard speech.paused else { return }
        speech.paused = false
        speech.engine?.continueSpeaking()
    }

    /// The object told of words and the end.
    @objc weak var delegate: NSSpeechSynthesizerDelegate? {
        get { speech.delegate }
        set { speech.delegate = newValue }
    }

    /// The voice set, or the default voice.
    @objc func voice() -> NSSpeechSynthesizer.VoiceName? {
        NSSpeechSynthesizer.VoiceName(rawValue: speech.voice ?? NSSpeechSynthesizer.defaultVoice.rawValue)
    }

    /// Sets the voice; nil goes back to the default.
    @objc(setVoice:) func setVoice(_ voice: NSSpeechSynthesizer.VoiceName?) -> Bool {
        speech.voice = voice?.rawValue
        return true
    }

    /// Words a minute.
    @objc var rate: Float {
        get { speech.settings.rate }
        set { speech.settings.rate = newValue }
    }

    /// Loudness from 0 to 1.
    @objc var volume: Float {
        get { speech.settings.volume }
        set { speech.settings.volume = min(1, max(0, newValue)) }
    }

    /// Whether the feedback window is used; it is kept only.
    @objc var usesFeedbackWindow: Bool {
        get { speech.usesFeedbackWindow }
        set { speech.usesFeedbackWindow = newValue }
    }

    /// Adds the words and abbreviations of the dictionary.
    @objc(addSpeechDictionary:) func addSpeechDictionary(_ speechDictionary: [NSSpeechSynthesizer.DictionaryKey: Any]) {
        var plain: [String: Any] = [:]
        for (key, value) in speechDictionary { plain[key.rawValue] = value }
        speech.dictionary.add(plain)
    }

    /// The phonemes of the text, which cannot be given here.
    /// QUIRK: the system's answer was empty on macOS 27.0.1 too; pinned by SpeechTests.
    @objc(phonemesFromText:) func phonemes(from text: String) -> String { "" }

    /// The rate, volume, pitch, modes and status of the channel.
    @objc(objectForProperty:error:) func object(forProperty property: NSSpeechSynthesizer.SpeechPropertyKey) throws -> Any {
        switch property.rawValue {
        case "rate": return NSNumber(value: speech.settings.rate)
        case "volm": return NSNumber(value: speech.settings.volume)
        case "pbas": return NSNumber(value: speech.settings.pitchBase)
        case "pmod": return NSNumber(value: speech.settings.pitchModulation)
        case "char": return speech.settings.characterMode
        case "nmod": return speech.settings.numberMode
        case "inpt": return speech.settings.inputMode
        case "stat":
            let left = speech.speaking ? max(0, (speech.text as NSString).length - speech.spokenUpTo) : 0
            return ["OutputBusy": NSNumber(value: speech.speaking), "OutputPaused": NSNumber(value: speech.paused),
                    "NumberOfCharactersLeft": NSNumber(value: left), "PhonemeCode": NSNumber(value: -1)] as NSDictionary
        default:
            throw NSError(domain: NSOSStatusErrorDomain, code: -50)
        }
    }

    /// Sets the rate, volume, pitch or a mode of the channel.
    @objc(setObject:forProperty:error:) func setObject(_ object: Any?, forProperty property: NSSpeechSynthesizer.SpeechPropertyKey) throws {
        let number = (object as? NSNumber)?.floatValue
        let text = object as? String
        switch (property.rawValue, number, text) {
        case ("rate", let value?, _): speech.settings.rate = value
        case ("volm", let value?, _): volume = value
        case ("pbas", let value?, _): speech.settings.pitchBase = value
        case ("pmod", let value?, _): speech.settings.pitchModulation = value
        case ("char", _, let value?): speech.settings.characterMode = value
        case ("nmod", _, let value?): speech.settings.numberMode = value
        case ("inpt", _, let value?): speech.settings.inputMode = value
        case ("rset", _, _): speech.settings = SpeechSettings()
        default: throw NSError(domain: NSOSStatusErrorDomain, code: -50)
        }
    }

    /// Whether a synthesizer of the application is speaking.
    @objc(anyApplicationSpeaking) class var isAnyApplicationSpeaking: Bool {
        @objc(isAnyApplicationSpeaking) get { speakingSynthesizers > 0 }
    }

    /// The voice of the user's language, else the first voice.
    @objc class var defaultVoice: NSSpeechSynthesizer.VoiceName {
        let language = AVSpeechSynthesisVoice.currentLanguageCode()
        let voice = AVSpeechSynthesisVoice(language: language) ?? systemVoices().first
        return NSSpeechSynthesizer.VoiceName(rawValue: voice?.identifier ?? "com.apple.voice.compact.en-US.Samantha")
    }

    /// The identifiers of the voices, by name.
    @objc class var availableVoices: [NSSpeechSynthesizer.VoiceName] {
        systemVoices().map { NSSpeechSynthesizer.VoiceName(rawValue: $0.identifier) }
    }

    /// The voice's identifier, name, language, locale and gender; empty for a voice not known.
    @objc(attributesForVoice:) class func attributes(forVoice voice: NSSpeechSynthesizer.VoiceName) -> [NSSpeechSynthesizer.VoiceAttributeKey: Any] {
        guard let found = AVSpeechSynthesisVoice(identifier: voice.rawValue) else { return [:] }
        let gender: String
        switch found.gender {
        case .male: gender = "VoiceGenderMale"
        case .female: gender = "VoiceGenderFemale"
        default: gender = "VoiceGenderNeuter"
        }
        let entries: [String: Any] = [
            "VoiceIdentifier": found.identifier,
            "VoiceName": found.name,
            "VoiceNameRoot": found.name,
            "VoiceLanguage": found.language,
            "VoiceLocaleIdentifier": found.language.replacingOccurrences(of: "-", with: "_"),
            "VoiceGender": gender,
            "VoiceDemoText": "Hello! My name is \(found.name).",
        ]
        var attributes: [NSSpeechSynthesizer.VoiceAttributeKey: Any] = [:]
        for (key, value) in entries { attributes[NSSpeechSynthesizer.VoiceAttributeKey(rawValue: key)] = value }
        return attributes
    }
}
#endif
