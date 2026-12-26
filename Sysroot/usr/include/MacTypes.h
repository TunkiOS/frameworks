/* The basic types of Core Services: integers and characters of a given
 * width, fixed-point numbers, status codes, blocks of memory, points and
 * rectangles, text styles, times and versions. See "Core Services" in
 * Apple's documentation. */
#ifndef _SYSROOT_MACTYPES_H
#define _SYSROOT_MACTYPES_H

#include <ConditionalMacros.h>
#define __need_NULL
#include <stddef.h>

/* No object, where the language does not have the word: Objective-C's is in
 * <objc/objc.h>. */
#if !defined(__OBJC__) && !defined(nil)
#define nil NULL
#endif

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
typedef UnsignedWide *UnsignedWidePtr;
typedef wide *WidePtr;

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

/* The 68000 family's extended numbers, as they are in files: sign and
 * exponent, then the fraction from its highest 16 bits. In 96 bits there
 * are 16 without meaning between them. */
#pragma pack(push, 2)
struct Float80 {
    SInt16 exp;
    UInt16 man[4];
};
typedef struct Float80 Float80;
struct Float96 {
    SInt16 exp[2];
    UInt16 man[4];
};
typedef struct Float96 Float96;
#pragma pack(pop)
typedef Float80 extended80;
typedef Float96 extended96;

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

/* A function of any type, by its address. The two names were once
 * different: code of the machine, and a descriptor of code of either of two. */
typedef long (*ProcPtr)(void);
typedef void (*Register68kProcPtr)(void);
typedef ProcPtr UniversalProcPtr;
typedef ProcPtr *ProcHandle;
typedef UniversalProcPtr *UniversalProcHandle;

/* What a program gives with a callback and gets back in it. */
typedef void *PRefCon;
typedef void *URefCon;
typedef void *SRefCon;

/* Four characters that name a kind of thing. */
typedef UInt32 FourCharCode;
typedef FourCharCode OSType;
typedef FourCharCode ResType;
typedef OSType *OSTypePtr;
typedef ResType *ResTypePtr;
enum {
    kUnknownType = '\?\?\?\?'
};
#define kInvalidID 0

/* The length written for an array at the end of a structure that has as
 * many elements as fit. */
enum {
    kVariableLengthArray = 1
};

/* Options, identifiers and versions. */
typedef UInt32 OptionBits;
enum {
    kNilOptions = 0
};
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
typedef unsigned char Str32Field[34];
typedef Str63 StrFileName;
typedef unsigned char *StringPtr;
typedef StringPtr *StringHandle;
typedef const unsigned char *ConstStringPtr;
typedef const unsigned char *ConstStr255Param;
typedef const unsigned char *ConstStr63Param;
typedef const unsigned char *ConstStr32Param;
typedef const unsigned char *ConstStr31Param;
typedef const unsigned char *ConstStr27Param;
typedef const unsigned char *ConstStr15Param;
typedef ConstStr63Param ConstStrFileNameParam;
#ifdef __cplusplus
inline unsigned char StrLength(ConstStr255Param string) { return string[0]; }
#else
#define StrLength(string) (*(const unsigned char *)(string))
#endif

/* Times: from when the machine started, in its clock's units; and spans, in
 * milliseconds if positive and microseconds if negative. */
typedef UnsignedWide AbsoluteTime;
typedef SInt32 Duration;

/* QuickTime's times: a count of units, how many of them are in a second, and
 * what they are measured by. */
typedef SInt32 TimeValue;
typedef SInt64 TimeValue64;
typedef SInt32 TimeScale;
typedef wide CompTimeValue;
typedef struct TimeBaseRecord *TimeBase;
#pragma pack(push, 2)
struct TimeRecord {
    CompTimeValue value;
    TimeScale scale;
    TimeBase base;
};
typedef struct TimeRecord TimeRecord;
#pragma pack(pop)

/* A process of the Process Manager. */
#pragma pack(push, 2)
struct ProcessSerialNumber {
    UInt32 highLongOfPSN;
    UInt32 lowLongOfPSN;
};
typedef struct ProcessSerialNumber ProcessSerialNumber;
#pragma pack(pop)
typedef ProcessSerialNumber *ProcessSerialNumberPtr;

/* Points and rectangles, in QuickDraw's whole numbers, in fixed-point ones
 * and in floating-point ones; and which of a point's two is meant. */
#pragma pack(push, 2)
struct Point {
    short v;
    short h;
};
typedef struct Point Point;
struct Rect {
    short top;
    short left;
    short bottom;
    short right;
};
typedef struct Rect Rect;
struct FixedPoint {
    Fixed x;
    Fixed y;
};
typedef struct FixedPoint FixedPoint;
struct FixedRect {
    Fixed left;
    Fixed top;
    Fixed right;
    Fixed bottom;
};
typedef struct FixedRect FixedRect;
struct Float32Point {
    Float32 x;
    Float32 y;
};
typedef struct Float32Point Float32Point;
#pragma pack(pop)
typedef Point *PointPtr;
typedef Rect *RectPtr;
typedef SInt8 VHSelect;

/* A character and a style as arguments, and a style: a sum of these. */
typedef short CharParameter;
typedef short StyleParameter;
typedef unsigned char Style;
typedef Style StyleField;
enum {
    normal = 0,
    bold = 1,
    italic = 2,
    underline = 4,
    outline = 8,
    shadow = 16,
    condense = 32,
    extend = 64
};

/* A version, in binary-coded decimal: 1.2.3b4 is 1, 0x23, betaStage, 4. The
 * parts are kept from the last, so that the whole is a number that later
 * versions have greater. A 'vers' resource has it with a text. */
enum {
    developStage = 0x20,
    alphaStage = 0x40,
    betaStage = 0x60,
    finalStage = 0x80
};
#pragma pack(push, 2)
struct NumVersion {
    UInt8 nonRelRev;
    UInt8 stage;
    UInt8 minorAndBugRev;
    UInt8 majorRev;
};
typedef struct NumVersion NumVersion;
union NumVersionVariant {
    NumVersion parts;
    UInt32 whole;
};
typedef union NumVersionVariant NumVersionVariant;
struct VersRec {
    NumVersion numericVersion;
    short countryCode;
    Str255 shortVersion;
    Str255 reserved;
};
typedef struct VersRec VersRec;
#pragma pack(pop)
typedef NumVersionVariant *NumVersionVariantPtr;
typedef NumVersionVariantPtr *NumVersionVariantHandle;
typedef VersRec *VersRecPtr;
typedef VersRecPtr *VersRecHndl;

/* Stop in the debugger, with a message or without. */
#ifdef __cplusplus
extern "C" {
#endif

void Debugger(void);
void DebugStr(ConstStr255Param message);
void SysBreak(void);
void SysBreakStr(ConstStr255Param message);
void SysBreakFunc(ConstStr255Param message);

#ifdef __cplusplus
}
#endif

#endif
