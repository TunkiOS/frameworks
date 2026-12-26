/* The basic types of Core Services: integers and characters of a given
 * width, fixed-point numbers, status codes, and blocks of memory. See "Core
 * Services" in Apple's documentation. */
#ifndef _SYSROOT_MACTYPES_H
#define _SYSROOT_MACTYPES_H

#include <ConditionalMacros.h>

/* Integers. */
typedef unsigned char UInt8;
typedef signed char SInt8;
typedef unsigned short UInt16;
typedef signed short SInt16;
typedef unsigned int UInt32;
typedef signed int SInt32;
typedef unsigned long long UInt64;
typedef signed long long SInt64;
typedef UInt8 Byte;
typedef SInt8 SignedByte;
typedef unsigned char Boolean;

/* A 64-bit integer as two halves, aligned to two bytes as on the 68000. */
#pragma pack(push, 2)
struct UnsignedWide {
    UInt32 lo;
    UInt32 hi;
};
typedef struct UnsignedWide UnsignedWide;
struct wide {
    UInt32 lo;
    SInt32 hi;
};
typedef struct wide wide;
#pragma pack(pop)

/* Numbers with a fraction: 16 bits of it, then 2 and 30, and 16 bits in 32
 * unsigned; and IEEE 754's. */
typedef SInt32 Fixed;
typedef Fixed *FixedPtr;
typedef SInt32 Fract;
typedef Fract *FractPtr;
typedef UInt32 UnsignedFixed;
typedef UnsignedFixed *UnsignedFixedPtr;
typedef short ShortFixed;
typedef ShortFixed *ShortFixedPtr;
typedef float Float32;
typedef double Float64;

/* Memory: a block, a block that can move, and sizes. */
typedef char *Ptr;
typedef Ptr *Handle;
typedef long Size;
typedef unsigned long ByteCount;
typedef unsigned long ByteOffset;
typedef unsigned long ItemCount;
typedef void *LogicalAddress;
typedef const void *ConstLogicalAddress;
typedef void *PhysicalAddress;
typedef UInt8 *BytePtr;

/* Results: zero, or an error's number. */
typedef SInt16 OSErr;
typedef SInt32 OSStatus;
enum {
    noErr = 0
};

/* Four characters that name a kind of thing. */
typedef UInt32 FourCharCode;
typedef FourCharCode OSType;
typedef FourCharCode ResType;
typedef OSType *OSTypePtr;
typedef ResType *ResTypePtr;

/* Options, identifiers and versions. */
typedef UInt32 OptionBits;
typedef UInt32 PBVersion;
typedef SInt16 ScriptCode;
typedef SInt16 LangCode;
typedef SInt16 RegionCode;

/* Unicode. */
typedef UInt32 UnicodeScalarValue;
typedef UInt32 UTF32Char;
typedef UInt16 UniChar;
typedef UInt16 UTF16Char;
typedef UInt8 UTF8Char;
typedef UniChar *UniCharPtr;
typedef unsigned long UniCharCount;
typedef UniCharCount *UniCharCountPtr;

/* Pascal strings: the length, then the characters. */
typedef unsigned char Str255[256];
typedef unsigned char Str63[64];
typedef unsigned char Str32[33];
typedef unsigned char Str31[32];
typedef unsigned char Str27[28];
typedef unsigned char Str15[16];
typedef unsigned char *StringPtr;
typedef StringPtr *StringHandle;
typedef const unsigned char *ConstStringPtr;
typedef const unsigned char *ConstStr255Param;
typedef const unsigned char *ConstStr63Param;
typedef const unsigned char *ConstStr32Param;
typedef const unsigned char *ConstStr31Param;
typedef const unsigned char *ConstStr27Param;
typedef const unsigned char *ConstStr15Param;

#endif
