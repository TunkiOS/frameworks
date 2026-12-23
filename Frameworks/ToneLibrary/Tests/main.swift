import Foundation
import ToneLibrary

func check(_ isTrue: Bool, _ what: String, line: Int = #line) {
    precondition(isTrue, "line \(line): \(what)")
}

func testNames() {
    check(NSStringFromTLAlertType(.alarm) == "TLAlertTypeAlarm" && NSStringFromTLAlertType(TLAlertType(rawValue: 30)!) == "????", "types")
    check(NSStringFromTLAlertPlaybackCompletionType(.stopped) == "stopped", "endings")
    check(TLToneIdentifierNone == "<none>" && TLAlertErrorDomain == "TLAlertErrorDomain", "constants")
}

/// The tones are those of macOS 27.0.
func testTones() {
    let manager = TLToneManager.shared()
    check(manager === TLToneManager.shared() && manager.defaultRingtoneIdentifier == "<default>", "manager")
    let usual = [
        nil, "<default>", "texttone:Note", "texttone:Text-Message-Alert-In-Conversation", "texttone:Droplet", "<none>", "texttone:Sent Mail", "texttone:Sent Tweet",
        "texttone:Sharing Post", "texttone:Photos Sharing Post", "texttone:Calendar Alert", "texttone:Reminder Alert", "texttone:Air Drop Invitation", "system:Radial",
        "system:Radial", "<none>", "<none>", "texttone:Rebound", "<none>", "<none>", "<none>", "<none>", "<none>", "<none>", "<none>", "texttone:Health", "<none>",
        "<none>", "system:Sencha", "texttone:Rebound", nil,
    ]
    for (type, tone) in usual.enumerated() { check(manager.defaultToneIdentifier(for: TLAlertType(rawValue: type)!) == tone, "usual tone of \(type)") }

    let folder = "/System/Library/PrivateFrameworks/ToneLibrary.framework/Resources"
    guard FileManager.default.fileExists(atPath: folder + "/Ringtones/Radar.m4r") else { return print("The system has no tones: skipped") }
    func expect(_ identifier: String?, _ isValid: Bool, _ name: String?, _ path: String?, line: Int = #line) {
        let found = (manager.tone(withIdentifierIsValid: identifier), manager.name(forToneIdentifier: identifier), manager.filePath(forToneIdentifier: identifier))
        precondition(found == (isValid, name, path), "line \(line): \(found)")
    }
    let ringtone = folder + "/Ringtones/Reflection-EncoreInfinitum.m4r"
    expect("<default>", true, "Reflection", ringtone)
    expect("<none>", true, "None", ringtone)
    expect("system:Radar", true, "Radar", folder + "/Ringtones/Radar.m4r")
    expect("system:Radial", true, "Radial", folder + "/Ringtones/Radial-EncoreInfinitum.m4r")
    expect("system:Nope", false, "Nope", folder + "/Ringtones/Nope.m4r")
    expect("texttone:Bamboo", true, "Bamboo", folder + "/AlertTones/Modern/Bamboo.m4r")
    expect("texttone:Sent Mail", true, "Swoosh", folder + "/AlertTones/Classic/Swoosh.m4r")
    expect("texttone:Swoosh", false, nil, ringtone)
    expect("texttone:Tri-tone", true, "Tri-tone", folder + "/AlertTones/Classic/Tri-Tone.m4r")
    expect("bogus", false, "bogus", "bogus")
    expect("", false, nil, nil)
    expect(nil, false, nil, nil)
}

func testConfigurations() {
    let configuration = TLAlertConfiguration(type: .alarm)
    check(configuration.type == .alarm && configuration.audioVolume == 1 && !configuration._hasCustomAudioVolume && configuration.maximumDuration == 0, "usual values")
    check(!configuration.isForPreview && !configuration.shouldIgnoreRingerSwitch && configuration.externalToneFileURL == nil, "usual switches")
    check((0..<30).filter { TLAlertConfiguration(type: TLAlertType(rawValue: $0)!).shouldRepeat } == [1, 13, 14, 28], "what repeats")
    configuration.toneIdentifier = "system:Radar"
    configuration.audioVolume = 0.5
    configuration.isForPreview = true
    check(configuration._hasCustomAudioVolume && configuration.value(forKey: "forPreview") as? Bool == true, "changed")
    let copy = configuration.copy() as! TLAlertConfiguration
    check(copy !== configuration && copy.isEqual(configuration) && copy.hash == configuration.hash && copy.toneIdentifier == "system:Radar", "copy")
    check(!copy.isEqual(TLAlertConfiguration(type: .alarm)), "different")
}

func testAlerts() {
    func tone(_ type: TLAlertType, _ identifier: String? = nil) -> String? {
        let configuration = TLAlertConfiguration(type: type)
        if let identifier { configuration.toneIdentifier = identifier }
        guard let alert = TLAlert.alert(with: configuration) else { return nil }
        check(alert.configuration === configuration && alert.type == type, "configuration")
        return alert.toneIdentifier
    }
    check(tone(.alarm) == "system:Radial" && tone(.incomingCall) == "<default>" && tone(.emergency) == "texttone:Note" && tone(.newMail) == nil, "tones of types")
    check(tone(TLAlertType.none) == nil && TLAlert(type: .newMail) == nil && TLAlert(type: .alarm)?.toneIdentifier == "system:Radial", "alerts of types")
    check(tone(.alarm, "<none>") == nil && tone(.alarm, "<default>") == "<default>", "special tones")
    check(tone(.alarm, "bogus") == "system:Radial" && tone(.alarm, "system:Nope") == "system:Radial" && tone(.alarm, "texttone:Nope") == "system:Radial", "unknown tones")
}

/// Another run of this program changes a configuration that an alert uses, and exits with 7 at the exception.
func testInUse() {
    let run = Process()
    run.executableURL = URL(fileURLWithPath: CommandLine.arguments[0])
    run.arguments = ["in-use"]
    try! run.run()
    run.waitUntilExit()
    check(run.terminationReason == .exit && run.terminationStatus == 7, "in use")
}
func changeInUse() -> Never {
    let configuration = TLAlertConfiguration(type: .alarm)
    let alert = TLAlert.alert(with: configuration)
    let copy = configuration.copy() as! TLAlertConfiguration
    copy.toneIdentifier = "system:Radar"
    NSSetUncaughtExceptionHandler { exit($0.name == .internalInconsistencyException ? 7 : 8) }
    configuration.toneIdentifier = "system:Radar"
    exit(withExtendedLifetime(alert) { 9 })
}

/// A quarter of a second of silence.
func silence() -> URL {
    let samples = [UInt8](repeating: 0, count: 4000)
    func number(_ value: Int, _ bytes: Int) -> [UInt8] { (0..<bytes).map { UInt8(truncatingIfNeeded: value >> (8 * $0)) } }
    var bytes = Array("RIFF".utf8) + number(36 + samples.count, 4) + Array("WAVEfmt ".utf8) + number(16, 4)
    bytes += number(1, 2) + number(1, 2) + number(8000, 4) + number(16000, 4) + number(2, 2) + number(16, 2) + Array("data".utf8) + number(samples.count, 4) + samples
    let url = FileManager.default.temporaryDirectory.appendingPathComponent("ToneLibrary-\(ProcessInfo.processInfo.processIdentifier).wav")
    try! Data(bytes).write(to: url)
    return url
}

func testPlaying() {
    let file = silence()
    defer { try? FileManager.default.removeItem(at: file) }
    func ending(of file: URL, limit: Double = 0, repeats: Bool = false, _ change: (TLAlert) -> Void = { _ in }) -> TLAlertPlaybackCompletionType? {
        let configuration = TLAlertConfiguration(type: .timer)
        (configuration.shouldRepeat, configuration.audioVolume, configuration.externalToneFileURL) = (repeats, 0, file)
        configuration.toneIdentifier = "<none>"
        configuration.maximumDuration = limit
        let alert = TLAlert.alert(with: configuration)!
        var ending: TLAlertPlaybackCompletionType?
        let done = DispatchSemaphore(value: 0)
        alert.play { type, error in
            check(error == nil && !Thread.isMainThread, "where the end is told")
            ending = type
            done.signal()
        }
        change(alert)
        let until = Date(timeIntervalSinceNow: 5)
        while done.wait(timeout: .now()) == .timedOut, Date() < until { RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.02)) }
        return withExtendedLifetime(alert) { ending }
    }
    check(ending(of: file, repeats: true) { $0.stop() } == .stopped, "stopped")
    // Apple's told of no end within four seconds when this was tried on macOS 27.0, so these are ours alone.
    guard !Bundle(for: TLAlert.self).bundlePath.hasPrefix("/System/") else { return }
    check(ending(of: file) == .playedToEnd, "to the end")
    check(ending(of: file, limit: 0.4, repeats: true) == .reachedMaximumDuration, "limit")
    check(ending(of: URL(fileURLWithPath: "/no/such/file.wav")) == .failed, "no file")
}

if CommandLine.arguments.last == "in-use" { changeInUse() }
testNames()
testTones()
testConfigurations()
testAlerts()
testInUse()
testPlaying()
print("ToneLibrary tests passed")
