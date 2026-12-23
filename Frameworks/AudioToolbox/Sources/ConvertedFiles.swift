import AudioToolboxPrivate
import Foundation

/// What an `ExtAudioFileRef` stands for: a file, with a converter to or from what a program wants.
private final class ConvertedObject {
    private let reference: AudioFileID, isOwned: Bool, file: ConvertedFile
    private var clientLayout: ChannelLayout?, manufacturer: UInt32 = 0, bufferSize: UInt32 = 65536, converter: ConverterObject?

    init(_ reference: AudioFileID, isWriting: Bool, isOwned: Bool) throws {
        (self.reference, self.isOwned) = (reference, isOwned)
        file = try object(reference, FileObject.self).use {
            guard $0.isWritable || !isWriting else { throw AudioError(kAudioFilePermissionsError) }
            return ConvertedFile($0, isWriting: isWriting)
        }
        // The file stays for as long as this one does, whatever the program does with its own reference.
        if !isOwned { _ = Unmanaged<FileObject>.fromOpaque(UnsafeRawPointer(reference)).retain() }
    }
    /// Uses the file while nobody else does.
    private func use<Result>(_ body: (ConvertedFile) throws -> Result) throws -> Result { try object(reference, FileObject.self).use { _ in try body(file) } }

    func dispose() throws {
        let result = Result { try use { try $0.finish() } }
        if isOwned { try check(closeFile(reference)) } else { try AudioToolbox.dispose(reference, FileObject.self) }
        try result.get()
    }

    func read(_ count: Size, _ out: UnsafeMutablePointer<AudioBufferList>) throws {
        let buffers = Buffers(out)
        try use { file in
            let format = file.client ?? (file.file.format.hasPlainSamples ? file.file.format : nil), room = format.map { buffers.frames(of: $0) } ?? .max
            guard buffers.count >= format?.blocks ?? 1 else { throw AudioError.parameter }
            let made = try file.read(min(Int(count.pointee), room), bytes: Int(buffers[0].mDataByteSize))
            switch made {
            case .samples(let samples): if let format { buffers.write(samples, format) }
            case .packets(let packets): buffers.write(packets, nil)
            }
            count.pointee = UInt32(made.count)
        }
    }
    func write(_ frames: Int, _ data: UnsafePointer<AudioBufferList>) throws {
        let buffers = Buffers(data)
        try use { file in
            guard let client = file.client else { return try file.write(raw: bytes(buffers[0].mData, buffers[0].mDataByteSize)) }
            guard let samples = buffers.samples(client, frames: frames), samples.first?.count == frames else { throw AudioError.parameter }
            if frames > 0 { try file.write(samples) }
        }
    }
    func seek(_ frame: Int64) throws { try use { try $0.seek(to: frame) } }
    var position: Int64 { get throws { try use { $0.position } } }

    func value(_ property: UInt32) throws -> (value: PropertyValue, isSettable: Bool) {
        try use { file in
            let format = file.file.format
            let largest = file.file.largestPacket > 0 || format.hasPlainSamples ? file.file.largestPacket : UInt32(file.converter?.maximumPacketSize(format) ?? 0)
            let none = [UInt8](repeating: 0, count: 12)
            switch text(of: property) {
            case "ffmt": return (.bytes(raw(format.description)), false)
            case "fclo": return (.bytes((file.file.layout ?? (format.hasPlainSamples || file.isWriting ? nil : ChannelLayout.usual(channels: Int(format.channels))))?.bytes(isShort: true) ?? none), true)
            case "cfmt": return (.bytes(raw((file.client ?? StreamFormat(0, 0, channels: 0)).description)), true)
            case "cclo": return (.bytes(clientLayout?.bytes(isShort: true) ?? none), true)
            case "cman": return (.word(manufacturer), true)
            case "acnv":
                // A converter that has nothing to change isn't there to be had.
                guard let converter, file.client != format else { return (.bytes(raw(OpaquePointer?.none)), false) }
                return (.bytes(raw(OpaquePointer(Unmanaged.passUnretained(converter).toOpaque()))), false)
            case "afil": return (.bytes(raw(reference)), false)
            case "fmps": return (.word(largest), false)
            case "cmps": return (.word(file.client?.bytesPerFrame ?? largest), false)
            case "#frm": return (.bytes(raw(file.isWriting && !format.hasPlainSamples ? file.position : file.file.frameCount)), format.isPCM)
            case "accf":
                guard converter != nil else { throw AudioError.parameter }
                return (.bytes(raw(OpaquePointer?.none)), true)
            case "iobs": return (.word(bufferSize), true)
            case "iobf": return (.bytes(raw(OpaquePointer?.none)), true)
            case "xpti":
                guard let table = file.file.packetTable else { throw AudioError(kAudioFileUnsupportedPropertyError) }
                return (.bytes(raw(AudioFilePacketTableInfo(mNumberValidFrames: table.valid, mPrimingFrames: table.priming, mRemainderFrames: table.remainder))), true)
            default: throw AudioError(kExtAudioFileError_InvalidProperty)
            }
        }
    }
    func set(_ property: UInt32, _ bytes: [UInt8]) throws {
        let size = AudioError(kExtAudioFileError_InvalidPropertySize)
        try use { file in
            switch text(of: property) {
            case "cfmt":
                try file.setClient(StreamFormat(try plain(bytes, or: size) as AudioStreamBasicDescription))
                converter = file.converter.map(ConverterObject.init)
                try match(file)
            case "fclo":
                try file.file.set(layout: ChannelLayout(bytes, or: size))
                try match(file)
            case "cclo":
                clientLayout = try ChannelLayout(bytes, or: size)
                try match(file)
            case "cman": manufacturer = try plain(bytes, or: size)
            // The converter does at once what is asked of it, so that there is nothing to take over.
            case "accf": break
            case "iobs": bufferSize = try plain(bytes, or: size)
            case "iobf": break
            case "xpti":
                let table: AudioFilePacketTableInfo = try plain(bytes, or: size)
                guard file.isWriting else { throw AudioError(kExtAudioFileError_InvalidOperationOrder) }
                try file.file.set(primingFrames: Int(table.mPrimingFrames), remainderFrames: Int(table.mRemainderFrames))
            default: throw AudioError(kExtAudioFileError_InvalidProperty)
            }
        }
    }
    /// Puts the channels where the other side has them, if both sides say where they are.
    private func match(_ file: ConvertedFile) throws {
        guard let converter, let clientLayout, let layout = file.file.layout else { return }
        try converter.set(code("icl "), (file.isWriting ? clientLayout : layout).bytes())
        try converter.set(code("ocl "), (file.isWriting ? layout : clientLayout).bytes())
    }
}

/// Makes a converted file of one that was just opened. If that can't be done, the file is closed again.
private func give(_ file: UnsafeMutablePointer<ExtAudioFileRef?>?, isWriting: Bool, _ open: (UnsafeMutablePointer<AudioFileID?>) -> OSStatus) throws {
    guard let file else { throw AudioError.parameter }
    var opened: AudioFileID?
    file.pointee = nil
    try check(open(&opened))
    file.pointee = reference(try ConvertedObject(opened!, isWriting: isWriting, isOwned: true))
}
@_cdecl("ExtAudioFileOpenURL")
public func openConvertedFile(_ url: CFURL?, _ file: UnsafeMutablePointer<ExtAudioFileRef?>?) -> OSStatus { status { try give(file, isWriting: false) { openFile(url, 1, 0, $0) } } }
@_cdecl("ExtAudioFileCreateWithURL")
public func createConvertedFile(_ url: CFURL?, _ type: AudioFileTypeID, _ format: UnsafePointer<AudioStreamBasicDescription>?, _ layout: UnsafePointer<AudioChannelLayout>?, _ flags: UInt32,
                                _ file: UnsafeMutablePointer<ExtAudioFileRef?>?) -> OSStatus {
    status {
        try give(file, isWriting: true) { createFile(url, type, format, flags, $0) }
        if let layout { try object(file?.pointee, ConvertedObject.self).set(code("fclo"), ChannelLayout(layout).bytes()) }
    }
}
@_cdecl("ExtAudioFileWrapAudioFileID")
public func wrapFile(_ opened: AudioFileID?, _ isWriting: Bool, _ file: UnsafeMutablePointer<ExtAudioFileRef?>?) -> OSStatus {
    status {
        guard let opened, let file else { throw AudioError.parameter }
        file.pointee = nil
        file.pointee = reference(try ConvertedObject(opened, isWriting: isWriting, isOwned: false))
    }
}
@_cdecl("ExtAudioFileDispose") public func disposeConvertedFile(_ file: ExtAudioFileRef?) -> OSStatus {
    status {
        let result = Result { try object(file, ConvertedObject.self).dispose() }
        try dispose(file, ConvertedObject.self)
        try result.get()
    }
}

@_cdecl("ExtAudioFileRead")
public func readConvertedFile(_ file: ExtAudioFileRef?, _ count: UnsafeMutablePointer<UInt32>?, _ out: UnsafeMutablePointer<AudioBufferList>?) -> OSStatus {
    status {
        guard let count, let out else { throw AudioError.parameter }
        try object(file, ConvertedObject.self).read(count, out)
    }
}
@_cdecl("ExtAudioFileWrite")
public func writeConvertedFile(_ file: ExtAudioFileRef?, _ frames: UInt32, _ data: UnsafePointer<AudioBufferList>?) -> OSStatus {
    status {
        guard let data else { throw AudioError.parameter }
        try object(file, ConvertedObject.self).write(Int(frames), data)
    }
}
/// The samples are written at once. The first call, without any, only says that others will come.
@_cdecl("ExtAudioFileWriteAsync")
public func writeConvertedFileLater(_ file: ExtAudioFileRef?, _ frames: UInt32, _ data: UnsafePointer<AudioBufferList>?) -> OSStatus {
    data == nil && frames == 0 ? status { _ = try object(file, ConvertedObject.self) } : writeConvertedFile(file, frames, data)
}
@_cdecl("ExtAudioFileSeek") public func seekConvertedFile(_ file: ExtAudioFileRef?, _ frame: Int64) -> OSStatus { status { try object(file, ConvertedObject.self).seek(frame) } }
@_cdecl("ExtAudioFileTell")
public func tellConvertedFile(_ file: ExtAudioFileRef?, _ frame: UnsafeMutablePointer<Int64>?) -> OSStatus {
    status {
        guard let frame else { throw AudioError.parameter }
        frame.pointee = try object(file, ConvertedObject.self).position
    }
}

@_cdecl("ExtAudioFileGetPropertyInfo")
public func convertedFilePropertyInfo(_ file: ExtAudioFileRef?, _ property: UInt32, _ size: UnsafeMutablePointer<UInt32>?, _ isWritable: UnsafeMutablePointer<DarwinBoolean>?) -> OSStatus {
    status {
        let found = try object(file, ConvertedObject.self).value(property)
        size?.pointee = UInt32(found.value.size)
        isWritable?.pointee = DarwinBoolean(found.isSettable)
    }
}
@_cdecl("ExtAudioFileGetProperty")
public func convertedFileProperty(_ file: ExtAudioFileRef?, _ property: UInt32, _ size: UnsafeMutablePointer<UInt32>?, _ data: UnsafeMutableRawPointer?) -> OSStatus {
    status { try object(file, ConvertedObject.self).value(property).value.give(size, data, error: AudioError(kExtAudioFileError_InvalidPropertySize)) }
}
@_cdecl("ExtAudioFileSetProperty")
public func setConvertedFileProperty(_ file: ExtAudioFileRef?, _ property: UInt32, _ size: UInt32, _ data: UnsafeRawPointer?) -> OSStatus {
    status {
        guard data != nil else { throw AudioError.parameter }
        try object(file, ConvertedObject.self).set(property, bytes(data, size))
    }
}
