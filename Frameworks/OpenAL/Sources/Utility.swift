import Foundation
import OpenALPrivate

// The functions of alut.h.

/// Opens the usual device and makes a context on it current.
@_cdecl("alutInit") public func startUtility(_ count: UnsafeMutablePointer<Int32>?, _ arguments: UnsafeMutableRawPointer?) {
    guard let device = openDevice(nil), let context = createContext(device, nil) else { return }
    _ = setCurrent(context)
}

/// Closes the current context and its device.
@_cdecl("alutExit") public func endUtility() {
    guard let context = getCurrent() else { return }
    let device = getDevice(context)
    _ = setCurrent(nil)
    destroyContext(context)
    _ = closeDevice(device)
}

/// Gives the sound of a WAVE file's bytes, in memory that alutUnloadWAV frees.
///
/// QUIRK: when there is no sound to give, nothing is written. Observed on macOS 27.0 with alutLoadWAVFile and a missing
/// file; pinned by TestWaveFile in Tests/main.m.
private func give(
    _ bytes: UnsafeRawBufferPointer?, _ format: UnsafeMutablePointer<Int32>?, _ data: UnsafeMutablePointer<UnsafeMutableRawPointer?>?,
    _ size: UnsafeMutablePointer<Int32>?, _ rate: UnsafeMutablePointer<Int32>?
) {
    guard let bytes, let file = WaveFile(bytes), let data, let copy = malloc(max(file.samples.count, 1)) else { return }
    copy.copyMemory(from: bytes.baseAddress! + file.samples.lowerBound, byteCount: file.samples.count)
    data.pointee = copy
    format?.pointee = file.format
    size?.pointee = Int32(clamping: file.samples.count)
    rate?.pointee = file.rate
}

/// Reads the sound of a WAVE file.
@_cdecl("alutLoadWAVFile")
public func loadWave(
    file: UnsafePointer<CChar>?, _ format: UnsafeMutablePointer<Int32>?, _ data: UnsafeMutablePointer<UnsafeMutableRawPointer?>?,
    _ size: UnsafeMutablePointer<Int32>?, _ rate: UnsafeMutablePointer<Int32>?
) {
    let bytes = file.flatMap { try? Data(contentsOf: URL(fileURLWithPath: String(cString: $0))) } ?? Data()
    bytes.withUnsafeBytes { give($0, format, data, size, rate) }
}

/// Reads the sound of a WAVE file in memory, which is as long as it says it is.
@_cdecl("alutLoadWAVMemory")
public func loadWave(
    memory: UnsafeRawPointer?, _ format: UnsafeMutablePointer<Int32>?, _ data: UnsafeMutablePointer<UnsafeMutableRawPointer?>?,
    _ size: UnsafeMutablePointer<Int32>?, _ rate: UnsafeMutablePointer<Int32>?
) {
    let bytes = memory.flatMap { memory -> UnsafeRawBufferPointer? in
        guard memcmp(memory, "RIFF", 4) == 0 else { return nil }
        return UnsafeRawBufferPointer(start: memory, count: Int(UInt32(littleEndian: memory.loadUnaligned(fromByteOffset: 4, as: UInt32.self))) + 8)
    }
    give(bytes, format, data, size, rate)
}

/// Frees sound that one of the functions above gave.
@_cdecl("alutUnloadWAV") public func unloadWave(_ format: Int32, _ data: UnsafeMutableRawPointer?, _ size: Int32, _ rate: Int32) { free(data) }
