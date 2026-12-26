import CarbonCorePrivate

// ToolUtils.h's bits, and Math64.h's exported functions.

/// Whether a bit is set. Bits count from the most significant one of the first byte.
@_cdecl("BitTst")
public func bitTst(_ bytes: UnsafePointer<UInt8>, _ bit: Int) -> Bool { bytes[BitNumber.byte(bit)] & BitNumber.mask(bit) != 0 }

/// Sets a bit.
@_cdecl("BitSet")
public func bitSet(_ bytes: UnsafeMutablePointer<UInt8>, _ bit: Int) { bytes[BitNumber.byte(bit)] |= BitNumber.mask(bit) }

/// Clears a bit.
@_cdecl("BitClr")
public func bitClr(_ bytes: UnsafeMutablePointer<UInt8>, _ bit: Int) { bytes[BitNumber.byte(bit)] &= ~BitNumber.mask(bit) }

/// The bits set in both numbers.
@_cdecl("BitAnd")
public func bitAnd(_ a: Int, _ b: Int) -> Int { a & b }

/// The bits set in either number.
@_cdecl("BitOr")
public func bitOr(_ a: Int, _ b: Int) -> Int { a | b }

/// The bits set in one of two numbers.
@_cdecl("BitXor")
public func bitXor(_ a: Int, _ b: Int) -> Int { a ^ b }

/// The bits not set in a number.
@_cdecl("BitNot")
public func bitNot(_ value: Int) -> Int { ~value }

/// Shifts a number left, or right by a negative count.
// QUIRK: the count is taken modulo 32 though the number has 64 bits, and a shift to the right keeps the sign. Observed on
// macOS 27.0, pinned by TestBits in Tests/main.m.
@_cdecl("BitShift")
public func bitShift(_ value: Int, _ count: Int16) -> Int { BitNumber.shift(value, by: count) }

/// The magnitude of a number. The smallest one stays as it is.
@_cdecl("S64Absolute")
public func s64Absolute(_ value: Int64) -> Int64 { value < 0 ? 0 &- value : value }

/// Orders two numbers: -1, 0 or 1.
@_cdecl("U64Compare")
public func u64Compare(_ a: UInt64, _ b: UInt64) -> Int32 { a < b ? -1 : a > b ? 1 : 0 }
