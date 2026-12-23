import AVFAudio
import CoreMIDI
import Foundation
import ObjectiveC

func check(_ isTrue: Bool, _ what: String, line: Int = #line) {
    precondition(isTrue, "line \(line): \(what)")
}
func near(_ a: Float, _ b: Float, _ tolerance: Float = 0.0005) -> Bool { abs(a - b) <= tolerance }
func message(_ object: NSObject) -> String { object.description.replacingOccurrences(of: "0x[0-9a-f]+", with: "P", options: .regularExpression) }

/// The elements of an array from the framework. Swift checks their class, which fails when the system's framework with its classes of
/// the same names is in the program too.
func items<T: AnyObject>(_ array: [T]) -> [T] { (array as NSArray).map { unsafeBitCast($0 as AnyObject, to: T.self) } }

/// The program is loaded with a platform of its own when it runs against this framework.
let mock = ProcessInfo.processInfo.environment["TKP_PLATFORM_LIBRARY"].flatMap { dlopen($0, RTLD_NOW) }
let folder = FileManager.default.temporaryDirectory.appendingPathComponent("avfaudio-\(getpid())")
#if os(macOS)
let hasCodecs = true
#else
/// Apple's has them everywhere.
let hasCodecs = Bundle(for: AVAudioFile.self).bundlePath.hasPrefix("/System/")
#endif
try! FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
defer { try? FileManager.default.removeItem(at: folder) }

func standard(_ rate: Double = 44100, _ channels: UInt32 = 2) -> AVAudioFormat { AVAudioFormat(standardFormatWithSampleRate: rate, channels: channels)! }
/// A buffer with the numbers 0.001, 0.002 and so on, times a factor for each channel.
func ramp(_ frames: Int, _ format: AVAudioFormat = standard(), _ factors: [Float] = [1, 1]) -> AVAudioPCMBuffer {
    let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(frames))!
    buffer.frameLength = AVAudioFrameCount(frames)
    for channel in 0..<Int(format.channelCount) { for frame in 0..<frames { buffer.floatChannelData![channel][frame] = Float(frame + 1) * 0.001 * factors[channel] } }
    return buffer
}
func tone(_ frequency: Double, _ rate: Double, _ frames: Int, channels: UInt32 = 1, level: Double = 0.5) -> AVAudioPCMBuffer {
    let buffer = AVAudioPCMBuffer(pcmFormat: standard(rate, channels), frameCapacity: AVAudioFrameCount(frames))!
    buffer.frameLength = AVAudioFrameCount(frames)
    for channel in 0..<Int(channels) { for frame in 0..<frames { buffer.floatChannelData![channel][frame] = Float(level * sin(2 * .pi * frequency * Double(frame) / rate)) } }
    return buffer
}
extension AVAudioPCMBuffer {
    func values(_ channel: Int = 0) -> [Float] { (0..<Int(frameLength)).map { floatChannelData![channel][$0 * Int(stride)] } }
}

// MARK: Formats

do {
    let format = standard(), asbd = format.streamDescription.pointee
    check(asbd.mFormatID == kAudioFormatLinearPCM && asbd.mFormatFlags == 41 && asbd.mBytesPerFrame == 4 && asbd.mBitsPerChannel == 32, "the standard format")
    check(format.isStandard && !format.isInterleaved && format.commonFormat == .pcmFormatFloat32 && format.channelLayout == nil, "what it says of itself")
    check(message(format) == "<AVAudioFormat P:  2 ch,  44100 Hz, Float32, deinterleaved>", "a format's description")
    let short = AVAudioFormat(commonFormat: .pcmFormatInt16, sampleRate: 48000, channels: 1, interleaved: true)!
    check(short.streamDescription.pointee.mFormatFlags == 12 && short.streamDescription.pointee.mBytesPerFrame == 2, "whole numbers")
    check(!short.isStandard && short.settings[AVLinearPCMBitDepthKey] as? Int == 16 && short.settings[AVLinearPCMIsFloatKey] as? Bool == false, "settings")
    check(AVAudioFormat(standardFormatWithSampleRate: 44100, channels: 3) == nil, "three channels need a layout")
    let five = AVAudioFormat(standardFormatWithSampleRate: 44100, channelLayout: AVAudioChannelLayout(layoutTag: kAudioChannelLayoutTag_MPEG_5_1_A)!)
    check(five.channelCount == 6 && five.channelLayout?.layoutTag == kAudioChannelLayoutTag_MPEG_5_1_A, "six channels")

    let back = AVAudioFormat(settings: format.settings)!
    check(back.isEqual(format) && back.hash == format.hash && back.isStandard, "a format from its settings")
    let plain = AVAudioFormat(settings: [:])!
    check(plain.sampleRate == 8000 && plain.channelCount == 1 && plain.commonFormat == .pcmFormatInt16 && plain.isInterleaved, "what no settings mean")
    let aac = AVAudioFormat(settings: [AVFormatIDKey: kAudioFormatMPEG4AAC, AVSampleRateKey: 44100, AVNumberOfChannelsKey: 2])!
    check(aac.commonFormat == .otherFormat && aac.isInterleaved && aac.settings.count == 3, "a coded format")

    let stereo = AVAudioFormat(standardFormatWithSampleRate: 44100, channelLayout: AVAudioChannelLayout(layoutTag: kAudioChannelLayoutTag_Stereo)!)
    check(stereo.isEqual(format) && format.isEqual(stereo) && !format.isEqual(standard(48000)), "a stereo layout makes no difference")
    let archived = try! NSKeyedArchiver.archivedData(withRootObject: stereo, requiringSecureCoding: true)
    let unarchiver = try! NSKeyedUnarchiver(forReadingFrom: archived)
    // The system's framework may be in the program as well, with classes of the same names.
    unarchiver.setClass(AVAudioFormat.self, forClassName: "AVAudioFormat")
    unarchiver.setClass(AVAudioChannelLayout.self, forClassName: "AVAudioChannelLayout")
    let read = unarchiver.decodeObject(of: AVAudioFormat.self, forKey: NSKeyedArchiveRootObjectKey)!
    check(read.isEqual(stereo) && read.channelLayout?.layoutTag == kAudioChannelLayoutTag_Stereo, "a format's archive")
    let description = CMAudioFormatDescriptionGetStreamBasicDescription(format.formatDescription)!.pointee
    check(description.mSampleRate == 44100 && description.mFormatFlags == 41, "a format description")
    check(AVAudioFormat(cmAudioFormatDescription: format.formatDescription).isEqual(format), "a format from a description")

    let bits = AudioChannelLayout(mChannelLayoutTag: kAudioChannelLayoutTag_UseChannelBitmap, mChannelBitmap: AudioChannelBitmap(rawValue: 3), mNumberChannelDescriptions: 0, mChannelDescriptions: AudioChannelDescription())
    let layout = withUnsafePointer(to: bits) { AVAudioChannelLayout(layout: $0) }
    check(layout.channelCount == 2 && layout.isEqual(AVAudioChannelLayout(layoutTag: kAudioChannelLayoutTag_Stereo)!), "left and right as bits")
    check(AVAudioChannelLayout(layoutTag: 0) == nil && AVAudioChannelLayout(layoutTag: kAudioChannelLayoutTag_DiscreteInOrder | 7)?.channelCount == 7, "layouts of a tag")
}

// MARK: Buffers and time

do {
    let buffer = AVAudioPCMBuffer(pcmFormat: standard(), frameCapacity: 100)!
    check(buffer.frameLength == 0 && buffer.frameCapacity == 100 && buffer.stride == 1 && buffer.int16ChannelData == nil, "a new buffer")
    buffer.frameLength = 10
    check(buffer.audioBufferList.pointee.mNumberBuffers == 2 && buffer.audioBufferList.pointee.mBuffers.mDataByteSize == 40, "a buffer's list")
    check(buffer.floatChannelData![1] - buffer.floatChannelData![0] == 100 && message(buffer) == "<AVAudioPCMBuffer@P: 40/400 bytes>", "a buffer's planes")
    buffer.floatChannelData![1][9] = 0.5
    let copy = buffer.copy() as! AVAudioPCMBuffer
    check(copy.frameLength == 10 && copy.floatChannelData![1][9] == 0.5 && copy.frameCapacity == 400, "a copy's capacity")
    let mixed = AVAudioPCMBuffer(pcmFormat: AVAudioFormat(commonFormat: .pcmFormatInt16, sampleRate: 8000, channels: 2, interleaved: true)!, frameCapacity: 5)!
    check(mixed.stride == 2 && mixed.int16ChannelData![1] - mixed.int16ChannelData![0] == 1 && mixed.floatChannelData == nil, "channels next to each other")

    var samples: [Float] = [1, 2, 3], wasFreed = false
    samples.withUnsafeMutableBytes { bytes in
        var list = AudioBufferList(mNumberBuffers: 1, mBuffers: AudioBuffer(mNumberChannels: 1, mDataByteSize: 12, mData: bytes.baseAddress))
        autoreleasepool {
            let shared = AVAudioPCMBuffer(pcmFormat: standard(44100, 1), bufferListNoCopy: &list) { _ in wasFreed = true }!
            check(shared.frameLength == 3 && shared.floatChannelData![0][2] == 3, "somebody else's memory")
        }
    }
    check(wasFreed, "memory is given back")

    let aac = AVAudioFormat(settings: [AVFormatIDKey: kAudioFormatMPEG4AAC, AVSampleRateKey: 44100, AVNumberOfChannelsKey: 2])!
    let coded = AVAudioCompressedBuffer(format: aac, packetCapacity: 8, maximumPacketSize: 768)
    check(coded.byteCapacity == 6144 && coded.byteLength == 0 && coded.packetCount == 0 && coded.packetDescriptions != nil, "a buffer of packets")
    check(message(coded) == "<AVAudioCompressedBuffer@P: 0/6144 bytes>", "its description")

    let time = AVAudioTime(sampleTime: 441, atRate: 44100), anchor = AVAudioTime(hostTime: AVAudioTime.hostTime(forSeconds: 1), sampleTime: 0, atRate: 44100)
    check(message(time) == "<AVAudioTime P:  441 fr (/44100 Hz) >" && time.isSampleTimeValid && !time.isHostTimeValid, "a time in frames")
    check(message(AVAudioTime(hostTime: AVAudioTime.hostTime(forSeconds: 1))) == "<AVAudioTime P: 1.000000 s  >", "a time in seconds")
    check(message(anchor) == "<AVAudioTime P: 1.000000 s 0 fr (/44100 Hz) >", "a time in both")
    let later = time.extrapolateTime(fromAnchor: anchor)!
    check(later.sampleTime == 441 && abs(AVAudioTime.seconds(forHostTime: later.hostTime) - 1.01) < 0.0001, "a time next to another")
    check(AVAudioTime(hostTime: 5).extrapolateTime(fromAnchor: anchor) == nil && time.extrapolateTime(fromAnchor: time) == nil, "a host time isn't extended")
}

// MARK: Files

func codeOf(_ body: () throws -> Void) -> Int {
    do { try body() } catch { return (error as NSError).code }
    return 0
}
files: do {
    let settings: [String: Any] = [AVFormatIDKey: kAudioFormatLinearPCM, AVSampleRateKey: 44100, AVNumberOfChannelsKey: 2, AVLinearPCMBitDepthKey: 16, AVLinearPCMIsFloatKey: false]
    for name in ["a.wav", "a.caf", "a.aif"] {
        let url = folder.appendingPathComponent(name)
        do {
            let file = try! AVAudioFile(forWriting: url, settings: settings)
            check(file.processingFormat.isEqual(standard()) && file.length == 0, "a new file")
            try! file.write(from: ramp(300))
            try! file.write(from: ramp(200))
            check(file.length == 500 && file.framePosition == 500, "a file grows")
        }
        let file = try! AVAudioFile(forReading: url), buffer = AVAudioPCMBuffer(pcmFormat: file.processingFormat, frameCapacity: 400)!
        check(file.length == 500 && file.fileFormat.sampleRate == 44100 && file.fileFormat.streamDescription.pointee.mBitsPerChannel == 16, "a file's format: \(name)")
        try! file.read(into: buffer)
        check(buffer.frameLength == 400 && near(buffer.values()[299], 0.3) && near(buffer.values(1)[300], 0.001), "what a file holds")
        try! file.read(into: buffer)
        check(buffer.frameLength == 100 && file.framePosition == 500, "the rest of a file")
        check(codeOf { try file.read(into: buffer) } == -39 && buffer.frameLength == 0, "past the end")
        file.framePosition = 299
        try! file.read(into: buffer, frameCount: 1)
        check(buffer.frameLength == 1 && near(buffer.values()[0], 0.3), "a place in a file")
        check(codeOf { try file.write(from: buffer) } != 0, "a file for reading isn't written")
    }
    check(codeOf { _ = try AVAudioFile(forReading: folder.appendingPathComponent("none.wav")) } == 2003334207, "no file")
    let junk = folder.appendingPathComponent("junk.wav")
    try! Data("not a sound at all, but long enough".utf8).write(to: junk)
    check(codeOf { _ = try AVAudioFile(forReading: junk) } == 1954115647, "no sound")

    // Coded files need FFmpeg's libraries, which this framework has on macOS only.
    guard hasCodecs else { break files }
    let coded = folder.appendingPathComponent("a.m4a")
    autoreleasepool {
        let file = try! AVAudioFile(forWriting: coded, settings: [AVFormatIDKey: kAudioFormatMPEG4AAC, AVSampleRateKey: 44100, AVNumberOfChannelsKey: 1])
        try! file.write(from: tone(440, 44100, 44100))
    }
    let file = try! AVAudioFile(forReading: coded), buffer = AVAudioPCMBuffer(pcmFormat: file.processingFormat, frameCapacity: 44100)!
    try! file.read(into: buffer)
    check(file.fileFormat.streamDescription.pointee.mFormatID == kAudioFormatMPEG4AAC && buffer.frameLength == 44100, "a coded file")
    check(zip(buffer.values(), tone(440, 44100, 44100).values()).dropFirst(5000).prefix(30000).allSatisfy { near($0, $1, 0.05) }, "what a coded file holds")
}

// MARK: Converting

converting: do {
    let converter = AVAudioConverter(from: standard(), to: standard(44100, 1))!, mono = AVAudioPCMBuffer(pcmFormat: standard(44100, 1), frameCapacity: 10)!
    check(converter.channelMap == [0] && !converter.downmix && converter.sampleRateConverterAlgorithm == nil, "a new converter")
    try! converter.convert(to: mono, from: ramp(10, standard(), [1, 3]))
    check(near(mono.values()[9], 0.01), "the first channel")
    converter.downmix = true
    try! converter.convert(to: mono, from: ramp(10, standard(), [1, 3]))
    check(near(mono.values()[9], 0.02), "both channels")
    let swap = AVAudioConverter(from: standard(), to: standard())!, out = AVAudioPCMBuffer(pcmFormat: standard(), frameCapacity: 10)!
    swap.channelMap = [1, -1]
    try! swap.convert(to: out, from: ramp(10, standard(), [1, 3]))
    check(near(out.values()[9], 0.03) && out.values(1)[9] == 0, "a map of channels")

    let half = AVAudioConverter(from: standard(44100, 1), to: standard(22050, 1))!, small = AVAudioPCMBuffer(pcmFormat: standard(22050, 1), frameCapacity: 300)!
    check(half.sampleRateConverterAlgorithm == AVSampleRateConverterAlgorithm_Normal && half.sampleRateConverterQuality == 64, "how rates are converted")
    var given = false, lengths: [UInt32] = [], states: [AVAudioConverterOutputStatus] = []
    for _ in 0..<3 {
        states.append(half.convert(to: small, error: nil) { _, status in
            status.pointee = given ? .endOfStream : .haveData
            defer { given = true }
            return given ? nil : tone(441, 44100, 1000)
        })
        lengths.append(small.frameLength)
    }
    check(states == [.haveData, .haveData, .endOfStream] && lengths == [300, 200, 0], "a block that gives the input")

    guard hasCodecs else { break converting }
    let aac = AVAudioFormat(settings: [AVFormatIDKey: kAudioFormatMPEG4AAC, AVSampleRateKey: 44100, AVNumberOfChannelsKey: 2])!
    let encoder = AVAudioConverter(from: standard(), to: aac)!
    check(encoder.bitRate == 128_000 && encoder.maximumOutputPacketSize == 1536 && encoder.applicableEncodeSampleRates?.isEmpty == false, "an encoder")
    check(encoder.availableEncodeBitRates!.contains(96000) && encoder.magicCookie != nil && AVAudioConverter(from: aac, to: aac) == nil, "its settings")
    let packets = AVAudioCompressedBuffer(format: aac, packetCapacity: 4, maximumPacketSize: encoder.maximumOutputPacketSize)
    let state = encoder.convert(to: packets, error: nil) { count, status in
        status.pointee = .haveData
        return tone(440, 44100, max(1024, Int(count)), channels: 2)
    }
    check(state == .haveData && packets.packetCount == 4 && packets.byteLength > 0, "packets")
    check(packets.packetDescriptions![1].mStartOffset == Int64(packets.packetDescriptions![0].mDataByteSize), "where the packets are")
}

// MARK: An engine

/// An engine that renders when it is told to.
func manual(_ format: AVAudioFormat = standard()) -> AVAudioEngine {
    let engine = AVAudioEngine()
    try! engine.enableManualRenderingMode(.offline, format: format, maximumFrameCount: 4096)
    return engine
}
func render(_ engine: AVAudioEngine, _ frames: Int) -> AVAudioPCMBuffer {
    let buffer = AVAudioPCMBuffer(pcmFormat: engine.manualRenderingFormat, frameCapacity: 4096)!
    check(try! engine.renderOffline(AVAudioFrameCount(frames), to: buffer) == .success && Int(buffer.frameLength) == frames, "rendering")
    return buffer
}
do {
    let engine = manual(), player = AVAudioPlayerNode()
    check(engine.isInManualRenderingMode && !engine.isRunning && engine.attachedNodes.count == 1 && !engine.isAutoShutdownEnabled, "a new engine")
    check(player.engine == nil && player.numberOfInputs == 0 && player.numberOfOutputs == 1 && player.outputFormat(forBus: 0).isEqual(standard()), "a new player")
    engine.attach(player)
    let mixer = engine.mainMixerNode
    check(player.engine === engine && engine.attachedNodes.count == 3 && mixer.numberOfInputs == 8 && mixer.nextAvailableInputBus == 0, "nodes")
    check(mixer.outputFormat(forBus: 0).channelLayout?.layoutTag == kAudioChannelLayoutTag_Stereo && engine.outputNode.inputFormat(forBus: 0).channelLayout == nil, "a mixer's layout")
    check(player.lastRenderTime == nil, "no time without a connection")
    engine.connect(player, to: mixer, format: nil)
    check(mixer.nextAvailableInputBus == 1 && engine.inputConnectionPoint(for: mixer, inputBus: 0)?.node === player, "where an input comes from")
    check(items(engine.outputConnectionPoints(for: player, outputBus: 0)).first?.node === mixer, "where an output goes to")
    try! engine.start()
    check(engine.isRunning, "running")
    check(render(engine, 8).values() == [Float](repeating: 0, count: 8), "silence")

    let done = DispatchSemaphore(value: 0)
    player.scheduleBuffer(ramp(10)) { done.signal() }
    player.play()
    check(player.isPlaying && near(render(engine, 6).values()[5], 0.006), "a buffer")
    check(player.lastRenderTime?.sampleTime == 14 && player.playerTime(forNodeTime: player.lastRenderTime!)?.sampleTime == 6, "a player's time")
    check(player.nodeTime(forPlayerTime: AVAudioTime(sampleTime: 6, atRate: 44100))?.sampleTime == 14, "the engine's time")
    let rest = render(engine, 6).values()
    check(near(rest[3], 0.01) && rest[4] == 0 && done.wait(timeout: .now() + 5) == .success, "the end of a buffer")

    player.scheduleBuffer(ramp(4), at: nil, options: .loops)
    // The system hands a buffer over on a thread of its own.
    usleep(20000)
    check(near(render(engine, 10).values()[9], 0.002), "a loop")
    player.scheduleBuffer(ramp(3, standard(), [100, 100]), at: nil, options: .interruptsAtLoop)
    usleep(20000)
    let after = render(engine, 5).values()
    check(near(after[1], 0.004) && near(after[2], 0.1), "after the loop")
    player.stop()
    check(!player.isPlaying && render(engine, 4).values() == [0, 0, 0, 0], "stopped")
    let file = try! AVAudioFile(forReading: folder.appendingPathComponent("a.wav"))
    player.scheduleSegment(file, startingFrame: 100, frameCount: 50, at: AVAudioTime(sampleTime: 3, atRate: 44100))
    player.play()
    let part = render(engine, 60).values()
    check(part[2] == 0 && near(part[3], 0.101) && near(part[52], 0.15) && part[53] == 0, "a part of a file")

    check(codeOf { _ = try engine.renderOffline(5000, to: AVAudioPCMBuffer(pcmFormat: standard(), frameCapacity: 5000)!) } == -10874, "too many frames")
    check(codeOf { _ = try engine.renderOffline(50, to: AVAudioPCMBuffer(pcmFormat: standard(), frameCapacity: 5)!) } == -50, "too small a buffer")
    let time = engine.manualRenderingSampleTime
    engine.stop()
    check(codeOf { _ = try engine.renderOffline(5, to: AVAudioPCMBuffer(pcmFormat: standard(), frameCapacity: 5)!) } == Int(AVAudioEngineManualRenderingError.notRunning.rawValue), "not running")
    check(engine.manualRenderingSampleTime == time && !engine.isRunning, "a stopped engine")
    engine.detach(player)
    check(player.engine == nil && engine.attachedNodes.count == 2, "a detached node")
}

// MARK: Mixing, sources, taps and what a program hands in

do {
    let engine = manual(), player = AVAudioPlayerNode(), mixer = engine.mainMixerNode
    engine.attach(player)
    engine.connect(player, to: mixer, fromBus: 0, toBus: 20, format: standard(44100, 1))
    check(mixer.numberOfInputs == 21 && mixer.inputFormat(forBus: 20).channelCount == 1, "a mixer grows")
    check(player.destination(forMixer: mixer, bus: 0) == nil, "no such way")
    let destination = player.destination(forMixer: mixer, bus: 20)!
    check(destination.connectionPoint.node === mixer && destination.connectionPoint.bus == 20 && destination.volume == 1, "a way to a mixer")
    destination.volume = 0.25
    check(player.volume == 1 && player.destination(forMixer: mixer, bus: 20)!.volume == 0.25, "one of a node's volumes")
    destination.volume = 1
    player.pan = 1
    player.volume = 0.5
    try! engine.start()
    player.scheduleBuffer(ramp(4096, standard(44100, 1), [1]), at: nil, options: .loops)
    player.play()
    _ = render(engine, 4096)
    _ = render(engine, 4096)
    let panned = render(engine, 100)
    check(near(panned.values()[50], 0, 0.002) && near(panned.values(1)[50], 0.0255, 0.004), "to the right")
    mixer.outputVolume = 0
    _ = render(engine, 4096)
    _ = render(engine, 4096)
    check(near(render(engine, 10).values(1)[5], 0, 0.001) && mixer.outputVolume == 0, "a mixer's volume")
}
do {
    let engine = manual(), format = standard(44100, 1)
    let source = AVAudioSourceNode(format: format) { isSilence, time, frames, list in
        let samples = list.pointee.mBuffers.mData!.assumingMemoryBound(to: Float.self)
        for frame in 0..<Int(frames) { samples[frame] = Float(time.pointee.mSampleTime + Double(frame)) }
        return 0
    }
    check(source.numberOfInputs == 0 && source.inputFormat(forBus: 0).isEqual(format) && source.outputFormat(forBus: 0).channelCount == 2, "a source")
    engine.attach(source)
    engine.connect(source, to: engine.mainMixerNode, format: format)
    var heard: [(AVAudioPCMBuffer, AVAudioTime)] = []
    let lock = NSLock()
    source.installTap(onBus: 0, bufferSize: 100, format: nil) { buffer, time in lock.withLock { heard.append((buffer, time)) } }
    try! engine.start()
    check(near(render(engine, 10).values()[7], 4.9497) && near(render(engine, 10).values(1)[2], 8.4853), "what a source makes")
    for _ in 0..<3 { _ = render(engine, 4000) }
    var waited = 0
    while lock.withLock({ heard.count < 2 }), waited < 500 { usleep(10000); waited += 1 }
    lock.withLock { check(heard[0].0.frameLength == 4410 && heard[1].1.sampleTime == 4410 && heard[0].0.frameLength > 0, "a tap") }
    source.removeTap(onBus: 0)
    source.installTap(onBus: 0, bufferSize: 100, format: nil) { _, _ in }

    let taker = AVAudioSinkNode { _, _, _ in 0 }
    check(taker.numberOfInputs == 1 && taker.numberOfOutputs == 0, "a sink")
}
do {
    let engine = manual(), input = engine.inputNode, numbers = ramp(4096)
    var isEmpty = false
    check(input.setManualRenderingInputPCMFormat(standard()) { frames in
        numbers.frameLength = frames
        return isEmpty ? nil : numbers.audioBufferList
    }, "an input of the program")
    let equalizer = AVAudioUnitEQ(numberOfBands: 1)
    engine.attach(equalizer)
    engine.connect(input, to: equalizer, format: standard())
    engine.connect(equalizer, to: engine.mainMixerNode, format: standard())
    try! engine.start()
    check(near(render(engine, 100).values()[99], 0.1), "what a program hands in")
    let buffer = AVAudioPCMBuffer(pcmFormat: standard(), frameCapacity: 100)!
    var status: OSStatus = 1
    let block = engine.manualRenderingBlock
    buffer.frameLength = 100
    check(block(100, buffer.mutableAudioBufferList, &status) == .success && status == 0, "rendering with a block")
    isEmpty = true
    check(try! engine.renderOffline(100, to: buffer) == .insufficientDataFromInputNode, "nothing handed in")
}

// MARK: Effects

do {
    let delay = AVAudioUnitDelay(), reverb = AVAudioUnitReverb(), distortion = AVAudioUnitDistortion(), equalizer = AVAudioUnitEQ(numberOfBands: 3)
    check(delay.delayTime == 1 && delay.feedback == 50 && delay.lowPassCutoff == 15000 && delay.wetDryMix == 50 && !delay.bypass, "a delay's defaults")
    delay.delayTime = 5
    check(delay.delayTime == 5 && delay.name == "AUDelay" && delay.manufacturerName == "Apple", "numbers are kept as they are")
    check(delay.audioComponentDescription.componentType == kAudioUnitType_Effect && delay.audioComponentDescription.componentSubType == kAudioUnitSubType_Delay, "what kind it is")
    check(reverb.wetDryMix == 100 && reverb.outputFormat(forBus: 0).channelLayout != nil, "a reverb's defaults")
    distortion.loadFactoryPreset(.speechWaves)
    check(near(distortion.preGain, 16.6) && distortion.wetDryMix == 100 && near(AVAudioUnitDistortion().wetDryMix, 44.6), "a distortion's mix")
    check(equalizer.bands.count == 3 && items(equalizer.bands)[0].frequency == 40 && near(items(equalizer.bands)[1].frequency, 57.7993, 0.01) && items(equalizer.bands)[0].bypass, "bands")
    check(items(equalizer.bands)[0].bandwidth == 0.5 && equalizer.globalGain == 0 && AVAudioUnitEQ().bands.count == 16, "an equalizer's defaults")
    let speed = AVAudioUnitVarispeed(), pitch = AVAudioUnitTimePitch(), sampler = AVAudioUnitSampler()
    check(speed.rate == 1 && pitch.rate == 1 && pitch.pitch == 0 && pitch.overlap == 8 && sampler.numberOfInputs == 0 && sampler.overallGain == 0, "more defaults")
    let made = AVAudioUnitEffect(audioComponentDescription: delay.audioComponentDescription)
    check(made.name == "AUDelay", "a unit of a kind")
    let wait = DispatchSemaphore(value: 0)
    AVAudioUnit.instantiate(with: AudioComponentDescription(componentType: 1, componentSubType: 2, componentManufacturer: 3, componentFlags: 0, componentFlagsMask: 0)) { unit, error in
        check(unit == nil && (error as NSError?)?.code == -3000, "no such unit")
        wait.signal()
    }
    check(wait.wait(timeout: .now() + 5) == .success, "a unit that isn't there")

    let engine = manual(), player = AVAudioPlayerNode()
    engine.attach(player)
    engine.attach(delay)
    delay.delayTime = 0.01
    delay.wetDryMix = 100
    delay.feedback = 0
    engine.connect(player, to: delay, format: standard())
    engine.connect(delay, to: engine.mainMixerNode, format: standard())
    try! engine.start()
    let click = AVAudioPCMBuffer(pcmFormat: standard(), frameCapacity: 1)!
    click.frameLength = 1
    click.floatChannelData![0][0] = 1
    player.scheduleBuffer(click)
    player.play()
    let echo = render(engine, 1000).values(), loudest = echo.indices.max { abs(echo[$0]) < abs(echo[$1]) }!
    check(echo[0] == 0 && abs(loudest - 441) < 5, "an echo")

    let manager = AVAudioUnitComponentManager.shared(), delays = items(manager.components(matching: delay.audioComponentDescription))
    check(delays.count == 1 && delays[0].name == "AUDelay" && delays[0].typeName == AVAudioUnitTypeEffect && delays[0].hasMIDIInput == false, "a component")
    check(delays[0].allTagNames.contains("Delay"), "its words")
    #if os(macOS)
    check(delays[0].supportsNumberInputChannels(2, outputChannels: 2), "what it can do")
    #endif
    check(items(manager.components(passingTest: { component, _ in component.typeName == AVAudioUnitTypeMusicDevice })).contains { $0.name == "AUSampler" }, "components that pass a test")
}
do {
    let environment = AVAudioEnvironmentNode()
    check(environment.numberOfInputs == 32 && environment.outputVolume == 1 && environment.applicableRenderingAlgorithms == [0, 1, 2, 6, 3, 7], "an environment")
    check(environment.listenerVectorOrientation.forward.z == -1 && environment.listenerVectorOrientation.up.y == 1, "a listener looks ahead")
    environment.listenerAngularOrientation = AVAudioMake3DAngularOrientation(90, 0, 0)
    check(near(environment.listenerVectorOrientation.forward.x, 1) && near(environment.listenerAngularOrientation.yaw, 90), "a listener turns")
    environment.listenerPosition = AVAudioMake3DPoint(1, 2, 3)
    let distance = environment.distanceAttenuationParameters
    check(environment.listenerPosition.y == 2 && distance.distanceAttenuationModel == .inverse && distance.maximumDistance == 100_000 && distance.rolloffFactor == 1, "a distance")
    check(!environment.reverbParameters.enable && environment.reverbParameters.filterParameters.frequency == 800, "a room")
}

// MARK: Music

/// A file with a tempo of 120, and a track named Tune with two notes of half a beat.
let song = Data([0x4d, 0x54, 0x68, 0x64, 0, 0, 0, 6, 0, 1, 0, 2, 0, 96, 0x4d, 0x54, 0x72, 0x6b, 0, 0, 0, 11, 0, 0xff, 0x51, 3, 7, 0xa1, 0x20, 0, 0xff, 0x2f, 0,
                 0x4d, 0x54, 0x72, 0x6b, 0, 0, 0, 28, 0, 0xff, 3, 4, 0x54, 0x75, 0x6e, 0x65, 0, 0x90, 60, 100, 48, 0x80, 60, 64, 0, 0x90, 64, 100, 48, 0x80, 64, 64, 0, 0xff, 0x2f, 0])
do {
    let engine = manual(), sampler = AVAudioUnitSampler(), sequencer = AVAudioSequencer(audioEngine: engine)
    engine.attach(sampler)
    engine.connect(sampler, to: engine.mainMixerNode, format: nil)
    check(sequencer.tracks.isEmpty && !sequencer.isPlaying && sequencer.rate == 1, "a new sequencer")
    try! sequencer.load(from: song, options: [])
    check(sequencer.tracks.count == 1 && items(sequencer.tracks)[0].lengthInBeats == 1 && items(sequencer.tracks)[0].loopRange.length == 1 && sequencer.tempoTrack.timeResolution == 96, "a song")
    check(sequencer.userInfo["title"] as? String == "Tune" && sequencer.seconds(forBeats: 3) == 1.5 && sequencer.beats(forSeconds: 1) == 2, "what a song says of itself")
    var notes: [UInt32] = []
    items(sequencer.tracks)[0].enumerateEvents(in: AVMakeBeatRange(0, 100)) { event, beat, isRemoved in
        guard let note = event as? AVMIDINoteEvent else { return }
        check(note.velocity == 100 && abs(note.duration - 0.5) < 0.001 && beat.pointee == Double(notes.count) / 2, "a note")
        notes.append(note.key)
        isRemoved.pointee = ObjCBool(note.key == 64)
    }
    check(notes == [60, 64], "notes")
    let track = sequencer.createAndAppendTrack()
    check(sequencer.tracks.count == 2 && items(sequencer.tracks)[1] === track && track.lengthInBeats == 0, "a new track")
    track.addEvent(AVMIDINoteEvent(channel: 1, key: 70, velocity: 80, duration: 2), at: 1)
    track.addEvent(AVMusicUserEvent(data: Data([1, 2])), at: 0)
    check(track.lengthInBeats == 3 && track.loopRange.length == 0 && track.numberOfLoops == -1 && !track.isLoopingEnabled, "a track's length")
    track.copyEvents(in: AVMakeBeatRange(0, 10), from: items(sequencer.tracks)[0], insertAt: 5)
    var kinds: [String] = []
    track.enumerateEvents(in: AVMakeBeatRange(0, 100)) { event, _, _ in kinds.append(String(cString: object_getClassName(event))) }
    check(kinds.prefix(2) == ["AVMusicUserEvent", "AVMIDINoteEvent"] && kinds.filter { $0 == "AVMIDINoteEvent" }.count == 2, "copied events")
    let url = folder.appendingPathComponent("song.mid")
    try! sequencer.write(to: url, smpteResolution: 0, replaceExisting: false)
    check(codeOf { try sequencer.write(to: url, smpteResolution: 0, replaceExisting: false) } == -54, "a file that is there")
    let again = AVAudioSequencer()
    try! again.load(from: url, options: [])
    check(again.tracks.count == 2 && codeOf { try again.load(from: Data([1, 2, 3]), options: []) } == -10871, "a written song")

    check(codeOf { try AVAudioSequencer().start() } == -10852, "nothing to play")
    try! engine.start()
    let called = DispatchSemaphore(value: 0)
    sequencer.setUserCallback { from, data, _ in if data == Data([1, 2]) { called.signal() } }
    try! sequencer.start()
    var peak: Float = 0
    for _ in 0..<4 { peak = max(peak, render(engine, 4096).values().map { abs($0) }.max()!) }
    check(sequencer.isPlaying && peak > 0.05 && called.wait(timeout: .now() + 5) == .success, "a song is played")
    check(abs(sequencer.currentPositionInSeconds - 4 * 4096.0 / 44100) < 0.1, "where a song is")
    sequencer.stop()
    check(!sequencer.isPlaying && track.isMuted == false, "a stopped song")
    check(sequencer.removeTrack(track) && sequencer.tracks.count == 1, "a removed track")

    let player = try! AVMIDIPlayer(data: song, soundBankURL: nil)
    check(player.duration == 0.5 && player.rate == 1 && !player.isPlaying && player.currentPosition == 0, "a player for songs")

    let bend = AVMIDIPitchBendEvent(channel: 2, value: 8192), meta = AVMIDIMetaEvent(type: .lyric, data: Data("la".utf8))
    check(bend.channel == 2 && bend.value == 8192 && meta.type == .lyric && AVMIDISysexEvent(data: Data([1, 2, 3])).sizeInBytes == 3, "events")
    check(AVExtendedNoteOnEvent(midiNote: 60.5, velocity: 3, groupID: 1, duration: 1).instrumentID == AVExtendedNoteOnEvent.defaultInstrument, "a finer note")
}

// MARK: Playing a file

func pump(_ seconds: Double = 5, until isDone: () -> Bool) -> Bool {
    let end = Date(timeIntervalSinceNow: seconds)
    while !isDone(), Date() < end { RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.01)) }
    return isDone()
}
final class Ending: NSObject, AVAudioPlayerDelegate, AVAudioRecorderDelegate {
    var flags: [Bool] = []
    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) { flags.append(flag) }
    func audioRecorderDidFinishRecording(_ recorder: AVAudioRecorder, successfully flag: Bool) { flags.append(flag) }
}
do {
    let url = folder.appendingPathComponent("beep.wav")
    autoreleasepool {
        let file = try! AVAudioFile(forWriting: url, settings: standard(44100, 1).settings)
        try! file.write(from: tone(440, 44100, 4410))
    }
    let player = try! AVAudioPlayer(contentsOf: url)
    check(abs(player.duration - 0.1) < 0.001 && player.numberOfChannels == 1 && player.volume == 1 && player.pan == 0 && player.rate == 1 && player.numberOfLoops == 0, "a player")
    check(player.settings[AVAudioFileTypeKey] as? Int == 1463899717 && player.format.sampleRate == 44100 && player.url == url && player.data == nil, "what it plays")
    check(player.peakPower(forChannel: 0) == -160 && !player.isMeteringEnabled && !player.isPlaying, "meters")
    player.currentTime = 0.05
    check(near(Float(player.currentTime), 0.05) && codeOf { _ = try AVAudioPlayer(data: Data()) } == -39, "a player's time")
    check(codeOf { _ = try AVAudioPlayer(contentsOf: folder.appendingPathComponent("junk.wav")) } == 1954115647, "a player of junk")

    if let mock {
        let count = unsafeBitCast(dlsym(mock, "mockHeard"), to: (@convention(c) () -> Int32).self)
        let open = unsafeBitCast(dlsym(mock, "mockOpen"), to: (@convention(c) () -> Int32).self)
        let ending = Ending()
        player.delegate = ending
        player.isMeteringEnabled = true
        player.currentTime = 0
        check(player.play() && player.isPlaying && pump(until: { ending.flags == [true] }) && !player.isPlaying, "a sound to its end")
        check(count() > 4000 && player.currentTime == 0 && pump(until: { open() == 0 }), "what the device played")
        player.numberOfLoops = -1
        player.play()
        check(pump(until: { player.updateMeters(); return player.peakPower(forChannel: 0) > -10 }) && ending.flags.count == 1, "a sound without an end")
        player.stop()

        let engine = AVAudioEngine(), node = AVAudioPlayerNode(), before = count()
        check(engine.outputNode.outputFormat(forBus: 0).sampleRate == 48000 && engine.inputNode.outputFormat(forBus: 0).sampleRate == 16000, "the devices' rates")
        engine.attach(node)
        engine.connect(node, to: engine.mainMixerNode, format: standard())
        var samples: [Float] = []
        let lock = NSLock()
        engine.inputNode.installTap(onBus: 0, bufferSize: 1600, format: nil) { buffer, _ in lock.withLock { samples += buffer.values() } }
        try! engine.start()
        let end = DispatchSemaphore(value: 0)
        node.scheduleBuffer(tone(300, 44100, 8820, channels: 2)) { end.signal() }
        node.play()
        check(end.wait(timeout: .now() + 5) == .success && pump(until: { count() > before + 9000 }), "an engine with a device")
        check(node.lastRenderTime?.isHostTimeValid == true, "the time of a device")
        engine.stop()

        let recording = folder.appendingPathComponent("recorded.wav"), recorder = try! AVAudioRecorder(url: recording, settings: [AVSampleRateKey: 32000])
        recorder.delegate = ending
        check(!recorder.isRecording && recorder.record(forDuration: 0.1) && recorder.isRecording, "a recorder")
        check(pump(until: { ending.flags.count == 2 }) && !recorder.isRecording, "a recording to its end")
        let file = try! AVAudioFile(forReading: recording), buffer = AVAudioPCMBuffer(pcmFormat: file.processingFormat, frameCapacity: 3200)!
        try! file.read(into: buffer)
        check(file.length == 3200 && file.fileFormat.sampleRate == 32000 && near(buffer.values()[1600], 0.25, 0.001), "what was recorded")
        check(recorder.deleteRecording() && !FileManager.default.fileExists(atPath: recording.path), "a deleted recording")
        check(AVAudioApplication.shared.recordPermission == .granted, "whoever has a microphone may record")
    }
}

// MARK: Speech

final class Listener: NSObject, AVSpeechSynthesizerDelegate {
    var events: [String] = []
    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didStart utterance: AVSpeechUtterance) { events.append("start") }
    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) { events.append("finish") }
    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) { events.append("cancel") }
    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didPause utterance: AVSpeechUtterance) { events.append("pause") }
    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didContinue utterance: AVSpeechUtterance) { events.append("continue") }
    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, willSpeakRangeOfSpeechString range: NSRange, utterance: AVSpeechUtterance) {
        events.append((utterance.speechString as NSString).substring(with: range))
    }
}
do {
    let utterance = AVSpeechUtterance(string: "Hello there")
    check(utterance.rate == 0.5 && utterance.pitchMultiplier == 1 && utterance.volume == 1 && utterance.voice == nil && utterance.preUtteranceDelay == 0, "an utterance")
    utterance.rate = 5
    check(utterance.rate == 5, "an utterance's numbers")
    utterance.rate = -5
    utterance.pitchMultiplier = 0
    check(utterance.rate == 0 && utterance.pitchMultiplier == 0.5, "an utterance's lowest numbers")
    check(AVSpeechUtterance(ssmlRepresentation: "<speak>") == nil && AVSpeechUtterance(ssmlRepresentation: "<speak>Hi <break time='1s'/>you</speak>")?.speechString == "Hi  you", "markup")
    let voice = AVSpeechSynthesisVoice(language: "en_US")!
    check(voice.language == "en-US" && voice.isEqual(AVSpeechSynthesisVoice(language: "EN-us")!) && AVSpeechSynthesisVoice(language: "xx-YY") == nil, "voices")
    check(AVSpeechSynthesisVoice(language: "fr")?.language == "fr-CA" && !AVSpeechSynthesisVoice.speechVoices().isEmpty && AVSpeechSynthesisVoice(identifier: "nope") == nil, "more voices")
    let word = AVSpeechSynthesisMarker(wordRange: NSRange(location: 1, length: 2), atByteSampleOffset: 8), copy = word.copy() as! AVSpeechSynthesisMarker
    check(copy.mark == .word && copy.textRange.length == 2 && copy.byteSampleOffset == 8, "a marker")
    let own = AVSpeechSynthesisProviderVoice(name: "N", identifier: "i", primaryLanguages: ["en"], supportedLanguages: ["en", "fr"])
    let request = AVSpeechSynthesisProviderRequest(ssmlRepresentation: "<speak/>", voice: own).copy() as! AVSpeechSynthesisProviderRequest
    check(request.voice.supportedLanguages == ["en", "fr"] && request.ssmlRepresentation == "<speak/>", "a request for speech")

    let synthesizer = AVSpeechSynthesizer()
    check(!synthesizer.isSpeaking && !synthesizer.stopSpeaking(at: .immediate) && !synthesizer.pauseSpeaking(at: .word) && !synthesizer.continueSpeaking(), "nothing to say")
    // The system would say it aloud.
    if mock != nil {
        let listener = Listener()
        synthesizer.delegate = listener
        synthesizer.speak(AVSpeechUtterance(string: "one two"))
        check(synthesizer.isSpeaking && pump(until: { listener.events.last == "finish" }), "speaking")
        check(listener.events == ["start", "one", "two", "finish"] && !synthesizer.isSpeaking, "what was said")
        listener.events = []
        synthesizer.speak(AVSpeechUtterance(string: "one two three"))
        check(pump(until: { listener.events.last == "one" }) && synthesizer.pauseSpeaking(at: .immediate) && synthesizer.isPaused, "a pause")
        check(synthesizer.continueSpeaking() && pump(until: { listener.events.last == "two" }) && synthesizer.stopSpeaking(at: .immediate), "after the pause")
        check(listener.events == ["start", "one", "pause", "continue", "two", "cancel"] && !synthesizer.isSpeaking, "a cancelled speech")
        var frames = 0, isOver = false
        let lock = NSLock()
        synthesizer.write(AVSpeechUtterance(string: "one two")) { buffer in
            let length = Int((buffer as! AVAudioPCMBuffer).frameLength)
            lock.withLock { (frames, isOver) = (frames + length, length == 0) }
        }
        check(pump(until: { lock.withLock { isOver } }) && frames > 1000, "written speech")
    }
}

// MARK: The program

do {
    let application = AVAudioApplication.shared
    check(application === AVAudioApplication.shared && !application.isInputMuted, "shared objects")
    #if os(macOS)
    check(AVAudioRoutingArbiter.shared === AVAudioRoutingArbiter.shared, "one arbiter")
    #endif
}

// MARK: The session

#if !os(macOS)
/// Settings are only kept here: nothing is activated, and nobody is asked for the microphone.
func session() throws {
    let session = AVAudioSession.sharedInstance()
    check(session === AVAudioSession.sharedInstance(), "one session")
    check(session.category == .soloAmbient && session.mode == .default && session.categoryOptions.isEmpty && session.routeSharingPolicy == .default, "a new session")
    check(session.availableCategories.contains(.playback) && session.availableModes.first == .default, "what there is")
    check(session.preferredSampleRate == 0 && session.preferredIOBufferDuration == 0 && session.preferredInput == nil && session.prefersInterruptionOnRouteDisconnect, "no preferences")
    check(!session.isInputGainSettable, "a new session's microphone")

    func fails(_ code: Int, _ domain: String, _ body: () throws -> Void) -> Bool {
        do { try body() } catch let error as NSError { return error.code == code && error.domain == domain }
        return false
    }
    try session.setCategory(.playback)
    check(session.category == .playback, "a category")
    check(fails(-50, "AVAudioSessionErrorDomain") { try session.setCategory(AVAudioSession.Category(rawValue: "None")) } && session.category == .playback, "no category")
    check(fails(-50, "AVAudioSessionErrorDomain") { try session.setMode(AVAudioSession.Mode(rawValue: "None")) } && session.mode == .default, "no mode")
    try session.setMode(.moviePlayback)
    try session.setCategory(.ambient)
    check(session.mode == .moviePlayback, "a mode stays with another category")
    try session.setCategory(.playback, options: .mixWithOthers)
    try session.setCategory(.ambient)
    check(session.categoryOptions == .mixWithOthers, "and so do the options")
    try session.setCategory(.playback, mode: .default, policy: .longFormAudio, options: [])
    check(session.routeSharingPolicy == .longFormAudio && session.categoryOptions.isEmpty && session.mode == .default, "a policy")
    check(fails(-50, NSOSStatusErrorDomain) { try session.setCategory(.ambient, mode: .default, policy: .longFormAudio) } && session.category == .playback, "a policy that it can't have")

    try session.setPreferredSampleRate(48000)
    try session.setPreferredIOBufferDuration(0.01)
    try session.setPreferredOutputNumberOfChannels(1)
    check(session.preferredSampleRate == 48000 && session.preferredIOBufferDuration == 0.01 && session.preferredOutputNumberOfChannels == 1, "preferences")
    check(fails(-4, NSOSStatusErrorDomain) { try session.setInputGain(0.5) } && session.inputGain == 1, "no gain")
    try session.setSupportsMultichannelContent(true)
    try session.setAllowHapticsAndSystemSoundsDuringRecording(true)
    check(session.supportsMultichannelContent && session.allowHapticsAndSystemSoundsDuringRecording, "more preferences")

    guard mock != nil else { return }
    check(!session.isOtherAudioPlaying && !session.secondaryAudioShouldBeSilencedHint, "nothing else plays")
    let output = items(session.currentRoute.outputs)[0], channels = items(output.channels!)
    check(items(session.currentRoute.inputs).isEmpty && session.availableInputs == nil && output.portType == .builtInSpeaker, "playing goes to the loudspeaker")
    check(channels.map(\.channelNumber) == [1, 2] && channels[1].channelLabel == kAudioChannelLabel_Right && channels[0].owningPortUID == output.uid, "its channels")
    check(session.sampleRate == 48000 && session.outputNumberOfChannels == 2 && session.inputNumberOfChannels == 0 && session.isInputAvailable, "the devices")
    try session.setCategory(.playAndRecord)
    let input = items(session.availableInputs!)[0]
    check(input.portType == .builtInMic && items(session.currentRoute.inputs) == [input] && session.inputNumberOfChannels == 1 && session.recordPermission == .granted, "recording")
    try session.setPreferredInput(input)
    check(session.preferredInput == input && fails(-50, "AVAudioSessionErrorDomain") { try session.setPreferredInput(output) }, "a microphone")
    try session.setActive(true)
    try session.setActive(false, options: .notifyOthersOnDeactivation)
}
try session()
#endif

print("AVFAudio tests passed")
