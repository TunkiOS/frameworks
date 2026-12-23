import AVFoundation
import CoreMedia
import CoreVideo
import Foundation
import QuartzCore

func check(_ isTrue: Bool, _ what: String, line: Int = #line) {
    precondition(isTrue, "line \(line): \(what)")
}
func near(_ a: Double, _ b: Double, _ tolerance: Double = 0.001) -> Bool { abs(a - b) <= tolerance }
/// The elements of an array from the framework. Swift checks their class, which fails when the system's framework with its classes of
/// the same names is in the program too.
func items<T: AnyObject>(_ array: [T]) -> [T] { (array as NSArray).map { unsafeBitCast($0 as AnyObject, to: T.self) } }
func message(_ object: NSObject) -> String { object.description.replacingOccurrences(of: "0x[0-9a-f]+", with: "P", options: .regularExpression) }
func code(_ text: String) -> UInt32 { text.utf8.reduce(0) { $0 << 8 | UInt32($1) } }

/// The program is loaded with a platform of its own when it runs against this framework.
let mock = ProcessInfo.processInfo.environment["TKP_PLATFORM_LIBRARY"].flatMap { dlopen($0, RTLD_NOW) }
let folder = FileManager.default.temporaryDirectory.appendingPathComponent("avfoundation-\(getpid())")
try! FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
defer { try? FileManager.default.removeItem(at: folder) }

func seconds(_ time: Double, _ scale: Int32 = 600) -> CMTime { CMTime(value: Int64((time * Double(scale)).rounded()), timescale: scale) }
func span(_ start: Double, _ length: Double) -> CMTimeRange { CMTimeRange(start: seconds(start), duration: seconds(length)) }
/// Waits for something that another thread does.
func wait(_ what: String, _ limit: Double = 20, line: Int = #line, until isDone: () -> Bool) {
    let end = Date().addingTimeInterval(limit)
    while !isDone(), Date() < end { RunLoop.main.run(until: Date().addingTimeInterval(0.005)) }
    check(isDone(), what, line: line)
}
func finish(_ body: (@escaping () -> Void) -> Void, _ what: String, line: Int = #line) {
    nonisolated(unsafe) var isDone = false
    body { isDone = true }
    wait(what, line: line) { isDone }
}

// MARK: Times

check(NSValue(time: seconds(1.5)).timeValue == seconds(1.5), "a value holds a time")
check(NSValue(timeRange: span(1, 2)).timeRangeValue == span(1, 2), "a value holds a range")
check(CMTIME_IS_INVALID(NSNumber(value: 3).timeValue), "a number isn't a time")
do {
    let coder = NSKeyedArchiver(requiringSecureCoding: true)
    coder.encode(seconds(1.5), forKey: "time")
    coder.encode(span(1, 2), forKey: "range")
    coder.finishEncoding()
    let decoder = try! NSKeyedUnarchiver(forReadingFrom: coder.encodedData)
    check(decoder.decodeTime(forKey: "time") == seconds(1.5) && decoder.decodeTimeRange(forKey: "range") == span(1, 2), "times are archived")
    check(!decoder.decodeTime(forKey: "nothing").isValid, "a time that isn't there is invalid")
}
check(AVMakeRect(aspectRatio: CGSize(width: 4, height: 3), insideRect: CGRect(x: 10, y: 0, width: 160, height: 90)) == CGRect(x: 30, y: 0, width: 120, height: 90), "a shape fits a rectangle")

// MARK: Metadata

let title = AVMutableMetadataItem()
title.identifier = .quickTimeMetadataTitle
title.value = "A film" as NSString
title.extendedLanguageTag = "en"
check(title.keySpace == .quickTimeMetadata && title.commonKey == .commonKeyTitle && title.stringValue == "A film", "an identifier names an item")
check(AVMetadataItem.identifier(forKey: "com.apple.quicktime.title", keySpace: .quickTimeMetadata) == .quickTimeMetadataTitle, "a key and a space make an identifier")
check(AVMetadataItem.keySpace(forIdentifier: .iTunesMetadataSongName) == .iTunes, "an identifier has a space")
check(items(AVMetadataItem.metadataItems(from: [title], filteredByIdentifier: .commonIdentifierTitle)).count == 1, "items are found by a common name")
check(AVMetadataItem.metadataItems(from: [title], filteredAndSortedAccordingToPreferredLanguages: ["fr"]).isEmpty, "items are filtered by language")

// MARK: Writing

let width = 64, height = 48, frames = 30
func picture(_ index: Int, _ pool: CVPixelBufferPool? = nil) -> CVPixelBuffer {
    var made: CVPixelBuffer?
    if let pool { CVPixelBufferPoolCreatePixelBuffer(nil, pool, &made) } else { CVPixelBufferCreate(nil, width, height, kCVPixelFormatType_32BGRA, nil, &made) }
    let pixels = made!
    CVPixelBufferLockBaseAddress(pixels, [])
    let row = CVPixelBufferGetBytesPerRow(pixels), bytes = CVPixelBufferGetBaseAddress(pixels)!.assumingMemoryBound(to: UInt8.self)
    for y in 0..<height { for x in 0..<width { for part in 0..<4 { bytes[y * row + x * 4 + part] = part == 3 ? 255 : UInt8(index * 8) } } }
    CVPixelBufferUnlockBaseAddress(pixels, [])
    return pixels
}
/// The mean brightness of a picture.
func level(_ pixels: CVPixelBuffer) -> Double {
    CVPixelBufferLockBaseAddress(pixels, .readOnly)
    defer { CVPixelBufferUnlockBaseAddress(pixels, .readOnly) }
    let row = CVPixelBufferGetBytesPerRow(pixels), bytes = CVPixelBufferGetBaseAddress(pixels)!.assumingMemoryBound(to: UInt8.self)
    let wide = CVPixelBufferGetWidth(pixels), high = CVPixelBufferGetHeight(pixels)
    var sum = 0
    for y in 0..<high { for x in 0..<wide { sum += Int(bytes[y * row + x * 4]) } }
    return Double(sum) / Double(wide * high)
}
/// Sound as a program has it: a tone of 441 Hz in two channels.
func sound(_ start: Int, _ count: Int) -> CMSampleBuffer {
    var kind = AudioStreamBasicDescription(mSampleRate: 44100, mFormatID: kAudioFormatLinearPCM, mFormatFlags: 9, mBytesPerPacket: 8, mFramesPerPacket: 1, mBytesPerFrame: 8, mChannelsPerFrame: 2, mBitsPerChannel: 32, mReserved: 0)
    var format: CMAudioFormatDescription?, block: CMBlockBuffer?, made: CMSampleBuffer?
    CMAudioFormatDescriptionCreate(allocator: nil, asbd: &kind, layoutSize: 0, layout: nil, magicCookieSize: 0, magicCookie: nil, extensions: nil, formatDescriptionOut: &format)
    var samples = [Float](repeating: 0, count: count * 2)
    for frame in 0..<count { for channel in 0..<2 { samples[frame * 2 + channel] = Float(0.5 * sin(2 * .pi * 441 * Double(start + frame) / 44100)) } }
    CMBlockBufferCreateWithMemoryBlock(allocator: nil, memoryBlock: nil, blockLength: count * 8, blockAllocator: nil, customBlockSource: nil, offsetToData: 0, dataLength: count * 8, flags: kCMBlockBufferAssureMemoryNowFlag, blockBufferOut: &block)
    CMBlockBufferReplaceDataBytes(with: samples, blockBuffer: block!, offsetIntoDestination: 0, dataLength: count * 8)
    CMAudioSampleBufferCreateReadyWithPacketDescriptions(allocator: nil, dataBuffer: block!, formatDescription: format!, sampleCount: count, presentationTimeStamp: CMTime(value: Int64(start), timescale: 44100), packetDescriptions: nil, sampleBufferOut: &made)
    return made!
}
let film = folder.appendingPathComponent("film.mov")
do {
    let writer = try! AVAssetWriter(outputURL: film, fileType: .mov)
    check(writer.status == .unknown && writer.outputFileType == .mov && writer.availableMediaTypes.contains(.video), "a writer begins with nothing")
    let video = AVAssetWriterInput(mediaType: .video, outputSettings: [AVVideoCodecKey: "avc1", AVVideoWidthKey: width, AVVideoHeightKey: height, AVVideoCompressionPropertiesKey: [AVVideoMaxKeyFrameIntervalKey: 10]])
    let audio = AVAssetWriterInput(mediaType: .audio, outputSettings: [AVFormatIDKey: kAudioFormatMPEG4AAC, AVSampleRateKey: 44100, AVNumberOfChannelsKey: 2])
    audio.languageCode = "fra"
    video.transform = CGAffineTransform(a: 0, b: 1, c: -1, d: 0, tx: 0, ty: 0)
    let adaptor = AVAssetWriterInputPixelBufferAdaptor(assetWriterInput: video, sourcePixelBufferAttributes: [kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA])
    check(adaptor.pixelBufferPool == nil && !video.isReadyForMoreMediaData, "nothing is ready before the writer starts")
    check(writer.canAdd(video) && writer.canAdd(audio), "a movie takes pictures and sound")
    writer.add(video)
    writer.add(audio)
    writer.metadata = [title]
    check(writer.inputs.count == 2 && writer.startWriting() && writer.status == .writing, "a writer starts")
    writer.startSession(atSourceTime: .zero)
    check(adaptor.pixelBufferPool != nil && video.isReadyForMoreMediaData, "pictures can be made then")
    nonisolated(unsafe) var index = 0
    let queue = DispatchQueue(label: "pictures")
    video.requestMediaDataWhenReady(on: queue) {
        while video.isReadyForMoreMediaData {
            guard index < frames else { return video.markAsFinished() }
            if !adaptor.append(picture(index, adaptor.pixelBufferPool), withPresentationTime: CMTime(value: Int64(index), timescale: 30)) { return }
            index += 1
        }
    }
    var frame = 0
    while frame < 44100 {
        wait("sound is taken") { audio.isReadyForMoreMediaData }
        let count = min(4410, 44100 - frame)
        check(audio.append(sound(frame, count)), "sound is given")
        frame += count
    }
    audio.markAsFinished()
    check(!audio.isReadyForMoreMediaData, "a finished input takes no more")
    wait("the pictures are given") { index == frames && !video.isReadyForMoreMediaData }
    finish({ writer.finishWriting(completionHandler: $0) }, "the movie is written")
    check(writer.status == .completed && writer.error == nil, "the writer is done")
    let again = try! AVAssetWriter(outputURL: film, fileType: .mov)
    check(!again.startWriting() && again.status == .failed && (again.error as NSError?)?.code == AVError.fileAlreadyExists.rawValue, "a file isn't written over")
}

// MARK: Assets

let asset = AVURLAsset(url: film)
check(message(asset) == "<AVURLAsset: P, URL = \(film.absoluteString)>", "an asset says where it is")
check(asset.statusOfValue(forKey: "duration", error: nil) == .unknown, "nothing is loaded at first")
finish({ asset.loadValuesAsynchronously(forKeys: ["duration", "tracks"], completionHandler: $0) }, "values are loaded")
check(asset.statusOfValue(forKey: "duration", error: nil) == .loaded && asset.statusOfValue(forKey: "metadata", error: nil) == .unknown, "what was asked for is loaded")
check(near(asset.duration.seconds, 1, 0.03) && asset.isPlayable && asset.isExportable && asset.isReadable && asset.isComposable, "the movie can be used")
let tracks = items(asset.tracks), video = items(asset.tracks(withMediaType: .video))[0], audio = items(asset.tracks(withMediaType: .audio))[0]
check(tracks.count == 2 && tracks[0] === items(asset.tracks)[0] && asset.track(withTrackID: video.trackID) === video, "tracks stay the same objects")
check(video.naturalSize == CGSize(width: width, height: height) && near(Double(video.nominalFrameRate), 30, 0.1), "the pictures are described")
check(video.preferredTransform == CGAffineTransform(a: 0, b: 1, c: -1, d: 0, tx: 0, ty: 0) && video.naturalTimeScale % 600 == 0, "the matrix is kept, and the scale can tell the times")
check(audio.languageCode == "fra" && audio.naturalTimeScale == 44100 && audio.preferredVolume == 1 && audio.asset === asset, "the sound is described")
check(video.hasMediaCharacteristic(.visual) && !video.hasMediaCharacteristic(.audible) && audio.hasMediaCharacteristic(.audible), "tracks have characteristics")
do {
    let format = video.formatDescriptions[0] as! CMFormatDescription, sound = audio.formatDescriptions[0] as! CMFormatDescription
    check(CMFormatDescriptionGetMediaSubType(format) == code("avc1") && CMVideoFormatDescriptionGetDimensions(format).width == Int32(width), "the coding of pictures is known")
    let atoms = CMFormatDescriptionGetExtension(format, extensionKey: kCMFormatDescriptionExtension_SampleDescriptionExtensionAtoms) as? [String: Any]
    check(atoms?["avcC"] is Data, "the decoder's settings are there")
    check(CMFormatDescriptionGetMediaSubType(sound) == kAudioFormatMPEG4AAC && CMAudioFormatDescriptionGetStreamBasicDescription(sound)!.pointee.mChannelsPerFrame == 2, "the coding of sound is known")
}
let named = items(AVMetadataItem.metadataItems(from: asset.metadata, filteredByIdentifier: .quickTimeMetadataTitle))
check(named.count == 1 && named[0].stringValue == "A film", "the title is kept")
check(items(asset.commonMetadata).contains { $0.commonKey == .commonKeyTitle }, "it has a common name")
// The system has no choice of sound for a track that isn't marked as one of several.
if let group = asset.mediaSelectionGroup(forMediaCharacteristic: .audible) {
    let options = items(group.options)
    check(options.count == 1 && options[0].extendedLanguageTag == "fr" && options[0].mediaType == .audio && group.defaultOption === options[0], "sound can be chosen")
    check(group.mediaSelectionOption(withPropertyList: options[0].propertyList()) === options[0], "a choice can be kept")
    check(items(AVMediaSelectionGroup.mediaSelectionOptions(from: group.options, filteredAndSortedAccordingToPreferredLanguages: ["fr-CA"])).count == 1, "choices are filtered by language")
    check(asset.mediaSelectionGroup(forMediaCharacteristic: .legible)?.options.isEmpty ?? true, "there is no text to choose")
}
do {
    let missing = AVURLAsset(url: folder.appendingPathComponent("nothing.mov"))
    var error: NSError?
    check(missing.tracks.isEmpty && !missing.isPlayable && missing.duration == .zero, "a movie that isn't there has nothing")
    check(missing.statusOfValue(forKey: "duration", error: &error) == .failed && error?.domain == AVFoundationErrorDomain && error?.code == -11800, "the error says so")
    let text = folder.appendingPathComponent("text.mov")
    try! Data("This is not a movie.".utf8).write(to: text)
    let bad = AVURLAsset(url: text)
    _ = bad.tracks
    check(bad.statusOfValue(forKey: "tracks", error: &error) == .failed && error?.code == -11829, "a file of another kind is refused")
}
check(AVURLAsset.isPlayableExtendedMIMEType("video/mp4; codecs=\"avc1.42E01E, mp4a.40.2\"") && !AVURLAsset.isPlayableExtendedMIMEType("text/plain"), "playable types are known")

/// Gives a file's bytes for an address that only the program knows.
final class Server: NSObject, AVAssetResourceLoaderDelegate {
    let bytes: Data
    var asked = 0
    init(_ bytes: Data) { self.bytes = bytes }
    func resourceLoader(_ loader: AVAssetResourceLoader, shouldWaitForLoadingOfRequestedResource request: AVAssetResourceLoadingRequest) -> Bool {
        asked += 1
        if let information = request.contentInformationRequest {
            information.contentType = AVFileType.mov.rawValue
            information.contentLength = Int64(bytes.count)
            information.isByteRangeAccessSupported = true
        }
        if let wanted = request.dataRequest {
            let start = Int(wanted.requestedOffset), end = wanted.requestsAllDataToEndOfResource ? bytes.count : min(bytes.count, start + wanted.requestedLength)
            wanted.respond(with: bytes.subdata(in: start..<end))
        }
        request.finishLoading()
        return true
    }
}
do {
    let served = AVURLAsset(url: URL(string: "program://film")!), server = Server(try! Data(contentsOf: film))
    served.resourceLoader.setDelegate(server, queue: DispatchQueue(label: "server"))
    check(served.tracks.count == 2 && near(served.duration.seconds, 1, 0.03) && server.asked > 0, "a program gives the bytes itself")
}

// MARK: Reading

func samples(_ reader: AVAssetReader, _ output: AVAssetReaderOutput) -> [CMSampleBuffer] {
    var found: [CMSampleBuffer] = []
    while let sample = output.copyNextSampleBuffer() { if CMSampleBufferGetNumSamples(sample) > 0 { found.append(sample) } }
    return found
}
do {
    let reader = try! AVAssetReader(asset: asset)
    let pictures = AVAssetReaderTrackOutput(track: video, outputSettings: [kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA])
    let sounds = AVAssetReaderTrackOutput(track: audio, outputSettings: [AVFormatIDKey: kAudioFormatLinearPCM])
    check(reader.canAdd(pictures) && reader.status == .unknown, "a reader takes outputs")
    reader.add(pictures)
    reader.add(sounds)
    check(reader.startReading() && reader.status == .reading && !reader.canAdd(pictures), "a reader starts")
    let read = samples(reader, pictures), heard = samples(reader, sounds)
    check(read.count == frames && CMSampleBufferGetPresentationTimeStamp(read[3]) == CMTime(value: 3, timescale: 30), "every picture is read")
    check([0, 10, 25].allSatisfy { near(level(CMSampleBufferGetImageBuffer(read[$0])!), Double($0 * 8), 6) }, "the pictures are those written: \([0, 10, 25].map { level(CMSampleBufferGetImageBuffer(read[$0])!) })")
    let kind = CMAudioFormatDescriptionGetStreamBasicDescription(CMSampleBufferGetFormatDescription(heard[0])!)!.pointee
    check(kind.mFormatFlags == 9 && kind.mBitsPerChannel == 32 && kind.mChannelsPerFrame == 2, "sound comes as floating-point numbers")
    check(abs(heard.reduce(0) { $0 + CMSampleBufferGetNumSamples($1) } - 44100) < 2200, "all the sound is read")
    var loudest: Float = 0
    for sample in heard {
        let block = CMSampleBufferGetDataBuffer(sample)!, count = CMBlockBufferGetDataLength(block)
        var values = [Float](repeating: 0, count: count / 4)
        CMBlockBufferCopyDataBytes(block, atOffset: 0, dataLength: count, destination: &values)
        loudest = max(loudest, values.max()!)
    }
    check(near(Double(loudest), 0.5, 0.06), "the sound is as loud as it was")
    check(reader.status == .completed && reader.error == nil, "the reader is done")
}
do {
    let reader = try! AVAssetReader(asset: asset), coded = AVAssetReaderTrackOutput(track: video, outputSettings: nil)
    reader.timeRange = span(0.5, 0.2)
    reader.add(coded)
    check(reader.startReading(), "coded samples can be read")
    let read = samples(reader, coded)
    check(!read.isEmpty && read.allSatisfy { CMSampleBufferGetDataBuffer($0) != nil }, "they have bytes")
    let notes = CMSampleBufferGetSampleAttachmentsArray(read[0], createIfNecessary: false) as? [[String: Any]]
    check(notes?[0][kCMSampleAttachmentKey_NotSync as String] as? Bool != true, "the first one can be decoded by itself")
}
do {
    let mix = AVMutableAudioMix(), volume = AVMutableAudioMixInputParameters(track: audio)
    volume.setVolume(0, at: .zero)
    volume.setVolumeRamp(fromStartVolume: 0, toEndVolume: 1, timeRange: span(0.25, 0.5))
    mix.inputParameters = [volume]
    var start: Float = -1, end: Float = -1, range = CMTimeRange()
    check(volume.getVolumeRamp(for: seconds(0.5), startVolume: &start, endVolume: &end, timeRange: &range) && start == 0 && end == 1 && range == span(0.25, 0.5), "a ramp is found")
    let reader = try! AVAssetReader(asset: asset)
    let output = AVAssetReaderAudioMixOutput(audioTracks: [audio], audioSettings: [AVFormatIDKey: kAudioFormatLinearPCM, AVLinearPCMBitDepthKey: 16, AVLinearPCMIsFloatKey: false, AVNumberOfChannelsKey: 1])
    output.audioMix = mix
    reader.add(output)
    check(reader.startReading(), "a mix is read")
    var heard: [Int16] = []
    for sample in samples(reader, output) {
        let block = CMSampleBufferGetDataBuffer(sample)!, count = CMBlockBufferGetDataLength(block)
        var values = [Int16](repeating: 0, count: count / 2)
        CMBlockBufferCopyDataBytes(block, atOffset: 0, dataLength: count, destination: &values)
        heard += values
    }
    func loudness(_ range: Range<Int>) -> Double { Double(heard[range].max()!) / 32767 }
    check(loudness(0..<8000) < 0.01 && near(loudness(21000..<22000), 0.35, 0.03) && near(loudness(36000..<40000), 0.71, 0.05), "the volume follows the ramp: \(loudness(0..<8000)) \(loudness(21000..<22000)) \(loudness(36000..<40000))")
}

// MARK: Images

do {
    let generator = AVAssetImageGenerator(asset: asset)
    generator.requestedTimeToleranceBefore = .zero
    generator.requestedTimeToleranceAfter = .zero
    var actual = CMTime()
    let image = try! generator.copyCGImage(at: seconds(0.51), actualTime: &actual)
    check(image.width == width && image.height == height && image.bitsPerPixel == 32 && near(actual.seconds, 0.5), "a picture is found by its time")
    generator.appliesPreferredTrackTransform = true
    generator.maximumSize = CGSize(width: 24, height: 0)
    let turned = try! generator.copyCGImage(at: .zero, actualTime: nil)
    check(turned.width == 24 && turned.height == 32, "it is turned, and no larger than asked for")
    nonisolated(unsafe) var results: [AVAssetImageGenerator.Result] = []
    generator.generateCGImagesAsynchronously(forTimes: [NSValue(time: .zero), NSValue(time: seconds(9))]) { _, image, _, result, _ in results.append(result) }
    wait("images are made") { results.count == 2 }
    check(results == [.succeeded, .failed], "there is none long after the end")
}

// MARK: Compositions

do {
    let composition = AVMutableComposition()
    check(composition.duration == .zero && composition.tracks.isEmpty, "a composition begins empty")
    try! composition.insertTimeRange(span(0.25, 0.5), of: asset, at: .zero)
    check(composition.tracks.count == 2 && composition.duration == seconds(0.5), "a part of a movie is put in")
    try! composition.insertTimeRange(span(0, 0.5), of: asset, at: seconds(1))
    let track = items(composition.tracks(withMediaType: .video))[0]
    check(track.segments.count == 3 && track.segments[1].isEmpty && track.segments[1].timeMapping.target == span(0.5, 0.5), "what lies between is empty")
    check(track.segments[0].sourceURL == film && track.segments[0].sourceTrackID == video.trackID, "a segment knows its source")
    composition.scaleTimeRange(span(0, 0.5), toDuration: seconds(1))
    check(composition.duration == seconds(2) && track.segments[0].timeMapping.source == span(0.25, 0.5), "a range is slowed down")
    composition.removeTimeRange(span(1, 0.5))
    check(composition.duration == seconds(1.5) && track.segments.count == 2, "a range is taken out")
    composition.insertEmptyTimeRange(span(0.5, 1))
    check(composition.duration == seconds(2.5) && track.segment(forTrackTime: seconds(1))!.isEmpty, "a gap is made")
    track.segments = [AVCompositionTrackSegment(timeRange: span(1, 1))]
    check(track.segments.count == 4, "invalid segments change nothing")
    do {
        try track.validateSegments([AVCompositionTrackSegment(timeRange: span(1, 1))])
        check(false, "segments must follow each other")
    } catch { check((error as NSError).code == AVError.compositionTrackSegmentsNotContiguous.rawValue, "the error says what is wrong") }
    let copy = composition.copy() as! AVComposition
    composition.removeTrack(track)
    check(copy.tracks.count == 2 && composition.tracks.count == 1 && copy.duration == seconds(2.5), "a copy stays as it was")
    let reader = try! AVAssetReader(asset: copy), output = AVAssetReaderTrackOutput(track: items(copy.tracks(withMediaType: .video))[0], outputSettings: [kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA])
    reader.add(output)
    check(reader.startReading(), "a composition is read")
    let read = samples(reader, output)
    check(near(level(CMSampleBufferGetImageBuffer(read[0])!), 7.5 * 8, 9), "it begins with the movie's part: \(level(CMSampleBufferGetImageBuffer(read[0])!))")
}

// MARK: Export

do {
    let presets = AVAssetExportSession.allExportPresets(), fitting = AVAssetExportSession.exportPresets(compatibleWith: asset)
    check(presets.contains(AVAssetExportPresetHighestQuality) && !presets.contains(AVAssetExportPresetPassthrough) && Set(presets).subtracting(fitting).allSatisfy { $0.contains("Alpha") || $0.contains("MVHEVC") }, "presets are known")
    check(!fitting.contains { $0.contains("Alpha") || $0.contains("MVHEVC") } && AVAssetExportSession(asset: asset, presetName: "nothing") == nil, "presets that need more don't fit")
    let session = AVAssetExportSession(asset: asset, presetName: AVAssetExportPresetPassthrough)!, target = folder.appendingPathComponent("part.mov")
    check(session.supportedFileTypes.contains(.mov) && session.status == .unknown && session.progress == 0, "a session begins with nothing done")
    session.outputURL = target
    session.outputFileType = .mov
    session.timeRange = span(0, 0.5)
    finish({ session.exportAsynchronously(completionHandler: $0) }, "a part is exported")
    check(session.status == .completed && session.progress == 1 && session.error == nil, "the export is done")
    check(near(AVURLAsset(url: target).duration.seconds, 0.5, 0.05), "the file has the part")
    let sound = AVAssetExportSession(asset: asset, presetName: AVAssetExportPresetAppleM4A)!
    sound.outputURL = folder.appendingPathComponent("sound.m4a")
    sound.outputFileType = .m4a
    finish({ sound.exportAsynchronously(completionHandler: $0) }, "sound is exported")
    let made = AVURLAsset(url: sound.outputURL!)
    check(sound.status == .completed && made.tracks.count == 1 && items(made.tracks)[0].mediaType == .audio, "the file has the sound only")
    let again = AVAssetExportSession(asset: asset, presetName: AVAssetExportPresetPassthrough)!
    again.outputURL = target
    again.outputFileType = .mov
    finish({ again.exportAsynchronously(completionHandler: $0) }, "an export ends")
    check(again.status == .failed && (again.error as NSError?)?.code == AVError.fileAlreadyExists.rawValue, "a file isn't written over")
}

// MARK: Playing

/// What the tests' platform heard, or nil with the system's, which is always muted.
func heard() -> Int? {
    guard let mock, let symbol = dlsym(mock, "mockHeard") else { return nil }
    return Int(unsafeBitCast(symbol, to: (@convention(c) () -> Int32).self)())
}
final class Watcher: NSObject {
    let body: () -> Void
    init(_ body: @escaping () -> Void) { self.body = body }
    override func observeValue(forKeyPath keyPath: String?, of object: Any?, change: [NSKeyValueChangeKey: Any]?, context: UnsafeMutableRawPointer?) { body() }
}
func note(_ name: Notification.Name, _ object: Any?, _ body: @escaping (Notification) -> Void) -> NSObjectProtocol {
    NotificationCenter.default.addObserver(forName: name, object: object, queue: nil, using: body)
}

do {
    let player = AVPlayer()
    check(player.status == .unknown && player.rate == 0 && player.defaultRate == 1 && player.volume == 1 && !player.isMuted, "a player begins like this")
    check(player.actionAtItemEnd == .pause && player.automaticallyWaitsToMinimizeStalling && player.currentItem == nil && !player.currentTime().isValid, "a player without an item")
    check(player.timeControlStatus == .paused && player.reasonForWaitingToPlay == nil, "a player begins paused")
    player.play()
    check(player.rate == 1 && player.timeControlStatus == .waitingToPlayAtSpecifiedRate && player.reasonForWaitingToPlay == .noItemToPlay, "a player waits for an item")
    player.pause()
    player.isMuted = mock == nil

    let item = AVPlayerItem(asset: asset)
    check(item.status == .unknown && item.duration == asset.duration && item.presentationSize == .zero && item.currentTime() == .zero, "an item begins like this")
    check(item.isPlaybackBufferEmpty && !item.isPlaybackLikelyToKeepUp && !item.forwardPlaybackEndTime.isValid && item.audioTimePitchAlgorithm == .timeDomain, "an item has nothing yet")
    let output = AVPlayerItemVideoOutput(pixelBufferAttributes: [kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA])
    item.add(output)
    let layer = AVPlayerLayer(player: player)
    layer.frame = CGRect(x: 0, y: 0, width: 640, height: 640)
    check(!layer.isReadyForDisplay && layer.videoGravity == .resizeAspect && layer.videoRect == .zero, "a layer shows nothing yet")
    var states: [Int] = []
    let watcher = Watcher { states.append(item.status.rawValue) }
    item.addObserver(watcher, forKeyPath: "status", context: nil)
    player.replaceCurrentItem(with: item)
    wait("the item is ready") { item.status == .readyToPlay && player.status == .readyToPlay }
    check(states == [1] && item.error == nil && player.currentItem === item, "the item says that it is ready")
    item.removeObserver(watcher, forKeyPath: "status")
    check(near(item.duration.seconds, 1, 0.05) && item.presentationSize == CGSize(width: 48, height: 64) && items(item.tracks).count == 2, "a ready item knows its movie")
    check(items(item.tracks).allSatisfy(\.isEnabled) && item.canPlayReverse && item.canStepForward, "tracks of an item are played")
    check(items(item.seekableTimeRanges).count == 1 && near(items(item.seekableTimeRanges)[0].timeRangeValue.end.seconds, 1, 0.05), "one can go anywhere")
    wait("the layer is ready") { layer.isReadyForDisplay }
    check(layer.videoRect == CGRect(x: 80, y: 0, width: 480, height: 640), "a picture fits its layer")
    layer.videoGravity = .resizeAspectFill
    check(layer.videoRect == layer.bounds, "a picture fills its layer")

    // Going to a time
    nonisolated(unsafe) var answers: [Bool] = []
    player.seek(to: seconds(0.5), toleranceBefore: .zero, toleranceAfter: .zero) { answers.append($0) }
    wait("a time is gone to") { !answers.isEmpty }
    check(answers == [true] && player.currentTime() == seconds(0.5), "the time is the one asked for")
    var shown = CMTime.invalid
    wait("the output has the picture") { output.hasNewPixelBuffer(forItemTime: seconds(0.5)) }
    let pixels = output.copyPixelBuffer(forItemTime: seconds(0.5), itemTimeForDisplay: &shown)!
    check(near(level(pixels), 15 * 8, 9) && near(shown.seconds, 0.5), "the picture is the one at the time: \(level(pixels)) \(shown.seconds)")
    answers = []
    player.seek(to: .invalid) { answers.append($0) }
    player.seek(to: seconds(50)) { answers.append($0) }
    wait("a time that is none is refused, and one after the end is gone to") { answers == [false, true] }
    check(near(player.currentTime().seconds, 1, 0.11), "nothing comes after the end")
    answers = []
    player.seek(to: seconds(-3)) { answers.append($0) }
    wait("a time before the start is gone to") { answers == [true] }
    check(player.currentTime() == .zero, "nothing comes before the start")
    item.step(byCount: 3)
    wait("a step is made") { near(player.currentTime().seconds, 0.1, 0.005) }
    answers = []
    player.seek(to: .zero) { answers.append($0) }
    wait("back to the start") { !answers.isEmpty }

    // Playing to the end
    var periods: [Double] = [], isPassed = false, ends = 0, rates: [Float] = []
    let periodic = player.addPeriodicTimeObserver(forInterval: seconds(0.25), queue: .main) { periods.append($0.seconds) }
    let boundary = player.addBoundaryTimeObserver(forTimes: [NSValue(time: seconds(0.4))], queue: .main) { isPassed = true }
    let ending = note(.AVPlayerItemDidPlayToEndTime, item) { _ in ends += 1 }, changing = note(AVPlayer.rateDidChangeNotification, player) { _ in rates.append(player.rate) }
    let before = heard()
    player.play()
    check(player.rate == 1, "the rate changes at once")
    wait("the movie is played") { player.timeControlStatus == .playing }
    wait("the movie ends") { ends == 1 }
    wait("the player stops") { player.rate == 0 && player.timeControlStatus == .paused }
    check(isPassed && periods.count >= 4 && zip(periods, periods.dropFirst()).allSatisfy { $0 <= $1 + 0.001 }, "observers are told: \(periods)")
    check(rates == [1, 0], "the rate is told: \(rates)")
    check(near(player.currentTime().seconds, 1, 0.05), "the time stays at the end")
    if let before, let now = heard() { check(now - before > 20000, "the sound is heard: \(now - before)") }
    [ending, changing].forEach(NotificationCenter.default.removeObserver)
    player.removeTimeObserver(periodic)
    player.removeTimeObserver(boundary)

    // Backwards, and to an end of its own
    player.rate = -1
    wait("the movie runs backwards") { player.currentTime().seconds < 0.7 }
    player.pause()
    item.forwardPlaybackEndTime = seconds(0.9)
    ends = 0
    let own = note(.AVPlayerItemDidPlayToEndTime, item) { _ in ends += 1 }
    player.actionAtItemEnd = .none
    player.play()
    wait("the movie ends where it was told to") { ends == 1 }
    check(player.rate == 1, "the player goes on when it is told to")
    NotificationCenter.default.removeObserver(own)
    player.replaceCurrentItem(with: nil)
    check(player.currentItem == nil, "the item is taken out")
    wait("the layer is empty") { !layer.isReadyForDisplay }

    let bad = AVPlayerItem(url: folder.appendingPathComponent("nothing.mov"))
    player.replaceCurrentItem(with: bad)
    wait("an item without a file fails") { bad.status == .failed }
    check(bad.error != nil && player.status == .readyToPlay, "the item has the error, not the player")
}
do {
    let first = AVPlayerItem(asset: asset), second = AVPlayerItem(asset: asset), third = AVPlayerItem(asset: asset)
    let queue = AVQueuePlayer(items: [first, second])
    queue.isMuted = mock == nil
    check(queue.actionAtItemEnd == .advance && queue.currentItem === first && items(queue.items()).count == 2, "a queue begins with its first item")
    check(queue.canInsert(third, after: nil) && !queue.canInsert(first, after: nil), "an item is in a queue once")
    queue.insert(third, after: first)
    check(items(queue.items()).elementsEqual([first, third, second], by: ===), "an item is inserted after another")
    queue.remove(third)
    first.forwardPlaybackEndTime = seconds(0.2)
    queue.play()
    wait("the queue goes on") { queue.currentItem === second }
    check(queue.rate == 1 && items(queue.items()).count == 1, "the queue keeps playing")
    queue.advanceToNextItem()
    check(queue.currentItem == nil && queue.items().isEmpty, "the queue is empty at its end")
}
do {
    let queue = AVQueuePlayer()
    queue.isMuted = mock == nil
    let looper = AVPlayerLooper(player: queue, templateItem: AVPlayerItem(asset: asset), timeRange: span(0.2, 0.2))
    wait("a looper is ready") { looper.status == .ready }
    check(items(looper.loopingPlayerItems).count >= 2 && looper.loopCount == 0, "a looper has copies of its item")
    queue.play()
    wait("the item is played again") { looper.loopCount >= 2 }
    looper.disableLooping()
    wait("the queue ends") { queue.currentItem == nil }
}

// MARK: Rendering

do {
    let renderer = AVSampleBufferAudioRenderer(), synchronizer = AVSampleBufferRenderSynchronizer()
    check(renderer.status == .unknown && renderer.volume == 1 && !renderer.isMuted && renderer.isReadyForMoreMediaData && !renderer.hasSufficientMediaDataForReliablePlaybackStart, "a renderer begins empty")
    check(synchronizer.rate == 0 && synchronizer.renderers.isEmpty && synchronizer.currentTime() == .zero && synchronizer.delaysRateChangeUntilHasSufficientMediaData, "a synchronizer begins at zero")
    renderer.isMuted = mock == nil
    let layer = AVSampleBufferDisplayLayer()
    layer.frame = CGRect(x: 0, y: 0, width: 64, height: 48)
    check(layer.status == .unknown && layer.videoGravity == .resizeAspect && layer.controlTimebase == nil, "a layer begins empty")
    synchronizer.addRenderer(renderer)
    synchronizer.addRenderer(layer)
    check(synchronizer.renderers.count == 2, "renderers are added")
    // The movie's own samples, still coded
    let reader = try! AVAssetReader(asset: asset), coded = AVAssetReaderTrackOutput(track: video, outputSettings: nil), plain = AVAssetReaderTrackOutput(track: audio, outputSettings: nil)
    reader.add(coded)
    reader.add(plain)
    check(reader.startReading(), "the movie is read")
    let before = heard()
    renderer.requestMediaDataWhenReady(on: .main) {
        while renderer.isReadyForMoreMediaData {
            guard let sample = plain.copyNextSampleBuffer() else { return renderer.stopRequestingMediaData() }
            renderer.enqueue(sample)
        }
    }
    layer.requestMediaDataWhenReady(on: .main) {
        while layer.isReadyForMoreMediaData {
            guard let sample = coded.copyNextSampleBuffer() else { return layer.stopRequestingMediaData() }
            layer.enqueue(sample)
        }
    }
    wait("samples are taken") { renderer.status == .rendering && layer.status == .rendering && renderer.hasSufficientMediaDataForReliablePlaybackStart }
    var isPassed = false
    let watch = synchronizer.addBoundaryTimeObserver(forTimes: [NSValue(time: seconds(0.6))], queue: .main) { isPassed = true }
    synchronizer.setRate(1, time: .zero)
    check(synchronizer.rate == 1, "the clock runs")
    wait("the clock is followed") { isPassed }
    check(synchronizer.currentTime().seconds >= 0.6, "the time is passed")
    synchronizer.removeTimeObserver(watch)
    if let before, let now = heard() { check(now - before > 10000, "the sound is heard: \(now - before)") }
    synchronizer.rate = 0
    let stopped = synchronizer.currentTime()
    RunLoop.main.run(until: Date().addingTimeInterval(0.05))
    check(near(synchronizer.currentTime().seconds, stopped.seconds, 0.02), "the clock stands still")
    nonisolated(unsafe) var isRemoved: Bool?
    synchronizer.removeRenderer(renderer, at: .invalid) { isRemoved = $0 }
    wait("a renderer is removed") { isRemoved == true }
    check(synchronizer.renderers.count == 1, "one is left")
    layer.flushAndRemoveImage()
}

// MARK: Capture

do {
    let session = AVCaptureSession(), output = AVCaptureVideoDataOutput()
    check(session.sessionPreset == .high && session.inputs.isEmpty && session.outputs.isEmpty && session.connections.isEmpty && !session.isRunning, "a session begins empty")
    check(session.canSetSessionPreset(.vga640x480) && !session.canSetSessionPreset(AVCaptureSession.Preset(rawValue: "x")), "presets are known")
    check(session.canAddOutput(output), "an output can be added")
    session.beginConfiguration()
    session.addOutput(output)
    session.commitConfiguration()
    check(!session.canAddOutput(output) && items(session.outputs).count == 1 && output.connections.isEmpty, "an output is added once")
    check(output.alwaysDiscardsLateVideoFrames && output.availableVideoPixelFormatTypes.contains(kCVPixelFormatType_32BGRA), "an output says what it could give")
    var notes: [String] = []
    let starting = note(.AVCaptureSessionDidStartRunning, session) { _ in notes.append("start") }, stopping = note(.AVCaptureSessionDidStopRunning, session) { _ in notes.append("stop") }
    session.startRunning()
    check(session.isRunning, "a session runs without a device")
    wait("the start is told") { notes == ["start"] }
    session.stopRunning()
    wait("the stop is told") { notes == ["start", "stop"] && !session.isRunning }
    [starting, stopping].forEach(NotificationCenter.default.removeObserver)
    session.removeOutput(output)
    check(session.outputs.isEmpty && session.canAddOutput(output), "an output is removed")
    let layer = AVCaptureVideoPreviewLayer(session: session)
    check(layer.session === session && layer.connection == nil && layer.videoGravity == .resizeAspect, "a preview has its session")
    let settings = AVCapturePhotoSettings(), copy = settings.copy() as! AVCapturePhotoSettings
    check(settings.uniqueID == copy.uniqueID && AVCapturePhotoSettings(from: settings).uniqueID != settings.uniqueID && settings.format?[AVVideoCodecKey] as? String == "jpeg", "settings have a number")
    check(AVCaptureDevice(uniqueID: "none") == nil && AVCaptureMetadataOutput().availableMetadataObjectTypes.isEmpty, "nothing is there that isn't")
    let file = AVCaptureMovieFileOutput()
    check(!file.isRecording && file.movieFragmentInterval == seconds(10, 1) && file.outputFileURL == nil, "a file output records nothing")
}

do {
    final class Listener: NSObject, AVAssetDownloadDelegate {
        var isInvalid = false
        func urlSession(_ session: URLSession, didBecomeInvalidWithError error: Error?) { isInvalid = true }
    }
    let listener = Listener()
    let session = AVAssetDownloadURLSession(configuration: .ephemeral, assetDownloadDelegate: listener, delegateQueue: .main)
    check(session.delegate === listener && session.delegateQueue === OperationQueue.main, "a session for downloads")
    session.sessionDescription = "Downloads"
    check(session.sessionDescription == "Downloads", "it has a description")
    let asset = AVURLAsset(url: URL(string: "https://example.invalid/movie.m3u8")!)
    check(session.makeAssetDownloadTask(asset: asset, assetTitle: "Movie", assetArtworkData: nil, options: nil) == nil, "nothing is downloaded")
    session.finishTasksAndInvalidate()
    wait("the session ends") { listener.isInvalid }
}

print("AVFoundation: passed")
