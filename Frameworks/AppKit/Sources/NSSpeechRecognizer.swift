#if os(macOS)
import AppKitPrivate
import Foundation

/// The numbers recognizers are known to the listener by.
nonisolated(unsafe) private var nextRecognizer = 0

private final class RecognizerState {
    let number: Int
    weak var delegate: NSSpeechRecognizerDelegate?
    var commands: [String]?
    var displayedCommandsTitle: String?
    var listensInForegroundOnly = true
    var blocksOtherRecognizers = false
    var listening = false

    init() {
        number = nextRecognizer
        nextRecognizer += 1
    }
}

@objc @implementation
extension NSSpeechRecognizer {
    @nonobjc private var recognizer = RecognizerState()

    /// Hands the commands to the platform's listener; each command heard is
    /// given to the delegate on the main thread.
    @objc func startListening() {
        recognizer.listening = true
        announce()
    }

    /// Tells the listener to stop.
    @objc func stopListening() {
        guard recognizer.listening else { return }
        recognizer.listening = false
        SpeechCommandListeners.current?.stopListening(recognizer.number)
    }

    @nonobjc private final func announce() {
        guard recognizer.listening else { return }
        SpeechCommandListeners.current?.listen(recognizer.number, commands: recognizer.commands ?? []) { [weak self] command in
            DispatchQueue.main.async {
                guard let self, self.recognizer.listening else { return }
                if self.recognizer.listensInForegroundOnly && !NSApplication.shared.isActive { return }
                self.delegate?.speechRecognizer?(self, didRecognizeCommand: command)
            }
        }
    }

    /// The object told of the commands heard.
    @objc weak var delegate: NSSpeechRecognizerDelegate? {
        get { recognizer.delegate }
        set { recognizer.delegate = newValue }
    }

    /// The commands; a listening recognizer listens for the new ones at once.
    @objc var commands: [String]? {
        get { recognizer.commands }
        set {
            recognizer.commands = newValue
            announce()
        }
    }

    /// The heading of the commands.
    @objc var displayedCommandsTitle: String? {
        get { recognizer.displayedCommandsTitle }
        set { recognizer.displayedCommandsTitle = newValue }
    }

    /// Whether commands are heard only while the application is in front.
    @objc var listensInForegroundOnly: Bool {
        get { recognizer.listensInForegroundOnly }
        set { recognizer.listensInForegroundOnly = newValue }
    }

    /// Whether other recognizers are kept from listening.
    @objc var blocksOtherRecognizers: Bool {
        get { recognizer.blocksOtherRecognizers }
        set { recognizer.blocksOtherRecognizers = newValue }
    }
}
#endif
