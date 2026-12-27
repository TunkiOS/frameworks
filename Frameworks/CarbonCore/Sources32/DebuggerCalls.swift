// The calls that stop a program in its debugger.
//
// QUIRK: each writes a line to the standard error stream first, and stops only when USERBREAK is 1. Observed on macOS 27.0 through these
// functions; there the signal is SIGTRAP, where Technical Note TN2124 gives the 32-bit systems' as SIGINT, which this follows. Pinned by
// testDebugger.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import CarbonCorePrivate
import Foundation

private func stop(_ line: [UInt8]) {
    FileHandle.standardError.write(Data(line + [0x0A]))
    if let setting = getenv("USERBREAK"), atoi(setting) == 1 { raise(SIGINT) }
}

/// The bytes of a string with a length byte.
private func text(_ string: UnsafePointer<UInt8>?) -> [UInt8] { string.map { Array(UnsafeBufferPointer(start: $0 + 1, count: Int($0[0]))) } ?? [] }

/// Stops the program in its debugger.
@c(Debugger)
public func stopInDebugger() { stop(Array("Debugger() was called!".utf8)) }

/// Stops the program in its debugger, with a message.
@c(DebugStr)
public func debugStr(_ message: UnsafePointer<UInt8>?) { stop(text(message)) }

/// Stops the program in its debugger.
@c(SysBreak)
public func sysBreak() { stop(Array("SysBreak called!".utf8)) }

/// Stops the program in its debugger, with a message.
@c(SysBreakStr)
public func sysBreakStr(_ message: UnsafePointer<UInt8>?) { stop(Array("SysBreakStr: ".utf8) + text(message)) }

/// Stops the program in its debugger, with a message.
@c(SysBreakFunc)
public func sysBreakFunc(_ message: UnsafePointer<UInt8>?) { stop(Array("SysBreakFunc: ".utf8) + text(message)) }
#endif
