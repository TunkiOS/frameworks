// The terminal ioctl requests of <sys/ttycom.h> and <sys/ioctl_compat.h>,
// function-like macros the import of the headers can't give Swift. Each is
// made as _IO, _IOR and _IOW make it: the direction, the size of the
// argument, the group 't' and the number. The old sgttyb, tchars and
// ltchars structures are six bytes.

private let ioctlVoid: UInt = 0x2000_0000
private let ioctlOut: UInt = 0x4000_0000
private let ioctlIn: UInt = 0x8000_0000

private func ioctlRequest(_ direction: UInt, _ number: UInt, _ size: Int = 0) -> UInt {
    direction | ((UInt(size) & 0x1fff) << 16) | (UInt(UInt8(ascii: "t")) << 8) | number
}

/// The terminal ioctl request `TIOCHPCL`.
public var TIOCHPCL: UInt { ioctlRequest(ioctlVoid, 2) }
/// The terminal ioctl request `TIOCGETP`.
public var TIOCGETP: UInt { ioctlRequest(ioctlOut, 8, 6) }
/// The terminal ioctl request `TIOCSETP`.
public var TIOCSETP: UInt { ioctlRequest(ioctlIn, 9, 6) }
/// The terminal ioctl request `TIOCSETN`.
public var TIOCSETN: UInt { ioctlRequest(ioctlIn, 10, 6) }
/// The terminal ioctl request `TIOCSETC`.
public var TIOCSETC: UInt { ioctlRequest(ioctlIn, 17, 6) }
/// The terminal ioctl request `TIOCGETC`.
public var TIOCGETC: UInt { ioctlRequest(ioctlOut, 18, 6) }
/// The terminal ioctl request `TIOCLBIS`.
public var TIOCLBIS: UInt { ioctlRequest(ioctlIn, 127, MemoryLayout<Int32>.size) }
/// The terminal ioctl request `TIOCLBIC`.
public var TIOCLBIC: UInt { ioctlRequest(ioctlIn, 126, MemoryLayout<Int32>.size) }
/// The terminal ioctl request `TIOCLSET`.
public var TIOCLSET: UInt { ioctlRequest(ioctlIn, 125, MemoryLayout<Int32>.size) }
/// The terminal ioctl request `TIOCLGET`.
public var TIOCLGET: UInt { ioctlRequest(ioctlOut, 124, MemoryLayout<Int32>.size) }
/// The terminal ioctl request `TIOCSLTC`.
public var TIOCSLTC: UInt { ioctlRequest(ioctlIn, 117, 6) }
/// The terminal ioctl request `TIOCGLTC`.
public var TIOCGLTC: UInt { ioctlRequest(ioctlOut, 116, 6) }
/// The terminal ioctl request `TIOCMODG`.
public var TIOCMODG: UInt { ioctlRequest(ioctlOut, 3, MemoryLayout<Int32>.size) }
/// The terminal ioctl request `TIOCMODS`.
public var TIOCMODS: UInt { ioctlRequest(ioctlIn, 4, MemoryLayout<Int32>.size) }
/// The terminal ioctl request `TIOCEXCL`.
public var TIOCEXCL: UInt { ioctlRequest(ioctlVoid, 13) }
/// The terminal ioctl request `TIOCNXCL`.
public var TIOCNXCL: UInt { ioctlRequest(ioctlVoid, 14) }
/// The terminal ioctl request `TIOCFLUSH`.
public var TIOCFLUSH: UInt { ioctlRequest(ioctlIn, 16, MemoryLayout<Int32>.size) }
/// The terminal ioctl request `TIOCGETA`.
public var TIOCGETA: UInt { ioctlRequest(ioctlOut, 19, MemoryLayout<termios>.size) }
/// The terminal ioctl request `TIOCSETA`.
public var TIOCSETA: UInt { ioctlRequest(ioctlIn, 20, MemoryLayout<termios>.size) }
/// The terminal ioctl request `TIOCSETAW`.
public var TIOCSETAW: UInt { ioctlRequest(ioctlIn, 21, MemoryLayout<termios>.size) }
/// The terminal ioctl request `TIOCSETAF`.
public var TIOCSETAF: UInt { ioctlRequest(ioctlIn, 22, MemoryLayout<termios>.size) }
/// The terminal ioctl request `TIOCGETD`.
public var TIOCGETD: UInt { ioctlRequest(ioctlOut, 26, MemoryLayout<Int32>.size) }
/// The terminal ioctl request `TIOCSETD`.
public var TIOCSETD: UInt { ioctlRequest(ioctlIn, 27, MemoryLayout<Int32>.size) }
/// The terminal ioctl request `TIOCIXON`.
public var TIOCIXON: UInt { ioctlRequest(ioctlVoid, 129) }
/// The terminal ioctl request `TIOCIXOFF`.
public var TIOCIXOFF: UInt { ioctlRequest(ioctlVoid, 128) }
/// The terminal ioctl request `TIOCSBRK`.
public var TIOCSBRK: UInt { ioctlRequest(ioctlVoid, 123) }
/// The terminal ioctl request `TIOCCBRK`.
public var TIOCCBRK: UInt { ioctlRequest(ioctlVoid, 122) }
/// The terminal ioctl request `TIOCSDTR`.
public var TIOCSDTR: UInt { ioctlRequest(ioctlVoid, 121) }
/// The terminal ioctl request `TIOCCDTR`.
public var TIOCCDTR: UInt { ioctlRequest(ioctlVoid, 120) }
/// The terminal ioctl request `TIOCGPGRP`.
public var TIOCGPGRP: UInt { ioctlRequest(ioctlOut, 119, MemoryLayout<Int32>.size) }
/// The terminal ioctl request `TIOCSPGRP`.
public var TIOCSPGRP: UInt { ioctlRequest(ioctlIn, 118, MemoryLayout<Int32>.size) }
/// The terminal ioctl request `TIOCOUTQ`.
public var TIOCOUTQ: UInt { ioctlRequest(ioctlOut, 115, MemoryLayout<Int32>.size) }
/// The terminal ioctl request `TIOCSTI`.
public var TIOCSTI: UInt { ioctlRequest(ioctlIn, 114, 1) }
/// The terminal ioctl request `TIOCNOTTY`.
public var TIOCNOTTY: UInt { ioctlRequest(ioctlVoid, 113) }
/// The terminal ioctl request `TIOCPKT`.
public var TIOCPKT: UInt { ioctlRequest(ioctlIn, 112, MemoryLayout<Int32>.size) }
/// The terminal ioctl request `TIOCSTOP`.
public var TIOCSTOP: UInt { ioctlRequest(ioctlVoid, 111) }
/// The terminal ioctl request `TIOCSTART`.
public var TIOCSTART: UInt { ioctlRequest(ioctlVoid, 110) }
/// The terminal ioctl request `TIOCMSET`.
public var TIOCMSET: UInt { ioctlRequest(ioctlIn, 109, MemoryLayout<Int32>.size) }
/// The terminal ioctl request `TIOCMBIS`.
public var TIOCMBIS: UInt { ioctlRequest(ioctlIn, 108, MemoryLayout<Int32>.size) }
/// The terminal ioctl request `TIOCMBIC`.
public var TIOCMBIC: UInt { ioctlRequest(ioctlIn, 107, MemoryLayout<Int32>.size) }
/// The terminal ioctl request `TIOCMGET`.
public var TIOCMGET: UInt { ioctlRequest(ioctlOut, 106, MemoryLayout<Int32>.size) }
/// The terminal ioctl request `TIOCREMOTE`.
public var TIOCREMOTE: UInt { ioctlRequest(ioctlIn, 105, MemoryLayout<Int32>.size) }
/// The terminal ioctl request `TIOCGWINSZ`.
public var TIOCGWINSZ: UInt { ioctlRequest(ioctlOut, 104, MemoryLayout<winsize>.size) }
/// The terminal ioctl request `TIOCSWINSZ`.
public var TIOCSWINSZ: UInt { ioctlRequest(ioctlIn, 103, MemoryLayout<winsize>.size) }
/// The terminal ioctl request `TIOCUCNTL`.
public var TIOCUCNTL: UInt { ioctlRequest(ioctlIn, 102, MemoryLayout<Int32>.size) }
/// The terminal ioctl request `TIOCSTAT`.
public var TIOCSTAT: UInt { ioctlRequest(ioctlVoid, 101) }
/// The terminal ioctl request `TIOCSCONS`.
public var TIOCSCONS: UInt { ioctlRequest(ioctlVoid, 99) }
/// The terminal ioctl request `TIOCCONS`.
public var TIOCCONS: UInt { ioctlRequest(ioctlIn, 98, MemoryLayout<Int32>.size) }
/// The terminal ioctl request `TIOCSCTTY`.
public var TIOCSCTTY: UInt { ioctlRequest(ioctlVoid, 97) }
/// The terminal ioctl request `TIOCEXT`.
public var TIOCEXT: UInt { ioctlRequest(ioctlIn, 96, MemoryLayout<Int32>.size) }
/// The terminal ioctl request `TIOCSIG`.
public var TIOCSIG: UInt { ioctlRequest(ioctlVoid, 95) }
/// The terminal ioctl request `TIOCDRAIN`.
public var TIOCDRAIN: UInt { ioctlRequest(ioctlVoid, 94) }
/// The terminal ioctl request `TIOCMSDTRWAIT`.
public var TIOCMSDTRWAIT: UInt { ioctlRequest(ioctlIn, 91, MemoryLayout<Int32>.size) }
/// The terminal ioctl request `TIOCMGDTRWAIT`.
public var TIOCMGDTRWAIT: UInt { ioctlRequest(ioctlOut, 90, MemoryLayout<Int32>.size) }
/// The terminal ioctl request `TIOCTIMESTAMP`.
public var TIOCTIMESTAMP: UInt { ioctlRequest(ioctlOut, 89, MemoryLayout<timeval>.size) }
/// The terminal ioctl request `TIOCDCDTIMESTAMP`.
public var TIOCDCDTIMESTAMP: UInt { ioctlRequest(ioctlOut, 88, MemoryLayout<timeval>.size) }
/// The terminal ioctl request `TIOCSDRAINWAIT`.
public var TIOCSDRAINWAIT: UInt { ioctlRequest(ioctlIn, 87, MemoryLayout<Int32>.size) }
/// The terminal ioctl request `TIOCGDRAINWAIT`.
public var TIOCGDRAINWAIT: UInt { ioctlRequest(ioctlOut, 86, MemoryLayout<Int32>.size) }
/// The terminal ioctl request `TIOCDSIMICROCODE`.
public var TIOCDSIMICROCODE: UInt { ioctlRequest(ioctlVoid, 85) }
/// The terminal ioctl request `TIOCPTYGRANT`.
public var TIOCPTYGRANT: UInt { ioctlRequest(ioctlVoid, 84) }
/// The terminal ioctl request `TIOCPTYGNAME`.
public var TIOCPTYGNAME: UInt { ioctlRequest(ioctlOut, 83, 128) }
/// The terminal ioctl request `TIOCPTYUNLK`.
public var TIOCPTYUNLK: UInt { ioctlRequest(ioctlVoid, 82) }
