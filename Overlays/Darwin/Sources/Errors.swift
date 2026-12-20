import _DarwinFoundation1._errno

// The error codes of the C library and of Mach as Swift enumerations,
// and errno. Each case's raw value is the C constant's.

/// An errno value: the codes of <sys/errno.h>.
@objc public enum POSIXErrorCode: Int32, Sendable {
    /// The `EPERM` error code (1).
    case EPERM = 1
    /// The `ENOENT` error code (2).
    case ENOENT = 2
    /// The `ESRCH` error code (3).
    case ESRCH = 3
    /// The `EINTR` error code (4).
    case EINTR = 4
    /// The `EIO` error code (5).
    case EIO = 5
    /// The `ENXIO` error code (6).
    case ENXIO = 6
    /// The `E2BIG` error code (7).
    case E2BIG = 7
    /// The `ENOEXEC` error code (8).
    case ENOEXEC = 8
    /// The `EBADF` error code (9).
    case EBADF = 9
    /// The `ECHILD` error code (10).
    case ECHILD = 10
    /// The `EDEADLK` error code (11).
    case EDEADLK = 11
    /// The `ENOMEM` error code (12).
    case ENOMEM = 12
    /// The `EACCES` error code (13).
    case EACCES = 13
    /// The `EFAULT` error code (14).
    case EFAULT = 14
    /// The `ENOTBLK` error code (15).
    case ENOTBLK = 15
    /// The `EBUSY` error code (16).
    case EBUSY = 16
    /// The `EEXIST` error code (17).
    case EEXIST = 17
    /// The `EXDEV` error code (18).
    case EXDEV = 18
    /// The `ENODEV` error code (19).
    case ENODEV = 19
    /// The `ENOTDIR` error code (20).
    case ENOTDIR = 20
    /// The `EISDIR` error code (21).
    case EISDIR = 21
    /// The `EINVAL` error code (22).
    case EINVAL = 22
    /// The `ENFILE` error code (23).
    case ENFILE = 23
    /// The `EMFILE` error code (24).
    case EMFILE = 24
    /// The `ENOTTY` error code (25).
    case ENOTTY = 25
    /// The `ETXTBSY` error code (26).
    case ETXTBSY = 26
    /// The `EFBIG` error code (27).
    case EFBIG = 27
    /// The `ENOSPC` error code (28).
    case ENOSPC = 28
    /// The `ESPIPE` error code (29).
    case ESPIPE = 29
    /// The `EROFS` error code (30).
    case EROFS = 30
    /// The `EMLINK` error code (31).
    case EMLINK = 31
    /// The `EPIPE` error code (32).
    case EPIPE = 32
    /// The `EDOM` error code (33).
    case EDOM = 33
    /// The `ERANGE` error code (34).
    case ERANGE = 34
    /// The `EAGAIN` error code (35).
    case EAGAIN = 35
    /// The `EINPROGRESS` error code (36).
    case EINPROGRESS = 36
    /// The `EALREADY` error code (37).
    case EALREADY = 37
    /// The `ENOTSOCK` error code (38).
    case ENOTSOCK = 38
    /// The `EDESTADDRREQ` error code (39).
    case EDESTADDRREQ = 39
    /// The `EMSGSIZE` error code (40).
    case EMSGSIZE = 40
    /// The `EPROTOTYPE` error code (41).
    case EPROTOTYPE = 41
    /// The `ENOPROTOOPT` error code (42).
    case ENOPROTOOPT = 42
    /// The `EPROTONOSUPPORT` error code (43).
    case EPROTONOSUPPORT = 43
    /// The `ESOCKTNOSUPPORT` error code (44).
    case ESOCKTNOSUPPORT = 44
    /// The `ENOTSUP` error code (45).
    case ENOTSUP = 45
    /// The `EPFNOSUPPORT` error code (46).
    case EPFNOSUPPORT = 46
    /// The `EAFNOSUPPORT` error code (47).
    case EAFNOSUPPORT = 47
    /// The `EADDRINUSE` error code (48).
    case EADDRINUSE = 48
    /// The `EADDRNOTAVAIL` error code (49).
    case EADDRNOTAVAIL = 49
    /// The `ENETDOWN` error code (50).
    case ENETDOWN = 50
    /// The `ENETUNREACH` error code (51).
    case ENETUNREACH = 51
    /// The `ENETRESET` error code (52).
    case ENETRESET = 52
    /// The `ECONNABORTED` error code (53).
    case ECONNABORTED = 53
    /// The `ECONNRESET` error code (54).
    case ECONNRESET = 54
    /// The `ENOBUFS` error code (55).
    case ENOBUFS = 55
    /// The `EISCONN` error code (56).
    case EISCONN = 56
    /// The `ENOTCONN` error code (57).
    case ENOTCONN = 57
    /// The `ESHUTDOWN` error code (58).
    case ESHUTDOWN = 58
    /// The `ETOOMANYREFS` error code (59).
    case ETOOMANYREFS = 59
    /// The `ETIMEDOUT` error code (60).
    case ETIMEDOUT = 60
    /// The `ECONNREFUSED` error code (61).
    case ECONNREFUSED = 61
    /// The `ELOOP` error code (62).
    case ELOOP = 62
    /// The `ENAMETOOLONG` error code (63).
    case ENAMETOOLONG = 63
    /// The `EHOSTDOWN` error code (64).
    case EHOSTDOWN = 64
    /// The `EHOSTUNREACH` error code (65).
    case EHOSTUNREACH = 65
    /// The `ENOTEMPTY` error code (66).
    case ENOTEMPTY = 66
    /// The `EPROCLIM` error code (67).
    case EPROCLIM = 67
    /// The `EUSERS` error code (68).
    case EUSERS = 68
    /// The `EDQUOT` error code (69).
    case EDQUOT = 69
    /// The `ESTALE` error code (70).
    case ESTALE = 70
    /// The `EREMOTE` error code (71).
    case EREMOTE = 71
    /// The `EBADRPC` error code (72).
    case EBADRPC = 72
    /// The `ERPCMISMATCH` error code (73).
    case ERPCMISMATCH = 73
    /// The `EPROGUNAVAIL` error code (74).
    case EPROGUNAVAIL = 74
    /// The `EPROGMISMATCH` error code (75).
    case EPROGMISMATCH = 75
    /// The `EPROCUNAVAIL` error code (76).
    case EPROCUNAVAIL = 76
    /// The `ENOLCK` error code (77).
    case ENOLCK = 77
    /// The `ENOSYS` error code (78).
    case ENOSYS = 78
    /// The `EFTYPE` error code (79).
    case EFTYPE = 79
    /// The `EAUTH` error code (80).
    case EAUTH = 80
    /// The `ENEEDAUTH` error code (81).
    case ENEEDAUTH = 81
    /// The `EPWROFF` error code (82).
    case EPWROFF = 82
    /// The `EDEVERR` error code (83).
    case EDEVERR = 83
    /// The `EOVERFLOW` error code (84).
    case EOVERFLOW = 84
    /// The `EBADEXEC` error code (85).
    case EBADEXEC = 85
    /// The `EBADARCH` error code (86).
    case EBADARCH = 86
    /// The `ESHLIBVERS` error code (87).
    case ESHLIBVERS = 87
    /// The `EBADMACHO` error code (88).
    case EBADMACHO = 88
    /// The `ECANCELED` error code (89).
    case ECANCELED = 89
    /// The `EIDRM` error code (90).
    case EIDRM = 90
    /// The `ENOMSG` error code (91).
    case ENOMSG = 91
    /// The `EILSEQ` error code (92).
    case EILSEQ = 92
    /// The `ENOATTR` error code (93).
    case ENOATTR = 93
    /// The `EBADMSG` error code (94).
    case EBADMSG = 94
    /// The `EMULTIHOP` error code (95).
    case EMULTIHOP = 95
    /// The `ENODATA` error code (96).
    case ENODATA = 96
    /// The `ENOLINK` error code (97).
    case ENOLINK = 97
    /// The `ENOSR` error code (98).
    case ENOSR = 98
    /// The `ENOSTR` error code (99).
    case ENOSTR = 99
    /// The `EPROTO` error code (100).
    case EPROTO = 100
    /// The `ETIME` error code (101).
    case ETIME = 101
    /// The `_EOPNOTSUPP_UNIX2003` error code (102).
    case _EOPNOTSUPP_UNIX2003 = 102
    /// The `ENOPOLICY` error code (103).
    case ENOPOLICY = 103
    /// The `ENOTRECOVERABLE` error code (104).
    case ENOTRECOVERABLE = 104
    /// The `EOWNERDEAD` error code (105).
    case EOWNERDEAD = 105
    /// The `EQFULL` error code (106).
    case EQFULL = 106
    /// The `ENOTCAPABLE` error code (107).
    case ENOTCAPABLE = 107

    /// EWOULDBLOCK, which is EAGAIN.
    public static var EWOULDBLOCK: POSIXErrorCode { .EAGAIN }

    /// EOPNOTSUPP, the UNIX 2003 value.
    public static var EOPNOTSUPP: POSIXErrorCode { ._EOPNOTSUPP_UNIX2003 }

    /// ELAST, the largest code.
    public static var ELAST: POSIXErrorCode { .ENOTCAPABLE }
}

extension POSIXErrorCode: Equatable {}
extension POSIXErrorCode: Hashable {}
extension POSIXErrorCode: RawRepresentable {}

/// A kern_return_t: the codes of <mach/kern_return.h>.
@objc public enum MachErrorCode: Int32, Sendable {
    /// The Mach `success` code (0).
    case success = 0
    /// The Mach `invalidAddress` code (1).
    case invalidAddress = 1
    /// The Mach `protectionFailure` code (2).
    case protectionFailure = 2
    /// The Mach `noSpace` code (3).
    case noSpace = 3
    /// The Mach `invalidArgument` code (4).
    case invalidArgument = 4
    /// The Mach `failure` code (5).
    case failure = 5
    /// The Mach `resourceShortage` code (6).
    case resourceShortage = 6
    /// The Mach `notReceiver` code (7).
    case notReceiver = 7
    /// The Mach `noAccess` code (8).
    case noAccess = 8
    /// The Mach `memoryFailure` code (9).
    case memoryFailure = 9
    /// The Mach `memoryError` code (10).
    case memoryError = 10
    /// The Mach `alreadyInSet` code (11).
    case alreadyInSet = 11
    /// The Mach `notInSet` code (12).
    case notInSet = 12
    /// The Mach `nameExists` code (13).
    case nameExists = 13
    /// The Mach `aborted` code (14).
    case aborted = 14
    /// The Mach `invalidName` code (15).
    case invalidName = 15
    /// The Mach `invalidTask` code (16).
    case invalidTask = 16
    /// The Mach `invalidRight` code (17).
    case invalidRight = 17
    /// The Mach `invalidValue` code (18).
    case invalidValue = 18
    /// The Mach `userReferencesOverflow` code (19).
    case userReferencesOverflow = 19
    /// The Mach `invalidCapability` code (20).
    case invalidCapability = 20
    /// The Mach `rightExists` code (21).
    case rightExists = 21
    /// The Mach `invalidHost` code (22).
    case invalidHost = 22
    /// The Mach `memoryPresent` code (23).
    case memoryPresent = 23
    /// The Mach `memoryDataMoved` code (24).
    case memoryDataMoved = 24
    /// The Mach `memoryRestartCopy` code (25).
    case memoryRestartCopy = 25
    /// The Mach `invalidProcessorSet` code (26).
    case invalidProcessorSet = 26
    /// The Mach `policyLimit` code (27).
    case policyLimit = 27
    /// The Mach `invalidPolicy` code (28).
    case invalidPolicy = 28
    /// The Mach `invalidObject` code (29).
    case invalidObject = 29
    /// The Mach `alreadyWaiting` code (30).
    case alreadyWaiting = 30
    /// The Mach `defaultSet` code (31).
    case defaultSet = 31
    /// The Mach `exceptionProtected` code (32).
    case exceptionProtected = 32
    /// The Mach `invalidLedger` code (33).
    case invalidLedger = 33
    /// The Mach `invalidMemoryControl` code (34).
    case invalidMemoryControl = 34
    /// The Mach `invalidSecurity` code (35).
    case invalidSecurity = 35
    /// The Mach `notDepressed` code (36).
    case notDepressed = 36
    /// The Mach `terminated` code (37).
    case terminated = 37
    /// The Mach `lockSetDestroyed` code (38).
    case lockSetDestroyed = 38
    /// The Mach `lockUnstable` code (39).
    case lockUnstable = 39
    /// The Mach `lockOwned` code (40).
    case lockOwned = 40
    /// The Mach `lockOwnedSelf` code (41).
    case lockOwnedSelf = 41
    /// The Mach `semaphoreDestroyed` code (42).
    case semaphoreDestroyed = 42
    /// The Mach `rpcServerTerminated` code (43).
    case rpcServerTerminated = 43
    /// The Mach `rpcTerminateOrphan` code (44).
    case rpcTerminateOrphan = 44
    /// The Mach `rpcContinueOrphan` code (45).
    case rpcContinueOrphan = 45
    /// The Mach `notSupported` code (46).
    case notSupported = 46
    /// The Mach `nodeDown` code (47).
    case nodeDown = 47
    /// The Mach `notWaiting` code (48).
    case notWaiting = 48
    /// The Mach `operationTimedOut` code (49).
    case operationTimedOut = 49
    /// The Mach `codesignError` code (50).
    case codesignError = 50
    /// The Mach `policyStatic` code (51).
    case policyStatic = 51
}

extension MachErrorCode: Equatable {}
extension MachErrorCode: Hashable {}
extension MachErrorCode: RawRepresentable {}

/// The calling thread's errno, which the C library keeps where
/// __error() points.
public var errno: Int32 {
    get { errnoLocation().pointee }
    set { errnoLocation().pointee = newValue }
}

@_silgen_name("__error")
private func errnoLocation() -> UnsafeMutablePointer<Int32>

/// noErr, the OSStatus of success.
@inlinable
public var noErr: OSStatus {
    0
}
