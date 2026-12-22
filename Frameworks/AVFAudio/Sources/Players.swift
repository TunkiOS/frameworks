import AudioToolbox
import AVFAudioPrivate
import Foundation

/// The sound behind an AVAudioPlayer.
@objc(AVFXSound) final class SoundCore: NSObject {
    private let player: SoundPlayer
    private var stream: AudioStream?, idle: DispatchWorkItem?
    /// Called on the main thread at the end.
    @objc var finished: ((Bool) -> Void)?
    @objc let format: AVAudioFormat
    @objc let fileType: UInt32

    private init(_ file: SoundFileReader, _ format: AVAudioFormat) {
        (player, self.format, fileType) = (SoundPlayer(file), format, file.kind.code)
        super.init()
        player.finished = { [weak self] isWhole in
            DispatchQueue.main.async {
                guard let self, !self.player.isPlaying else { return }
                self.rest()
                self.finished?(isWhole)
            }
        }
    }
    /// Opens a file or data; the other one is nil.
    @objc static func open(_ url: URL?, _ data: Data?, status: UnsafeMutablePointer<OSStatus>) -> SoundCore? {
        do {
            let file = try url.map { try SoundFileReader($0) } ?? SoundFileReader(data ?? Data())
            var description = file.format.description
            let layout = AVAudioChannelLayout(layoutTag: file.layoutTag ?? (file.format.channels > 2 ? kAudioChannelLayoutTag_DiscreteInOrder | file.format.channels : 0))
            guard let format = AVAudioFormat(streamDescription: &description, channelLayout: layout) else { throw SoundFileError.unsupportedFormat }
            return SoundCore(file, format)
        } catch {
            status.pointee = OSStatus(truncatingIfNeeded: (error as? SoundFileError)?.rawValue ?? SoundFileError.unknownKind.rawValue)
            return nil
        }
    }

    @objc func prepare() {
        guard stream == nil else { return }
        let shape = AudioDevices.output ?? BusShape(rate: 44100, channels: 2)
        stream = .output(shape) { [player] in player.render($0, shape: shape) }
    }
    /// Gives the device back.
    @objc func rest() {
        stream?.stop()
        stream = nil
    }
    @objc func play(after delay: Double) {
        prepare()
        player.play(after: delay, rate: stream?.shape.rate ?? 44100)
    }
    @objc func pause() { player.pause() }
    @objc var isPlaying: Bool { player.isPlaying }
    @objc var duration: Double { player.duration }
    @objc var volume: Float { get { player.volume } set { player.volume = newValue } }
    @objc func fade(_ volume: Float, _ seconds: Double) { player.fade(to: volume, seconds: player.isPlaying ? seconds : 0, rate: stream?.shape.rate ?? 44100) }
    @objc var pan: Float { get { player.pan } set { player.pan = newValue } }
    @objc func setSpeed(_ rate: Double) { player.rate = rate }
    @objc var loops: Int { get { player.loops } set { player.loops = newValue } }
    @objc var time: Double { get { player.time } set { player.time = newValue } }
    @objc func getLevels(_ peaks: UnsafeMutablePointer<Float>, _ averages: UnsafeMutablePointer<Float>, count: Int) {
        for (index, level) in player.levels.prefix(count).enumerated() { (peaks[index], averages[index]) = (level.peak, level.average) }
    }
    deinit { stream?.stop() }
}

/// Writes what the device hears into a file.
@objc(AVFXRecording) final class RecordingCore: NSObject {
    private var writer: SoundFileWriter?, converter: StreamConverter?, stream: AudioStream?
    private let lock = NSLock()
    private var isPaused = false, frames = 0, limit = Int.max, waits = 0, levels: [SoundLevel] = []
    /// Called on the main thread when the time is up or something failed.
    @objc var finished: ((Bool) -> Void)?
    @objc static var hasDevice: Bool { AudioDevices.input != nil }

    @objc func prepare(_ url: URL, _ format: AVAudioFormat, bitRate: Int) -> OSStatus {
        guard writer == nil else { return noErr }
        do {
            writer = try SoundFileWriter(url, format: format.stream, bitRate: bitRate > 0 ? bitRate : nil, layoutTag: format.channelLayout?.layoutTag)
            return noErr
        } catch {
            return OSStatus(truncatingIfNeeded: (error as? SoundFileError)?.rawValue ?? SoundFileError.unsupportedFormat.rawValue)
        }
    }
    /// Starts after some seconds, for some seconds; below zero there is no end. False without a device or a file.
    @objc func start(after delay: Double, for seconds: Double) -> Bool {
        guard let writer, let shape = AudioDevices.input else { return false }
        let rate = writer.format.sampleRate
        lock.withLock {
            isPaused = false
            limit = seconds < 0 ? .max : frames + Int(seconds * rate)
            waits = Int(max(0, delay) * shape.rate)
        }
        guard stream == nil else { return true }
        let from = StreamFormat(.float32, sampleRate: shape.rate, channels: UInt32(shape.channels), isInterleaved: false)
        converter = StreamConverter(from: from, to: StreamFormat(.float32, sampleRate: rate, channels: writer.format.channels, isInterleaved: false))
        converter?.isDownmixing = true
        stream = .input(shape) { [weak self] in self?.receive($0) }
        return true
    }
    private func receive(_ samples: Planes) {
        var ending: Bool?
        lock.withLock {
            guard !isPaused, let writer, let converter, frames < limit else { return }
            let skipped = min(waits, samples[0].count)
            waits -= skipped
            converter.push(samples.map { Array($0.dropFirst(skipped)) }.precise)
            let made = converter.pull(min(1 << 20, limit - frames)), count = made.first?.count ?? 0
            guard count > 0 else { return }
            levels = made.planes.map { SoundLevel($0) }
            frames += count
            do { try writer.write(made) } catch { ending = false }
            if frames >= limit { ending = true }
            if ending != nil { isPaused = true }
        }
        if let ending { DispatchQueue.main.async { self.finished?(ending) } }
    }
    @objc func pause() { lock.withLock { isPaused = true } }
    @objc var isRecording: Bool { lock.withLock { stream != nil && !isPaused } }
    @objc var time: Double { lock.withLock { writer.map { Double(frames) / $0.format.sampleRate } ?? 0 } }
    @objc func stop() {
        stream?.stop()
        stream = nil
        lock.withLock {
            writer?.close()
            (writer, converter, frames) = (nil, nil, 0)
        }
    }
    @objc func getLevels(_ peaks: UnsafeMutablePointer<Float>, _ averages: UnsafeMutablePointer<Float>, count: Int) {
        for (index, level) in lock.withLock({ levels }).prefix(count).enumerated() { (peaks[index], averages[index]) = (level.peak, level.average) }
    }
    deinit { stream?.stop() }
}

@_cdecl("AVFXSpeechMarkupText")
func speechMarkupText(_ markup: NSString) -> Unmanaged<NSString>? { SpeechMarkup.text(markup as String).map { .passRetained($0 as NSString) } }
/// Where the words of a text are: a range for each.
@_cdecl("AVFXSpeechWords")
func speechWords(_ text: NSString) -> Unmanaged<NSArray> {
    .passRetained(SpeechText.words(text as String).map { NSValue(range: NSRange($0)) } as NSArray)
}
/// Which of some languages is meant: below zero none.
@_cdecl("AVFXSpeechLanguage")
func speechLanguage(_ wanted: NSString, _ languages: NSArray) -> Int { SpeechText.match(wanted as String, among: languages as? [String] ?? []) ?? -1 }
