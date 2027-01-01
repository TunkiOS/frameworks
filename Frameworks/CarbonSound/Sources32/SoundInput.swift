// Sound.h's Sound Input Manager in the 32-bit CarbonSound on Linux, for a
// machine with no sound input: no devices to list, none to open, and so no
// reference number that is one's. Each call answers with the result code the
// Sound Input Manager has for that.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import GraphiteSound

private let parameterError: Int16 = -50
/// siNoSoundInHardware.
private let noSoundInputHardware: Int16 = -220
/// siBadSoundInDevice.
private let badSoundInputDevice: Int16 = -221
/// siBadDeviceName.
private let badDeviceName: Int16 = -228
/// siBadRefNum.
private let badReferenceNumber: Int16 = -229

/// SPBVersion: the Sound Manager's version, as a NumVersion.
@c(SPBVersion)
public func spbVersion() -> UInt32 {
    let version = SoundMixer.version
    return UInt32(version.major) << 24 | UInt32(version.minorAndBugFix) << 16 | UInt32(version.stage) << 8 | UInt32(version.nonRelease)
}

// MARK: Devices

/// SPBGetIndexedDevice: siBadSoundInDevice for every index, which is how a list of devices ends: there are none.
@c(SPBGetIndexedDevice)
public func spbGetIndexedDevice(_ count: Int16, _ deviceName: UnsafeMutablePointer<UInt8>?,
                                _ deviceIconHandle: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int16 {
    badSoundInputDevice
}

/// SPBOpenDevice: siBadDeviceName for a device by name, and siNoSoundInHardware for the default one, which an
/// empty name asks for.
@c(SPBOpenDevice)
public func spbOpenDevice(_ deviceName: UnsafePointer<UInt8>?, _ permission: Int16, _ inRefNum: UnsafeMutablePointer<Int>?) -> Int16 {
    guard inRefNum != nil else { return parameterError }
    guard let deviceName, deviceName.pointee != 0 else { return noSoundInputHardware }
    return badDeviceName
}

/// SPBCloseDevice: siBadRefNum, since no device was opened.
@c(SPBCloseDevice)
public func spbCloseDevice(_ inRefNum: Int) -> Int16 { badReferenceNumber }

/// SPBSignInDevice: siBadSoundInDevice: there are no drivers here to register.
@c(SPBSignInDevice)
public func spbSignInDevice(_ deviceRefNum: Int16, _ deviceName: UnsafePointer<UInt8>?) -> Int16 { badSoundInputDevice }

/// SPBSignOutDevice: siBadSoundInDevice.
@c(SPBSignOutDevice)
public func spbSignOutDevice(_ deviceRefNum: Int16) -> Int16 { badSoundInputDevice }

// MARK: Recording

/// SPBRecord: siBadSoundInDevice, its parameter block left as it was.
@c(SPBRecord)
public func spbRecord(_ inParamPtr: UnsafeMutableRawPointer?, _ asynchFlag: UInt8) -> Int16 {
    inParamPtr == nil ? parameterError : badSoundInputDevice
}

/// SPBPauseRecording: siBadSoundInDevice.
@c(SPBPauseRecording)
public func spbPauseRecording(_ inRefNum: Int) -> Int16 { badSoundInputDevice }

/// SPBResumeRecording: siBadSoundInDevice.
@c(SPBResumeRecording)
public func spbResumeRecording(_ inRefNum: Int) -> Int16 { badSoundInputDevice }

/// SPBStopRecording: siBadSoundInDevice.
@c(SPBStopRecording)
public func spbStopRecording(_ inRefNum: Int) -> Int16 { badSoundInputDevice }

/// SPBGetRecordingStatus: siBadSoundInDevice, with nothing given.
@c(SPBGetRecordingStatus)
public func spbGetRecordingStatus(_ inRefNum: Int, _ recordingStatus: UnsafeMutablePointer<Int16>?, _ meterLevel: UnsafeMutablePointer<Int16>?,
                                  _ totalSamplesToRecord: UnsafeMutablePointer<UInt>?, _ numberOfSamplesRecorded: UnsafeMutablePointer<UInt>?,
                                  _ totalMsecsToRecord: UnsafeMutablePointer<UInt>?, _ numberOfMsecsRecorded: UnsafeMutablePointer<UInt>?) -> Int16 {
    badSoundInputDevice
}

// MARK: Devices' settings

/// SPBGetDeviceInfo: siBadSoundInDevice.
@c(SPBGetDeviceInfo)
public func spbGetDeviceInfo(_ inRefNum: Int, _ infoType: UInt32, _ infoData: UnsafeMutableRawPointer?) -> Int16 { badSoundInputDevice }

/// SPBSetDeviceInfo: siBadSoundInDevice.
@c(SPBSetDeviceInfo)
public func spbSetDeviceInfo(_ inRefNum: Int, _ infoType: UInt32, _ infoData: UnsafeMutableRawPointer?) -> Int16 { badSoundInputDevice }

/// SPBMillisecondsToBytes: siBadSoundInDevice, the value left as it was.
@c(SPBMillisecondsToBytes)
public func spbMillisecondsToBytes(_ inRefNum: Int, _ milliseconds: UnsafeMutablePointer<Int>?) -> Int16 { badSoundInputDevice }

/// SPBBytesToMilliseconds: siBadSoundInDevice, the value left as it was.
@c(SPBBytesToMilliseconds)
public func spbBytesToMilliseconds(_ inRefNum: Int, _ byteCount: UnsafeMutablePointer<Int>?) -> Int16 { badSoundInputDevice }

// MARK: Universal procedure pointers, each of which is its procedure

/// A recording's interrupt routine: the parameter block, the data, its peak amplitude and the sample size.
private typealias InterruptRoutine = @convention(c) (UnsafeMutableRawPointer?, UnsafeMutableRawPointer?, Int16, Int) -> Void
/// A recording's completion routine: the parameter block.
private typealias CompletionRoutine = @convention(c) (UnsafeMutableRawPointer?) -> Void

/// NewSIInterruptUPP: the procedure itself.
@c(NewSIInterruptUPP)
public func newSIInterruptUPP(_ userRoutine: UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer? { userRoutine }

/// NewSICompletionUPP: the procedure itself.
@c(NewSICompletionUPP)
public func newSICompletionUPP(_ userRoutine: UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer? { userRoutine }

/// DisposeSIInterruptUPP: nothing to free.
@c(DisposeSIInterruptUPP)
public func disposeSIInterruptUPP(_ userUPP: UnsafeMutableRawPointer?) {}

/// DisposeSICompletionUPP: nothing to free.
@c(DisposeSICompletionUPP)
public func disposeSICompletionUPP(_ userUPP: UnsafeMutableRawPointer?) {}

/// InvokeSIInterruptUPP: calls the procedure.
@c(InvokeSIInterruptUPP)
public func invokeSIInterruptUPP(_ inParamPtr: UnsafeMutableRawPointer?, _ dataBuffer: UnsafeMutableRawPointer?, _ peakAmplitude: Int16,
                                 _ sampleSize: Int, _ userUPP: UnsafeMutableRawPointer?) {
    userUPP.map { unsafeBitCast($0, to: InterruptRoutine.self)(inParamPtr, dataBuffer, peakAmplitude, sampleSize) }
}

/// InvokeSICompletionUPP: calls the procedure.
@c(InvokeSICompletionUPP)
public func invokeSICompletionUPP(_ inParamPtr: UnsafeMutableRawPointer?, _ userUPP: UnsafeMutableRawPointer?) {
    userUPP.map { unsafeBitCast($0, to: CompletionRoutine.self)(inParamPtr) }
}
#endif
