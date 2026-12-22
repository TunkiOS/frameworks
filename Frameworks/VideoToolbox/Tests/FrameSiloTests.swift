import CoreMedia
import Foundation
import VideoToolbox

private func time(_ value: Int64) -> CMTime { CMTime(value: value, timescale: 30) }

private func sample(_ value: Int64) -> CMSampleBuffer {
    var block: CMBlockBuffer?, format: CMVideoFormatDescription?, made: CMSampleBuffer?
    CMBlockBufferCreateWithMemoryBlock(
        allocator: nil, memoryBlock: nil, blockLength: 4, blockAllocator: nil, customBlockSource: nil, offsetToData: 0, dataLength: 4,
        flags: kCMBlockBufferAssureMemoryNowFlag, blockBufferOut: &block)
    CMVideoFormatDescriptionCreate(
        allocator: nil, codecType: kCMVideoCodecType_H264, width: 64, height: 64, extensions: nil, formatDescriptionOut: &format)
    var timing = CMSampleTimingInfo(duration: time(1), presentationTimeStamp: time(value), decodeTimeStamp: .invalid), size = 4
    CMSampleBufferCreateReady(
        allocator: nil, dataBuffer: block, formatDescription: format, sampleCount: 1, sampleTimingEntryCount: 1, sampleTimingArray: &timing,
        sampleSizeEntryCount: 1, sampleSizeArray: &size, sampleBufferOut: &made)
    return made!
}

private func makeSilo(_ range: CMTimeRange) -> VTFrameSilo {
    var made: VTFrameSilo?
    precondition(VTFrameSiloCreate(allocator: nil, fileURL: nil, timeRange: range, options: nil, frameSiloOut: &made) == noErr)
    return made!
}

private func times(_ silo: VTFrameSilo, _ range: CMTimeRange) -> [Int64] {
    var times: [Int64] = []
    precondition(VTFrameSiloCallBlockForEachSampleBuffer(silo, in: range) {
        times.append($0.presentationTimeStamp.value)
        return noErr
    } == noErr)
    var count = 0
    precondition(VTFrameSiloCallFunctionForEachSampleBuffer(silo, in: range, refcon: &count, callback: { context, _ in
        context!.assumingMemoryBound(to: Int.self).pointee += 1
        return noErr
    }) == noErr)
    precondition(count == times.count)
    return times
}

private func progress(_ silo: VTFrameSilo) -> Float32 {
    var progress: Float32 = -1
    precondition(VTFrameSiloGetProgressOfCurrentPass(silo, progressOut: &progress) == noErr)
    return progress
}

private func checkPasses() {
    let whole = CMTimeRange(start: time(0), duration: time(100)), silo = makeSilo(whole)
    precondition(CFGetTypeID(silo) == VTFrameSiloGetTypeID())
    precondition(progress(silo) == 0)
    let statuses = ([0, 1, 1, 5, 3, 200] as [Int64]).map { VTFrameSiloAddSampleBuffer(silo, sampleBuffer: sample($0)) }
    precondition(statuses == [noErr, noErr, kVTParameterErr, noErr, kVTParameterErr, kVTFrameSiloInvalidTimeStampErr])
    precondition(abs(progress(silo) - 0.05) < 0.001)
    precondition(times(silo, whole) == [0, 1, 5] && times(silo, .invalid) == [0, 1, 5])
    precondition(VTFrameSiloCallBlockForEachSampleBuffer(silo, in: whole) { _ in -5 } == -5)
    func start(_ ranges: [CMTimeRange]) -> OSStatus {
        VTFrameSiloSetTimeRangesForNextPass(silo, timeRangeCount: ranges.count, timeRangeArray: ranges)
    }
    precondition(start([CMTimeRange(start: time(1), duration: time(2))]) == noErr)
    precondition(times(silo, whole) == [0, 5] && progress(silo) == 0)
    precondition(VTFrameSiloAddSampleBuffer(silo, sampleBuffer: sample(0)) == kVTFrameSiloInvalidTimeStampErr)
    precondition(VTFrameSiloAddSampleBuffer(silo, sampleBuffer: sample(2)) == noErr)
    precondition(progress(silo) == 0.5 && times(silo, whole) == [0, 2, 5])
    precondition(start([CMTimeRange(start: time(5), duration: time(2)), CMTimeRange(start: time(1), duration: time(2))]) == kVTFrameSiloInvalidTimeRangeErr)
    precondition(start([CMTimeRange(start: time(1), duration: time(3)), CMTimeRange(start: time(2), duration: time(2))]) == kVTFrameSiloInvalidTimeRangeErr)
    var value: Float32 = -1
    precondition(VTFrameSiloGetProgressOfCurrentPass(makeSilo(.invalid), progressOut: &value) == kVTFrameSiloInvalidTimeRangeErr && value == -1)
}

private func checkFiles() {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent("silo-\(UUID().uuidString)")
    let exists = { FileManager.default.fileExists(atPath: url.path) }
    let missing = URL(fileURLWithPath: "/no such directory/file") as CFURL
    var silo: VTFrameSilo?, storage: VTMultiPassStorage?
    precondition(VTFrameSiloCreate(allocator: nil, fileURL: missing, timeRange: .invalid, options: nil, frameSiloOut: &silo) == -17913)
    precondition(VTFrameSiloCreate(allocator: nil, fileURL: url as CFURL, timeRange: .invalid, options: nil, frameSiloOut: &silo) == noErr)
    precondition(exists())
    precondition(VTMultiPassStorageCreate(
        allocator: nil, fileURL: url as CFURL, timeRange: .invalid, options: nil, multiPassStorageOut: &storage) == kVTMultiPassStorageInvalidErr)
    silo = nil
    precondition(!exists())
    for keeps in [false, true] {
        let options = [kVTMultiPassStorageCreationOption_DoNotDelete as String: keeps] as CFDictionary
        precondition(VTMultiPassStorageCreate(
            allocator: nil, fileURL: url as CFURL, timeRange: .invalid, options: options, multiPassStorageOut: &storage) == noErr)
        precondition(exists())
        precondition(VTMultiPassStorageClose(storage!) == noErr)
        precondition(exists() == keeps)
    }
    try? FileManager.default.removeItem(at: url)
}

/// Keeps samples over two passes, and files as long as what they belong to.
func runFrameSiloTests() {
    checkPasses()
    checkFiles()
}
