// CMCalibrator.h in the 32-bit CommonPanels on Linux: the display
// calibrator's panel and the procedures a calibrator gives. There is no
// calibrator to show, so calibrating ends as if the user cancelled it, with
// no profile made and the result marked as not good.
#if !canImport(Darwin) && !_pointerBitWidth(_64)

/// userCanceledErr.
private let userCanceled: Int16 = -128
/// Where a CalibratorInfo's isGood is, after five fields of four bytes, and
/// the size a record has to say it is to hold it.
private let isGoodOffset = 20

/// A calibrator's event procedure: an event.
private typealias CalibrateEvent = @convention(c) (UnsafeMutableRawPointer?) -> Void
/// A calibrator's test of a display: its ID and a message to fill, and whether it can be calibrated.
private typealias CanCalibrate = @convention(c) (UInt32, UnsafeMutablePointer<UInt8>?) -> UInt8
/// A calibrator's own procedure: the record, and a result.
private typealias Calibrate = @convention(c) (UnsafeMutableRawPointer?) -> Int16

/// CMCalibrateDisplay: userCanceledErr, with the record's isGood cleared
/// and no profile location given back.
@c(CMCalibrateDisplay)
public func cmCalibrateDisplay(_ info: UnsafeMutableRawPointer?) -> Int16 {
    if let info, info.loadUnaligned(as: UInt32.self) > UInt32(isGoodOffset) {
        info.storeBytes(of: 0, toByteOffset: isGoodOffset, as: UInt8.self)
    }
    return userCanceled
}

/// NewCalibrateEventUPP: the procedure itself.
@c(NewCalibrateEventUPP)
public func newCalibrateEventUPP(_ userRoutine: UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer? { userRoutine }

/// NewCanCalibrateUPP: the procedure itself.
@c(NewCanCalibrateUPP)
public func newCanCalibrateUPP(_ userRoutine: UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer? { userRoutine }

/// NewCalibrateUPP: the procedure itself.
@c(NewCalibrateUPP)
public func newCalibrateUPP(_ userRoutine: UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer? { userRoutine }

/// DisposeCalibrateEventUPP: nothing to free.
@c(DisposeCalibrateEventUPP)
public func disposeCalibrateEventUPP(_ userUPP: UnsafeMutableRawPointer?) {}

/// DisposeCanCalibrateUPP: nothing to free.
@c(DisposeCanCalibrateUPP)
public func disposeCanCalibrateUPP(_ userUPP: UnsafeMutableRawPointer?) {}

/// DisposeCalibrateUPP: nothing to free.
@c(DisposeCalibrateUPP)
public func disposeCalibrateUPP(_ userUPP: UnsafeMutableRawPointer?) {}

/// InvokeCalibrateEventUPP: calls the procedure.
@c(InvokeCalibrateEventUPP)
public func invokeCalibrateEventUPP(_ event: UnsafeMutableRawPointer?, _ userUPP: UnsafeMutableRawPointer?) {
    userUPP.map { unsafeBitCast($0, to: CalibrateEvent.self)(event) }
}

/// InvokeCanCalibrateUPP: calls the procedure; false with none.
@c(InvokeCanCalibrateUPP)
public func invokeCanCalibrateUPP(_ displayID: UInt32, _ message: UnsafeMutablePointer<UInt8>?, _ userUPP: UnsafeMutableRawPointer?) -> UInt8 {
    userUPP.map { unsafeBitCast($0, to: CanCalibrate.self)(displayID, message) } ?? 0
}

/// InvokeCalibrateUPP: calls the procedure; paramErr with none.
@c(InvokeCalibrateUPP)
public func invokeCalibrateUPP(_ info: UnsafeMutableRawPointer?, _ userUPP: UnsafeMutableRawPointer?) -> Int16 {
    userUPP.map { unsafeBitCast($0, to: Calibrate.self)(info) } ?? -50
}
#endif
