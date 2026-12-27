// Math64.h's exported functions in the 32-bit CarbonCore off Apple platforms.
// S64Absolute and U64Compare are in Bits.swift.
#if !canImport(Darwin) && !_pointerBitWidth(_64)

// MARK: Signed numbers

/// The largest signed number.
@c(S64Max)
public func s64Max() -> Int64 { .max }

/// The smallest signed number.
@c(S64Min)
public func s64Min() -> Int64 { .min }

/// The sum of two numbers.
@c(S64Add)
public func s64Add(_ a: Int64, _ b: Int64) -> Int64 { a &+ b }

/// The difference of two numbers.
@c(S64Subtract)
public func s64Subtract(_ a: Int64, _ b: Int64) -> Int64 { a &- b }

/// The product of two numbers.
@c(S64Multiply)
public func s64Multiply(_ a: Int64, _ b: Int64) -> Int64 { a &* b }

/// The quotient of two numbers, and the remainder where there is somewhere for it. A division by 0 gives 0 for both.
@c(S64Divide)
public func s64Divide(_ dividend: Int64, _ divisor: Int64, _ remainder: UnsafeMutablePointer<Int64>?) -> Int64 {
    let quotient = divisor == 0 ? 0 : dividend.dividedReportingOverflow(by: divisor).partialValue
    remainder?.pointee = divisor == 0 ? 0 : dividend &- quotient &* divisor
    return quotient
}

/// A number with the other sign.
@c(S64Negate)
public func s64Negate(_ value: Int64) -> Int64 { 0 &- value }

/// How two numbers compare: -1, 0 or 1.
@c(S64Compare)
public func s64Compare(_ a: Int64, _ b: Int64) -> Int32 { a < b ? -1 : a > b ? 1 : 0 }

/// A 32-bit number as a 64-bit one.
@c(S64Set)
public func s64Set(_ value: Int32) -> Int64 { Int64(value) }

/// An unsigned 32-bit number as a 64-bit one.
@c(S64SetU)
public func s64SetU(_ value: UInt32) -> Int64 { Int64(value) }

/// The low half of a number.
@c(S32Set)
public func s32Set(_ value: Int64) -> Int32 { Int32(truncatingIfNeeded: value) }

/// Whether neither number is 0.
@c(S64And)
public func s64And(_ a: Int64, _ b: Int64) -> UInt8 { a != 0 && b != 0 ? 1 : 0 }

/// Whether one number or both aren't 0.
@c(S64Or)
public func s64Or(_ a: Int64, _ b: Int64) -> UInt8 { a != 0 || b != 0 ? 1 : 0 }

/// Whether one of two numbers is 0 and the other isn't.
@c(S64Eor)
public func s64Eor(_ a: Int64, _ b: Int64) -> UInt8 { (a != 0) != (b != 0) ? 1 : 0 }

/// Whether a number is 0.
@c(S64Not)
public func s64Not(_ value: Int64) -> UInt8 { value == 0 ? 1 : 0 }

/// The bits set in both numbers.
@c(S64BitwiseAnd)
public func s64BitwiseAnd(_ a: Int64, _ b: Int64) -> Int64 { a & b }

/// The bits set in either number.
@c(S64BitwiseOr)
public func s64BitwiseOr(_ a: Int64, _ b: Int64) -> Int64 { a | b }

/// The bits set in one of two numbers.
@c(S64BitwiseEor)
public func s64BitwiseEor(_ a: Int64, _ b: Int64) -> Int64 { a ^ b }

/// The bits not set in a number.
@c(S64BitwiseNot)
public func s64BitwiseNot(_ value: Int64) -> Int64 { ~value }

/// Shifts a number right, keeping its sign.
@c(S64ShiftRight)
public func s64ShiftRight(_ value: Int64, _ count: UInt32) -> Int64 { value >> count }

/// Shifts a number left.
@c(S64ShiftLeft)
public func s64ShiftLeft(_ value: Int64, _ count: UInt32) -> Int64 { value << count }

// MARK: Unsigned numbers

/// The largest unsigned number.
@c(U64Max)
public func u64Max() -> UInt64 { .max }

/// The sum of two numbers.
@c(U64Add)
public func u64Add(_ a: UInt64, _ b: UInt64) -> UInt64 { a &+ b }

/// The difference of two numbers.
@c(U64Subtract)
public func u64Subtract(_ a: UInt64, _ b: UInt64) -> UInt64 { a &- b }

/// The product of two numbers.
@c(U64Multiply)
public func u64Multiply(_ a: UInt64, _ b: UInt64) -> UInt64 { a &* b }

/// The quotient of two numbers, and the remainder where there is somewhere for it. A division by 0 gives 0 for both.
@c(U64Divide)
public func u64Divide(_ dividend: UInt64, _ divisor: UInt64, _ remainder: UnsafeMutablePointer<UInt64>?) -> UInt64 {
    let quotient = divisor == 0 ? 0 : dividend.dividedReportingOverflow(by: divisor).partialValue
    remainder?.pointee = divisor == 0 ? 0 : dividend &- quotient &* divisor
    return quotient
}

/// A 32-bit number as a 64-bit one, with its sign in the high half.
@c(U64Set)
public func u64Set(_ value: Int32) -> UInt64 { UInt64(truncatingIfNeeded: value) }

/// An unsigned 32-bit number as a 64-bit one.
@c(U64SetU)
public func u64SetU(_ value: UInt32) -> UInt64 { UInt64(value) }

/// The low half of a number.
@c(U32SetU)
public func u32SetU(_ value: UInt64) -> UInt32 { UInt32(truncatingIfNeeded: value) }

/// Whether neither number is 0.
@c(U64And)
public func u64And(_ a: UInt64, _ b: UInt64) -> UInt8 { a != 0 && b != 0 ? 1 : 0 }

/// Whether one number or both aren't 0.
@c(U64Or)
public func u64Or(_ a: UInt64, _ b: UInt64) -> UInt8 { a != 0 || b != 0 ? 1 : 0 }

/// Whether one of two numbers is 0 and the other isn't.
@c(U64Eor)
public func u64Eor(_ a: UInt64, _ b: UInt64) -> UInt8 { (a != 0) != (b != 0) ? 1 : 0 }

/// Whether a number is 0.
@c(U64Not)
public func u64Not(_ value: UInt64) -> UInt8 { value == 0 ? 1 : 0 }

/// The bits set in both numbers.
@c(U64BitwiseAnd)
public func u64BitwiseAnd(_ a: UInt64, _ b: UInt64) -> UInt64 { a & b }

/// The bits set in either number.
@c(U64BitwiseOr)
public func u64BitwiseOr(_ a: UInt64, _ b: UInt64) -> UInt64 { a | b }

/// The bits set in one of two numbers.
@c(U64BitwiseEor)
public func u64BitwiseEor(_ a: UInt64, _ b: UInt64) -> UInt64 { a ^ b }

/// The bits not set in a number.
@c(U64BitwiseNot)
public func u64BitwiseNot(_ value: UInt64) -> UInt64 { ~value }

/// Shifts a number right.
@c(U64ShiftRight)
public func u64ShiftRight(_ value: UInt64, _ count: UInt32) -> UInt64 { value >> count }

/// Shifts a number left.
@c(U64ShiftLeft)
public func u64ShiftLeft(_ value: UInt64, _ count: UInt32) -> UInt64 { value << count }

// MARK: Between them

/// The same bits as a signed number.
@c(UInt64ToSInt64)
public func uInt64ToSInt64(_ value: UInt64) -> Int64 { Int64(bitPattern: value) }

/// The same bits as an unsigned number.
@c(SInt64ToUInt64)
public func sInt64ToUInt64(_ value: Int64) -> UInt64 { UInt64(bitPattern: value) }

/// A number with its bytes in the other order.
@c(Endian64_Swap)
public func endian64_Swap(_ value: UInt64) -> UInt64 { value.byteSwapped }
#endif
