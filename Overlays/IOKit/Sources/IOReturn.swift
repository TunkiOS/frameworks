// IOKit's error codes. The header builds them with iokit_common_err(), a
// macro Swift doesn't import, so the overlay gives each one as a variable.

/// `iokit_common_err(code)`: the IOKit system (0x38) and its common
/// subsystem (0) over the code.
private func iokitCommonError(_ code: UInt32) -> IOReturn {
    IOReturn(bitPattern: (0x38 << 26) | (0 << 14) | code)
}

/// IOKit status for the "error" condition (common-subsystem code 0x2bc).
public var kIOReturnError: IOReturn { iokitCommonError(0x2bc) }
/// IOKit status for the "no memory" condition (common-subsystem code 0x2bd).
public var kIOReturnNoMemory: IOReturn { iokitCommonError(0x2bd) }
/// IOKit status for the "no resources" condition (common-subsystem code 0x2be).
public var kIOReturnNoResources: IOReturn { iokitCommonError(0x2be) }
/// IOKit status for the "ipcerror" condition (common-subsystem code 0x2bf).
public var kIOReturnIPCError: IOReturn { iokitCommonError(0x2bf) }
/// IOKit status for the "no device" condition (common-subsystem code 0x2c0).
public var kIOReturnNoDevice: IOReturn { iokitCommonError(0x2c0) }
/// IOKit status for the "not privileged" condition (common-subsystem code 0x2c1).
public var kIOReturnNotPrivileged: IOReturn { iokitCommonError(0x2c1) }
/// IOKit status for the "bad argument" condition (common-subsystem code 0x2c2).
public var kIOReturnBadArgument: IOReturn { iokitCommonError(0x2c2) }
/// IOKit status for the "locked read" condition (common-subsystem code 0x2c3).
public var kIOReturnLockedRead: IOReturn { iokitCommonError(0x2c3) }
/// IOKit status for the "locked write" condition (common-subsystem code 0x2c4).
public var kIOReturnLockedWrite: IOReturn { iokitCommonError(0x2c4) }
/// IOKit status for the "exclusive access" condition (common-subsystem code 0x2c5).
public var kIOReturnExclusiveAccess: IOReturn { iokitCommonError(0x2c5) }
/// IOKit status for the "bad message id" condition (common-subsystem code 0x2c6).
public var kIOReturnBadMessageID: IOReturn { iokitCommonError(0x2c6) }
/// IOKit status for the "unsupported" condition (common-subsystem code 0x2c7).
public var kIOReturnUnsupported: IOReturn { iokitCommonError(0x2c7) }
/// IOKit status for the "vmerror" condition (common-subsystem code 0x2c8).
public var kIOReturnVMError: IOReturn { iokitCommonError(0x2c8) }
/// IOKit status for the "internal error" condition (common-subsystem code 0x2c9).
public var kIOReturnInternalError: IOReturn { iokitCommonError(0x2c9) }
/// IOKit status for the "ioerror" condition (common-subsystem code 0x2ca).
public var kIOReturnIOError: IOReturn { iokitCommonError(0x2ca) }
/// IOKit status for the "cannot lock" condition (common-subsystem code 0x2cc).
public var kIOReturnCannotLock: IOReturn { iokitCommonError(0x2cc) }
/// IOKit status for the "not open" condition (common-subsystem code 0x2cd).
public var kIOReturnNotOpen: IOReturn { iokitCommonError(0x2cd) }
/// IOKit status for the "not readable" condition (common-subsystem code 0x2ce).
public var kIOReturnNotReadable: IOReturn { iokitCommonError(0x2ce) }
/// IOKit status for the "not writable" condition (common-subsystem code 0x2cf).
public var kIOReturnNotWritable: IOReturn { iokitCommonError(0x2cf) }
/// IOKit status for the "not aligned" condition (common-subsystem code 0x2d0).
public var kIOReturnNotAligned: IOReturn { iokitCommonError(0x2d0) }
/// IOKit status for the "bad media" condition (common-subsystem code 0x2d1).
public var kIOReturnBadMedia: IOReturn { iokitCommonError(0x2d1) }
/// IOKit status for the "still open" condition (common-subsystem code 0x2d2).
public var kIOReturnStillOpen: IOReturn { iokitCommonError(0x2d2) }
/// IOKit status for the "rlderror" condition (common-subsystem code 0x2d3).
public var kIOReturnRLDError: IOReturn { iokitCommonError(0x2d3) }
/// IOKit status for the "dmaerror" condition (common-subsystem code 0x2d4).
public var kIOReturnDMAError: IOReturn { iokitCommonError(0x2d4) }
/// IOKit status for the "busy" condition (common-subsystem code 0x2d5).
public var kIOReturnBusy: IOReturn { iokitCommonError(0x2d5) }
/// IOKit status for the "timeout" condition (common-subsystem code 0x2d6).
public var kIOReturnTimeout: IOReturn { iokitCommonError(0x2d6) }
/// IOKit status for the "offline" condition (common-subsystem code 0x2d7).
public var kIOReturnOffline: IOReturn { iokitCommonError(0x2d7) }
/// IOKit status for the "not ready" condition (common-subsystem code 0x2d8).
public var kIOReturnNotReady: IOReturn { iokitCommonError(0x2d8) }
/// IOKit status for the "not attached" condition (common-subsystem code 0x2d9).
public var kIOReturnNotAttached: IOReturn { iokitCommonError(0x2d9) }
/// IOKit status for the "no channels" condition (common-subsystem code 0x2da).
public var kIOReturnNoChannels: IOReturn { iokitCommonError(0x2da) }
/// IOKit status for the "no space" condition (common-subsystem code 0x2db).
public var kIOReturnNoSpace: IOReturn { iokitCommonError(0x2db) }
/// IOKit status for the "port exists" condition (common-subsystem code 0x2dd).
public var kIOReturnPortExists: IOReturn { iokitCommonError(0x2dd) }
/// IOKit status for the "cannot wire" condition (common-subsystem code 0x2de).
public var kIOReturnCannotWire: IOReturn { iokitCommonError(0x2de) }
/// IOKit status for the "no interrupt" condition (common-subsystem code 0x2df).
public var kIOReturnNoInterrupt: IOReturn { iokitCommonError(0x2df) }
/// IOKit status for the "no frames" condition (common-subsystem code 0x2e0).
public var kIOReturnNoFrames: IOReturn { iokitCommonError(0x2e0) }
/// IOKit status for the "message too large" condition (common-subsystem code 0x2e1).
public var kIOReturnMessageTooLarge: IOReturn { iokitCommonError(0x2e1) }
/// IOKit status for the "not permitted" condition (common-subsystem code 0x2e2).
public var kIOReturnNotPermitted: IOReturn { iokitCommonError(0x2e2) }
/// IOKit status for the "no power" condition (common-subsystem code 0x2e3).
public var kIOReturnNoPower: IOReturn { iokitCommonError(0x2e3) }
/// IOKit status for the "no media" condition (common-subsystem code 0x2e4).
public var kIOReturnNoMedia: IOReturn { iokitCommonError(0x2e4) }
/// IOKit status for the "unformatted media" condition (common-subsystem code 0x2e5).
public var kIOReturnUnformattedMedia: IOReturn { iokitCommonError(0x2e5) }
/// IOKit status for the "unsupported mode" condition (common-subsystem code 0x2e6).
public var kIOReturnUnsupportedMode: IOReturn { iokitCommonError(0x2e6) }
/// IOKit status for the "underrun" condition (common-subsystem code 0x2e7).
public var kIOReturnUnderrun: IOReturn { iokitCommonError(0x2e7) }
/// IOKit status for the "overrun" condition (common-subsystem code 0x2e8).
public var kIOReturnOverrun: IOReturn { iokitCommonError(0x2e8) }
/// IOKit status for the "device error" condition (common-subsystem code 0x2e9).
public var kIOReturnDeviceError: IOReturn { iokitCommonError(0x2e9) }
/// IOKit status for the "no completion" condition (common-subsystem code 0x2ea).
public var kIOReturnNoCompletion: IOReturn { iokitCommonError(0x2ea) }
/// IOKit status for the "aborted" condition (common-subsystem code 0x2eb).
public var kIOReturnAborted: IOReturn { iokitCommonError(0x2eb) }
/// IOKit status for the "no bandwidth" condition (common-subsystem code 0x2ec).
public var kIOReturnNoBandwidth: IOReturn { iokitCommonError(0x2ec) }
/// IOKit status for the "not responding" condition (common-subsystem code 0x2ed).
public var kIOReturnNotResponding: IOReturn { iokitCommonError(0x2ed) }
/// IOKit status for the "iso too old" condition (common-subsystem code 0x2ee).
public var kIOReturnIsoTooOld: IOReturn { iokitCommonError(0x2ee) }
/// IOKit status for the "iso too new" condition (common-subsystem code 0x2ef).
public var kIOReturnIsoTooNew: IOReturn { iokitCommonError(0x2ef) }
/// IOKit status for the "not found" condition (common-subsystem code 0x2f0).
public var kIOReturnNotFound: IOReturn { iokitCommonError(0x2f0) }
/// IOKit status for the "invalid" condition (common-subsystem code 0x1).
public var kIOReturnInvalid: IOReturn { iokitCommonError(0x1) }
