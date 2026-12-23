import AudioToolboxPrivate
import Foundation

/// What an `AudioConverterRef` stands for.
final class ConverterObject {
    let converter: Converter
    private var inputLayout: ChannelLayout?, outputLayout: ChannelLayout?

    init(from input: StreamFormat, to output: StreamFormat) throws { converter = try Converter(from: input, to: output) }
    init(_ converter: Converter) { self.converter = converter }

    var input: StreamFormat { converter.input }
    var output: StreamFormat { converter.output }

    /// The value of a property and whether it can be set.
    func value(_ property: UInt32) throws -> (value: PropertyValue, isSettable: Bool) {
        if let setting = converter.settings[property] { return (.word(setting), true) }
        let isCoded = converter.isDecoding || converter.isEncoding
        switch text(of: property) {
        case "mibs": return (.word(isCoded ? 0 : input.bytesPerFrame), false)
        case "mobs" where !isCoded && (!converter.isResampling || input.bytesPerFrame == output.bytesPerFrame): return (.word(output.bytesPerFrame), false)
        case "xips": return (.word(UInt32(converter.maximumPacketSize(input))), false)
        case "xops": return (.word(UInt32(converter.maximumPacketSize(output))), false)
        case "prim":
            guard isCoded || converter.isResampling else { return (.bytes([]), false) }
            return (.bytes(raw(AudioConverterPrimeInfo(leadingFrames: UInt32(converter.primingFrames), trailingFrames: 0))), converter.isDecoding)
        case "chmp": return (.bytes(converter.channelMap.flatMap { raw($0) }), true)
        case "acid": return (.bytes(raw(input.description)), false)
        case "acod": return (.bytes(raw(output.description)), false)
        case "cmgc" where !converter.encoderCookie.isEmpty: return (.bytes(converter.encoderCookie), true)
        case "dmgc" where !converter.cookie.isEmpty: return (.bytes(converter.cookie), true)
        case "brat" where output.formatID == code("aac "): return (.word(UInt32(converter.bitRate)), true)
        case "aebr" where converter.isEncoding, "vebr" where converter.isEncoding: return (.ranges((try? FormatCatalog.bitRates(output.formatID)) ?? []), false)
        case "aesr" where converter.isEncoding, "vesr" where converter.isEncoding: return (.ranges((try? FormatCatalog.sampleRates(output.formatID)) ?? []), false)
        case "icl ", "ocl ":
            let isInput = text(of: property) == "icl ", format = isInput ? input : output
            guard let layout = (isInput ? inputLayout : outputLayout) ?? (isCoded ? ChannelLayout.usual(channels: Int(format.channels)) : nil) else { throw AudioError.format }
            return (.bytes(layout.bytes()), true)
        default: throw AudioError("prop")
        }
    }

    /// How much is needed of one side for so much of the other, in bytes.
    func calculate(_ property: UInt32, _ size: UInt32) throws -> UInt32 {
        let (from, to) = (Double(max(1, input.bytesPerFrame)), Double(max(1, output.bytesPerFrame)))
        guard !converter.isDecoding, !converter.isEncoding else { throw AudioError("prop") }
        let step = converter.isResampling ? input.sampleRate / output.sampleRate : 1
        return text(of: property) == "cibs" ? UInt32((Double(size) / to * step).rounded(.up) * from) : UInt32((Double(size) / from / step).rounded(.down) * to)
    }

    func set(_ property: UInt32, _ bytes: [UInt8]) throws {
        switch text(of: property) {
        case "chmp":
            guard bytes.count == converter.channelMap.count * 4 else { throw AudioError.badSize }
            converter.channelMap = try converter.channelMap.indices.map { try plain(Array(bytes[(4 * $0)...])) }
        case "dmgc": try converter.setCookie(bytes)
        case "cmgc" where converter.isEncoding: break
        case "brat": try converter.setBitRate(Int(try plain(bytes) as UInt32))
        case "icl ", "ocl ":
            let isInput = text(of: property) == "icl ", layout = try ChannelLayout(bytes, or: .badSize)
            guard layout.channels == (isInput ? input : output).channels else { throw AudioError.format }
            if isInput { inputLayout = layout } else { outputLayout = layout }
            // With both known, each channel goes to where the other side has it.
            if let from = inputLayout?.resolved, let to = outputLayout?.resolved, from.count > 1 {
                converter.channelMap = to.map { label in from.firstIndex(of: label).map { Int32($0) } ?? -1 }
            }
        case "prim" where converter.isDecoding || converter.isEncoding || converter.isResampling: let _: AudioConverterPrimeInfo = try plain(bytes)
        default: try converter.set(property, plain(bytes))
        }
    }

    /// Makes frames or packets from what a function of the program gives.
    func fill(_ reference: AudioConverterRef, _ procedure: AudioConverterComplexInputDataProc, _ context: UnsafeMutableRawPointer?, _ count: Size?, _ out: UnsafeMutablePointer<AudioBufferList>?,
              _ descriptions: Descriptions?) throws {
        guard let count, let out else { throw AudioError.parameter }
        let buffers = Buffers(out), given = Buffers.allocate(input.blocks)
        let described = UnsafeMutablePointer<Descriptions?>.allocate(capacity: 1)
        defer {
            given.free()
            described.deallocate()
        }
        var wanted = Int(count.pointee), room = Int.max
        count.pointee = 0
        if converter.isEncoding {
            guard buffers.count > 0, output.bytesPerPacket > 0 || descriptions != nil else { throw AudioError(buffers.count > 0 ? "!pkd" : "otsz") }
            room = Int(buffers[0].mDataByteSize)
        } else {
            guard buffers.count >= output.blocks else { throw AudioError.parameter }
            wanted = min(wanted, buffers.frames(of: output))
        }
        let (made, failure) = converter.fill(wanted, bytes: room) { needed in
            for block in 0..<given.count { given[block] = AudioBuffer(mNumberChannels: input.isInterleaved ? input.channels : 1, mDataByteSize: 0, mData: nil) }
            var units = UInt32(clamping: needed)
            described.initialize(to: nil)
            let result = procedure(reference, &units, given.list, input.bytesPerPacket == 0 ? described : nil, context)
            // What comes along with an error is lost.
            try check(result)
            guard units > 0 else { return .end }
            guard converter.isDecoding else {
                // The frames that were said to be there, but not more than the bytes have.
                guard let samples = given.samples(input, frames: Int(units)), samples.first?.isEmpty == false else { throw AudioError("insz") }
                return .samples(samples)
            }
            return .packets(try packets(given[0].mData, bytes: Int(given[0].mDataByteSize), count: Int(units), input, described.pointee))
        }
        switch made {
        case .samples(let samples): buffers.write(samples, output)
        case .packets(let packets):
            guard !packets.isEmpty || failure != nil || wanted == 0 || room >= converter.maximumPacketSize(output) || converter.isDone else { throw AudioError("otsz") }
            buffers.write(packets, output.bytesPerPacket > 0 ? nil : descriptions)
        }
        count.pointee = UInt32(made.count)
        if let failure { throw failure }
    }

    /// Converts samples that are all there already, when each frame makes one frame.
    func convert(frames: Int, _ source: Buffers, _ target: Buffers) throws {
        guard !converter.isDecoding, !converter.isEncoding, !converter.isResampling, source.count >= input.blocks, target.count >= output.blocks else { throw AudioError.parameter }
        guard source.frames(of: input) >= frames, target.frames(of: output) >= frames else { throw AudioError("insz") }
        guard let samples = source.samples(input, frames: frames) else { throw AudioError.parameter }
        var isGiven = false
        let made = converter.fill(frames) { _ in
            defer { isGiven = true }
            return isGiven ? .end : .samples(samples)
        }
        if case .samples(let samples) = made.output { target.write(samples, output) }
    }
}

@_cdecl("AudioConverterNew")
public func newConverter(_ input: UnsafePointer<AudioStreamBasicDescription>?, _ output: UnsafePointer<AudioStreamBasicDescription>?, _ converter: UnsafeMutablePointer<AudioConverterRef?>?) -> OSStatus {
    status {
        guard let converter else { throw AudioError.parameter }
        converter.pointee = nil
        converter.pointee = reference(try ConverterObject(from: StreamFormat(input), to: StreamFormat(output)))
    }
}
@_cdecl("AudioConverterNewSpecific")
public func newSpecificConverter(_ input: UnsafePointer<AudioStreamBasicDescription>?, _ output: UnsafePointer<AudioStreamBasicDescription>?, _ count: UInt32,
                                 _ classes: UnsafePointer<AudioClassDescription>?, _ converter: UnsafeMutablePointer<AudioConverterRef?>?) -> OSStatus {
    // There is one codec for each format, whichever are asked for.
    newConverter(input, output, converter)
}
@_cdecl("AudioConverterNewWithOptions")
public func newConverterWithOptions(_ input: UnsafePointer<AudioStreamBasicDescription>?, _ output: UnsafePointer<AudioStreamBasicDescription>?, _ options: UInt32,
                                    _ converter: UnsafeMutablePointer<AudioConverterRef?>?) -> OSStatus {
    newConverter(input, output, converter)
}
/// Nothing has to be loaded before the first converter is made.
@_cdecl("AudioConverterPrepare")
public func prepareConverters(_ flags: UInt32, _ reserved: UnsafeMutableRawPointer?, _ completion: (@convention(block) (OSStatus) -> Void)?) { completion?(noErr) }

@_cdecl("AudioConverterDispose") public func disposeConverter(_ converter: AudioConverterRef?) -> OSStatus { status { try dispose(converter, ConverterObject.self) } }
@_cdecl("AudioConverterReset") public func resetConverter(_ converter: AudioConverterRef?) -> OSStatus {
    status { try object(converter, ConverterObject.self).converter.reset() }
}

@_cdecl("AudioConverterGetPropertyInfo")
public func converterPropertyInfo(_ converter: AudioConverterRef?, _ property: UInt32, _ size: UnsafeMutablePointer<UInt32>?, _ isWritable: UnsafeMutablePointer<DarwinBoolean>?) -> OSStatus {
    status {
        let converter: ConverterObject = try object(converter)
        if ["cibs", "cobs"].contains(text(of: property)) {
            _ = try converter.calculate(property, 0)
            size?.pointee = 4
            isWritable?.pointee = false
            return
        }
        let found = try converter.value(property)
        size?.pointee = UInt32(found.value.size)
        isWritable?.pointee = DarwinBoolean(found.isSettable)
    }
}
@_cdecl("AudioConverterGetProperty")
public func converterProperty(_ converter: AudioConverterRef?, _ property: UInt32, _ size: UnsafeMutablePointer<UInt32>?, _ data: UnsafeMutableRawPointer?) -> OSStatus {
    status {
        let converter: ConverterObject = try object(converter)
        guard let size, let data else { throw AudioError.parameter }
        if ["cibs", "cobs"].contains(text(of: property)) {
            guard size.pointee >= 4 else { throw AudioError.badSize }
            return try PropertyValue.word(converter.calculate(property, data.loadUnaligned(as: UInt32.self))).give(size, data)
        }
        try converter.value(property).value.give(size, data)
    }
}
@_cdecl("AudioConverterSetProperty")
public func setConverterProperty(_ converter: AudioConverterRef?, _ property: UInt32, _ size: UInt32, _ data: UnsafeRawPointer?) -> OSStatus {
    status {
        guard data != nil else { throw AudioError.parameter }
        try object(converter, ConverterObject.self).set(property, bytes(data, size))
    }
}

@_cdecl("AudioConverterConvertBuffer")
public func convertBuffer(_ converter: AudioConverterRef?, _ inputSize: UInt32, _ input: UnsafeRawPointer?, _ outputSize: UnsafeMutablePointer<UInt32>?, _ output: UnsafeMutableRawPointer?) -> OSStatus {
    status {
        let converter: ConverterObject = try object(converter)
        // One block of memory can't have channels that are apart.
        guard let input, let output, let outputSize, converter.input.blocks == 1, converter.output.blocks == 1, converter.input.bytesPerFrame > 0 else { throw AudioError.parameter }
        var source = AudioBufferList(mNumberBuffers: 1, mBuffers: AudioBuffer(mNumberChannels: converter.input.channels, mDataByteSize: inputSize, mData: UnsafeMutableRawPointer(mutating: input)))
        var target = AudioBufferList(mNumberBuffers: 1, mBuffers: AudioBuffer(mNumberChannels: converter.output.channels, mDataByteSize: outputSize.pointee, mData: output))
        try withUnsafeMutablePointer(to: &source) { source in
            try withUnsafeMutablePointer(to: &target) { try converter.convert(frames: Int(inputSize / converter.input.bytesPerFrame), Buffers(source), Buffers($0)) }
        }
        outputSize.pointee = target.mBuffers.mDataByteSize
    }
}
@_cdecl("AudioConverterConvertComplexBuffer")
public func convertComplexBuffer(_ converter: AudioConverterRef?, _ frames: UInt32, _ input: UnsafePointer<AudioBufferList>?, _ output: UnsafeMutablePointer<AudioBufferList>?) -> OSStatus {
    status {
        guard let input, let output else { throw AudioError.parameter }
        try object(converter, ConverterObject.self).convert(frames: Int(frames), Buffers(input), Buffers(output))
    }
}

@_cdecl("AudioConverterFillComplexBuffer")
public func fillComplexBuffer(_ converter: AudioConverterRef?, _ procedure: AudioConverterComplexInputDataProc?, _ context: UnsafeMutableRawPointer?, _ count: UnsafeMutablePointer<UInt32>?,
                              _ output: UnsafeMutablePointer<AudioBufferList>?, _ descriptions: UnsafeMutablePointer<AudioStreamPacketDescription>?) -> OSStatus {
    status {
        guard let converter, let procedure else { throw AudioError.parameter }
        try object(converter, ConverterObject.self).fill(converter, procedure, context, count, output, descriptions)
    }
}
@_cdecl("AudioConverterFillComplexBufferRealtimeSafe")
public func fillComplexBufferRealtimeSafe(_ converter: AudioConverterRef?, _ procedure: AudioConverterComplexInputDataProc?, _ context: UnsafeMutableRawPointer?, _ count: UnsafeMutablePointer<UInt32>?,
                                          _ output: UnsafeMutablePointer<AudioBufferList>?, _ descriptions: UnsafeMutablePointer<AudioStreamPacketDescription>?) -> OSStatus {
    fillComplexBuffer(converter, procedure, context, count, output, descriptions)
}
/// The packets that are made here can each be decoded once those before them were, and none is a place to start from by itself but the first of a codec that has only such.
@_cdecl("AudioConverterFillComplexBufferWithPacketDependencies")
public func fillComplexBufferWithDependencies(_ converter: AudioConverterRef?, _ procedure: AudioConverterComplexInputDataProc?, _ context: UnsafeMutableRawPointer?, _ count: UnsafeMutablePointer<UInt32>?,
                                              _ output: UnsafeMutablePointer<AudioBufferList>?, _ descriptions: UnsafeMutablePointer<AudioStreamPacketDescription>?,
                                              _ dependencies: UnsafeMutablePointer<AudioStreamPacketDependencyDescription>?) -> OSStatus {
    let result = fillComplexBuffer(converter, procedure, context, count, output, descriptions)
    // Every packet of the formats that can be made here is independent of the others.
    for index in 0..<Int(count?.pointee ?? 0) { dependencies?[index] = AudioStreamPacketDependencyDescription(mIsIndependentlyDecodable: 1, mPreRollCount: 0, mFlags: 0, mReserved: 0) }
    return result
}

#if os(macOS) && !targetEnvironment(macCatalyst)
/// The older way, for one block of memory that has samples.
@_cdecl("AudioConverterFillBuffer")
public func fillBuffer(_ converter: AudioConverterRef?, _ procedure: AudioConverterInputDataProc?, _ context: UnsafeMutableRawPointer?, _ size: UnsafeMutablePointer<UInt32>?, _ output: UnsafeMutableRawPointer?) -> OSStatus {
    status {
        let object: ConverterObject = try object(converter)
        guard let converter, let procedure, let size, let output, object.output.blocks == 1, object.output.bytesPerFrame > 0 else { throw AudioError.parameter }
        /// What the newer function needs to call the older one.
        struct Older { let procedure: AudioConverterInputDataProc, context: UnsafeMutableRawPointer?, unit: UInt32 }
        guard object.input.bytesPerPacket > 0, object.input.blocks == 1 else { throw AudioError.parameter }
        var older = Older(procedure: procedure, context: context, unit: object.input.bytesPerPacket)
        var list = AudioBufferList(mNumberBuffers: 1, mBuffers: AudioBuffer(mNumberChannels: object.output.channels, mDataByteSize: size.pointee, mData: output))
        var frames = size.pointee / object.output.bytesPerFrame
        defer { size.pointee = list.mBuffers.mDataByteSize }
        try object.fill(converter, { converter, count, list, _, context in
            let older = context!.assumingMemoryBound(to: Older.self).pointee
            var size = count.pointee * older.unit, data = UnsafeMutableRawPointer(bitPattern: 1)!
            let result = older.procedure(converter, &size, &data, older.context)
            count.pointee = size / older.unit
            list.pointee.mBuffers.mDataByteSize = size
            list.pointee.mBuffers.mData = size > 0 ? data : nil
            return result
        }, &older, &frames, &list, nil)
    }
}
#endif
