/* Strings: Unicode text, counted in UTF-16 units, and its encodings. See
 * "CFString" and "CFMutableString" in Apple's Core Foundation
 * documentation. */
#ifndef _SYSROOT_CF_STRING_H
#define _SYSROOT_CF_STRING_H

#include <CoreFoundation/CFArray.h>
#include <CoreFoundation/CFBase.h>
#include <CoreFoundation/CFCharacterSet.h>
#include <CoreFoundation/CFData.h>
#include <CoreFoundation/CFDictionary.h>
#include <CoreFoundation/CFLocale.h>
#include <stdarg.h>

/* A constant string from a literal; the compiler lays it out. */
#define CFSTR(literal) ((CFStringRef)__builtin___CFStringMakeConstantString(literal))

CF_EXTERN_C_BEGIN
CF_IMPLICIT_BRIDGING_ENABLED

/* Encodings, by number: those every system has, and none. */
typedef UInt32 CFStringEncoding;
#define kCFStringEncodingInvalidId (0xffffffffU)
typedef CF_ENUM(CFStringEncoding, CFStringBuiltInEncodings) {
    kCFStringEncodingASCII = 0x0600,
    kCFStringEncodingNonLossyASCII = 0x0BFF,
    kCFStringEncodingISOLatin1 = 0x0201,
    kCFStringEncodingWindowsLatin1 = 0x0500,
    kCFStringEncodingMacRoman = 0,
    kCFStringEncodingNextStepLatin = 0x0B01,
    kCFStringEncodingUnicode = 0x0100,
    kCFStringEncodingUTF8 = 0x08000100,
    kCFStringEncodingUTF16 = 0x0100,
    kCFStringEncodingUTF16BE = 0x10000100,
    kCFStringEncodingUTF16LE = 0x14000100,
    kCFStringEncodingUTF32 = 0x0c000100,
    kCFStringEncodingUTF32BE = 0x18000100,
    kCFStringEncodingUTF32LE = 0x1c000100
};

CF_EXPORT CFStringEncoding CFStringGetSystemEncoding(void);
CF_EXPORT const CFStringEncoding *CFStringGetListOfAvailableEncodings(void);
CF_EXPORT Boolean CFStringIsEncodingAvailable(CFStringEncoding encoding);
CF_EXPORT CFStringRef CFStringGetNameOfEncoding(CFStringEncoding encoding);
CF_EXPORT CFIndex CFStringGetMaximumSizeForEncoding(CFIndex length, CFStringEncoding encoding);
/* The numbers and names others give encodings. */
CF_EXPORT unsigned long CFStringConvertEncodingToNSStringEncoding(CFStringEncoding encoding);
CF_EXPORT CFStringEncoding CFStringConvertNSStringEncodingToEncoding(unsigned long encoding);
CF_EXPORT UInt32 CFStringConvertEncodingToWindowsCodepage(CFStringEncoding encoding);
CF_EXPORT CFStringEncoding CFStringConvertWindowsCodepageToEncoding(UInt32 codepage);
CF_EXPORT CFStringRef CFStringConvertEncodingToIANACharSetName(CFStringEncoding encoding);
CF_EXPORT CFStringEncoding CFStringConvertIANACharSetNameToEncoding(CFStringRef name);
CF_EXPORT CFStringEncoding CFStringGetMostCompatibleMacStringEncoding(CFStringEncoding encoding);

CF_EXPORT CFTypeID CFStringGetTypeID(void);

/* Making strings from bytes. "External" means a byte order mark may come
 * first; NoCopy keeps the caller's bytes, for the deallocator to free. */
CF_EXPORT CFStringRef CFStringCreateWithCString(CFAllocatorRef allocator, const char *bytes,
                                                CFStringEncoding encoding);
CF_EXPORT CFStringRef CFStringCreateWithCStringNoCopy(CFAllocatorRef allocator, const char *bytes,
                                                      CFStringEncoding encoding, CFAllocatorRef deallocator);
CF_EXPORT CFStringRef CFStringCreateWithPascalString(CFAllocatorRef allocator, ConstStr255Param bytes,
                                                     CFStringEncoding encoding);
CF_EXPORT CFStringRef CFStringCreateWithPascalStringNoCopy(CFAllocatorRef allocator, ConstStr255Param bytes,
                                                           CFStringEncoding encoding, CFAllocatorRef deallocator);
CF_EXPORT CFStringRef CFStringCreateWithBytes(CFAllocatorRef allocator, const UInt8 *bytes, CFIndex count,
                                              CFStringEncoding encoding, Boolean external);
CF_EXPORT CFStringRef CFStringCreateWithBytesNoCopy(CFAllocatorRef allocator, const UInt8 *bytes, CFIndex count,
                                                    CFStringEncoding encoding, Boolean external,
                                                    CFAllocatorRef deallocator);
CF_EXPORT CFStringRef CFStringCreateFromExternalRepresentation(CFAllocatorRef allocator, CFDataRef data,
                                                               CFStringEncoding encoding);
CF_EXPORT CFStringRef CFStringCreateWithFileSystemRepresentation(CFAllocatorRef allocator, const char *path);

/* From UTF-16 and from other strings. */
CF_EXPORT CFStringRef CFStringCreateWithCharacters(CFAllocatorRef allocator, const UniChar *characters,
                                                   CFIndex count);
CF_EXPORT CFStringRef CFStringCreateWithCharactersNoCopy(CFAllocatorRef allocator, const UniChar *characters,
                                                         CFIndex count, CFAllocatorRef deallocator);
CF_EXPORT CFStringRef CFStringCreateCopy(CFAllocatorRef allocator, CFStringRef string);
CF_EXPORT CFStringRef CFStringCreateWithSubstring(CFAllocatorRef allocator, CFStringRef string, CFRange range);
CF_EXPORT CFStringRef CFStringCreateByCombiningStrings(CFAllocatorRef allocator, CFArrayRef strings,
                                                       CFStringRef separator);
CF_EXPORT CFArrayRef CFStringCreateArrayBySeparatingStrings(CFAllocatorRef allocator, CFStringRef string,
                                                            CFStringRef separator);

/* From a format: printf(3)'s, and %@ for an object. */
CF_EXPORT CFStringRef CFStringCreateWithFormat(CFAllocatorRef allocator, CFDictionaryRef options, CFStringRef format,
                                               ...) CF_FORMAT_FUNCTION(3, 4);
CF_EXPORT CFStringRef CFStringCreateWithFormatAndArguments(CFAllocatorRef allocator, CFDictionaryRef options,
                                                           CFStringRef format, va_list arguments)
    CF_FORMAT_FUNCTION(3, 0);

/* Strings that change. */
CF_EXPORT CFMutableStringRef CFStringCreateMutable(CFAllocatorRef allocator, CFIndex limit);
CF_EXPORT CFMutableStringRef CFStringCreateMutableCopy(CFAllocatorRef allocator, CFIndex limit, CFStringRef string);
CF_EXPORT CFMutableStringRef CFStringCreateMutableWithExternalCharactersNoCopy(CFAllocatorRef allocator,
                                                                               UniChar *characters, CFIndex count,
                                                                               CFIndex capacity,
                                                                               CFAllocatorRef deallocator);
CF_EXPORT void CFStringSetExternalCharactersNoCopy(CFMutableStringRef string, UniChar *characters, CFIndex count,
                                                   CFIndex capacity);

/* Reading characters. The functions that return a pointer give NULL when
 * the string is not kept in that form. */
CF_EXPORT CFIndex CFStringGetLength(CFStringRef string);
CF_EXPORT UniChar CFStringGetCharacterAtIndex(CFStringRef string, CFIndex index);
CF_EXPORT void CFStringGetCharacters(CFStringRef string, CFRange range, UniChar *buffer);
CF_EXPORT const UniChar *CFStringGetCharactersPtr(CFStringRef string);
CF_EXPORT const char *CFStringGetCStringPtr(CFStringRef string, CFStringEncoding encoding);
CF_EXPORT ConstStringPtr CFStringGetPascalStringPtr(CFStringRef string, CFStringEncoding encoding);

/* Reading bytes. A character the encoding lacks becomes the loss byte, or
 * ends the conversion if that is 0. */
CF_EXPORT Boolean CFStringGetCString(CFStringRef string, char *buffer, CFIndex size, CFStringEncoding encoding);
CF_EXPORT Boolean CFStringGetPascalString(CFStringRef string, StringPtr buffer, CFIndex size,
                                          CFStringEncoding encoding);
CF_EXPORT CFIndex CFStringGetBytes(CFStringRef string, CFRange range, CFStringEncoding encoding, UInt8 lossByte,
                                   Boolean external, UInt8 *buffer, CFIndex size, CFIndex *used);
CF_EXPORT CFDataRef CFStringCreateExternalRepresentation(CFAllocatorRef allocator, CFStringRef string,
                                                         CFStringEncoding encoding, UInt8 lossByte);
CF_EXPORT CFStringEncoding CFStringGetSmallestEncoding(CFStringRef string);
CF_EXPORT CFStringEncoding CFStringGetFastestEncoding(CFStringRef string);
CF_EXPORT Boolean CFStringGetFileSystemRepresentation(CFStringRef string, char *buffer, CFIndex size);
CF_EXPORT CFIndex CFStringGetMaximumSizeOfFileSystemRepresentation(CFStringRef string);
CF_EXPORT SInt32 CFStringGetIntValue(CFStringRef string);
CF_EXPORT double CFStringGetDoubleValue(CFStringRef string);

/* Comparing and finding. */
typedef CF_OPTIONS(CFOptionFlags, CFStringCompareFlags) {
    kCFCompareCaseInsensitive = 1,
    kCFCompareBackwards = 4,
    kCFCompareAnchored = 8,
    kCFCompareNonliteral = 16,
    kCFCompareLocalized = 32,
    kCFCompareNumerically = 64,
    kCFCompareDiacriticInsensitive = 128,
    kCFCompareWidthInsensitive = 256,
    kCFCompareForcedOrdering = 512
};
CF_EXPORT CFComparisonResult CFStringCompare(CFStringRef left, CFStringRef right, CFStringCompareFlags options);
CF_EXPORT CFComparisonResult CFStringCompareWithOptions(CFStringRef left, CFStringRef right, CFRange range,
                                                        CFStringCompareFlags options);
CF_EXPORT CFComparisonResult CFStringCompareWithOptionsAndLocale(CFStringRef left, CFStringRef right, CFRange range,
                                                                 CFStringCompareFlags options, CFLocaleRef locale);
CF_EXPORT Boolean CFStringHasPrefix(CFStringRef string, CFStringRef prefix);
CF_EXPORT Boolean CFStringHasSuffix(CFStringRef string, CFStringRef suffix);
CF_EXPORT CFRange CFStringFind(CFStringRef string, CFStringRef part, CFStringCompareFlags options);
CF_EXPORT Boolean CFStringFindWithOptions(CFStringRef string, CFStringRef part, CFRange range,
                                          CFStringCompareFlags options, CFRange *found);
CF_EXPORT Boolean CFStringFindWithOptionsAndLocale(CFStringRef string, CFStringRef part, CFRange range,
                                                   CFStringCompareFlags options, CFLocaleRef locale, CFRange *found);
CF_EXPORT CFArrayRef CFStringCreateArrayWithFindResults(CFAllocatorRef allocator, CFStringRef string,
                                                        CFStringRef part, CFRange range,
                                                        CFStringCompareFlags options);
CF_EXPORT Boolean CFStringFindCharacterFromSet(CFStringRef string, CFCharacterSetRef set, CFRange range,
                                               CFStringCompareFlags options, CFRange *found);

/* Boundaries: of what a reader takes for one character, of lines, and of
 * paragraphs. */
CF_EXPORT CFRange CFStringGetRangeOfComposedCharactersAtIndex(CFStringRef string, CFIndex index);
CF_EXPORT void CFStringGetLineBounds(CFStringRef string, CFRange range, CFIndex *start, CFIndex *end,
                                     CFIndex *contentsEnd);
CF_EXPORT void CFStringGetParagraphBounds(CFStringRef string, CFRange range, CFIndex *start, CFIndex *end,
                                          CFIndex *contentsEnd);

/* Changing. */
CF_EXPORT void CFStringAppend(CFMutableStringRef string, CFStringRef added);
CF_EXPORT void CFStringAppendCharacters(CFMutableStringRef string, const UniChar *characters, CFIndex count);
CF_EXPORT void CFStringAppendCString(CFMutableStringRef string, const char *bytes, CFStringEncoding encoding);
CF_EXPORT void CFStringAppendPascalString(CFMutableStringRef string, ConstStr255Param bytes,
                                          CFStringEncoding encoding);
CF_EXPORT void CFStringAppendFormat(CFMutableStringRef string, CFDictionaryRef options, CFStringRef format, ...)
    CF_FORMAT_FUNCTION(3, 4);
CF_EXPORT void CFStringAppendFormatAndArguments(CFMutableStringRef string, CFDictionaryRef options,
                                                CFStringRef format, va_list arguments) CF_FORMAT_FUNCTION(3, 0);
CF_EXPORT void CFStringInsert(CFMutableStringRef string, CFIndex index, CFStringRef added);
CF_EXPORT void CFStringDelete(CFMutableStringRef string, CFRange range);
CF_EXPORT void CFStringReplace(CFMutableStringRef string, CFRange range, CFStringRef replacement);
CF_EXPORT void CFStringReplaceAll(CFMutableStringRef string, CFStringRef replacement);
CF_EXPORT CFIndex CFStringFindAndReplace(CFMutableStringRef string, CFStringRef part, CFStringRef replacement,
                                         CFRange range, CFStringCompareFlags options);
CF_EXPORT void CFStringPad(CFMutableStringRef string, CFStringRef padding, CFIndex length, CFIndex paddingStart);
CF_EXPORT void CFStringTrim(CFMutableStringRef string, CFStringRef trimmed);
CF_EXPORT void CFStringTrimWhitespace(CFMutableStringRef string);
CF_EXPORT void CFStringLowercase(CFMutableStringRef string, CFLocaleRef locale);
CF_EXPORT void CFStringUppercase(CFMutableStringRef string, CFLocaleRef locale);
CF_EXPORT void CFStringCapitalize(CFMutableStringRef string, CFLocaleRef locale);

/* Unicode's normalization forms (UAX #15), folding away the differences the
 * options name, and ICU's transforms. */
typedef CF_ENUM(CFIndex, CFStringNormalizationForm) {
    kCFStringNormalizationFormD = 0,
    kCFStringNormalizationFormKD = 1,
    kCFStringNormalizationFormC = 2,
    kCFStringNormalizationFormKC = 3
};
CF_EXPORT void CFStringNormalize(CFMutableStringRef string, CFStringNormalizationForm form);
CF_EXPORT void CFStringFold(CFMutableStringRef string, CFStringCompareFlags options, CFLocaleRef locale);
CF_EXPORT Boolean CFStringTransform(CFMutableStringRef string, CFRange *range, CFStringRef transform,
                                    Boolean reverse);
CF_EXPORT const CFStringRef kCFStringTransformToLatin;
CF_EXPORT const CFStringRef kCFStringTransformStripCombiningMarks;
CF_EXPORT const CFStringRef kCFStringTransformStripDiacritics;
CF_EXPORT const CFStringRef kCFStringTransformFullwidthHalfwidth;
CF_EXPORT const CFStringRef kCFStringTransformHiraganaKatakana;
CF_EXPORT const CFStringRef kCFStringTransformMandarinLatin;
CF_EXPORT const CFStringRef kCFStringTransformLatinArabic;
CF_EXPORT const CFStringRef kCFStringTransformLatinCyrillic;
CF_EXPORT const CFStringRef kCFStringTransformLatinGreek;
CF_EXPORT const CFStringRef kCFStringTransformLatinHangul;
CF_EXPORT const CFStringRef kCFStringTransformLatinHebrew;
CF_EXPORT const CFStringRef kCFStringTransformLatinHiragana;
CF_EXPORT const CFStringRef kCFStringTransformLatinKatakana;
CF_EXPORT const CFStringRef kCFStringTransformLatinThai;
CF_EXPORT const CFStringRef kCFStringTransformToUnicodeName;
CF_EXPORT const CFStringRef kCFStringTransformToXMLHex;

/* Hyphenation. */
CF_EXPORT Boolean CFStringIsHyphenationAvailableForLocale(CFLocaleRef locale);
CF_EXPORT CFIndex CFStringGetHyphenationLocationBeforeIndex(CFStringRef string, CFIndex location, CFRange limit,
                                                            CFOptionFlags options, CFLocaleRef locale,
                                                            UTF32Char *hyphen);

/* Surrogates: UTF-16's units for the characters past U+FFFF. A pair has ten
 * bits of the character's distance from there in each unit. */
CF_INLINE Boolean CFStringIsSurrogateHighCharacter(UniChar unit) { return unit >> 10 == 0x36; }
CF_INLINE Boolean CFStringIsSurrogateLowCharacter(UniChar unit) { return unit >> 10 == 0x37; }

CF_INLINE UTF32Char CFStringGetLongCharacterForSurrogatePair(UniChar high, UniChar low) {
    return 0x10000 + ((UTF32Char)high - 0xD800) * 0x400 + ((UTF32Char)low - 0xDC00);
}

/* True, and two units, if the character needs a pair; otherwise the first
 * unit is the character.
 * QUIRK: what is past the end of Unicode has no pair and gives its low 16
 * bits, and the units may be null. Observed on macOS 27.0; Sysroot/Tests/foundation.m. */
CF_INLINE Boolean CFStringGetSurrogatePairForLongCharacter(UTF32Char character, UniChar *surrogates) {
    const Boolean pair = character >= 0x10000 && character <= 0x10FFFF;
    if (surrogates != NULL && pair) {
        const UTF32Char distance = character - 0x10000;
        surrogates[0] = (UniChar)(0xD800 + distance / 0x400);
        surrogates[1] = (UniChar)(0xDC00 + distance % 0x400);
    } else if (surrogates != NULL) {
        surrogates[0] = (UniChar)character;
    }
    return pair;
}

/*
 * Reading a range one character after another without a call for each. A
 * string's own storage is used where it can be had. Otherwise the range is
 * read in blocks of 64 characters, counted from its start, and the block
 * last read is kept.
 */
typedef struct {
    UniChar buffer[64];
    CFStringRef theString;
    const UniChar *directUniCharBuffer;
    const char *directCStringBuffer;
    CFRange rangeToBuffer;
    CFIndex bufferedRangeStart;
    CFIndex bufferedRangeEnd;
} CFStringInlineBuffer;

CF_INLINE void CFStringInitInlineBuffer(CFStringRef string, CFStringInlineBuffer *reader, CFRange range) {
    reader->theString = string;
    reader->rangeToBuffer = range;
    reader->bufferedRangeStart = 0;
    reader->bufferedRangeEnd = 0;
    reader->directCStringBuffer = NULL;
    reader->directUniCharBuffer = CFStringGetCharactersPtr(string);
    if (reader->directUniCharBuffer == NULL) {
        reader->directCStringBuffer = CFStringGetCStringPtr(string, kCFStringEncodingASCII);
    }
}

/* The character at a position in the range, or 0 outside it. */
CF_INLINE UniChar CFStringGetCharacterFromInlineBuffer(CFStringInlineBuffer *reader, CFIndex index) {
    const CFIndex first = reader->rangeToBuffer.location;
    const CFIndex length = reader->rangeToBuffer.length;
    UniChar character = 0;
    if (index >= 0 && index < length) {
        if (reader->directUniCharBuffer != NULL) {
            character = reader->directUniCharBuffer[first + index];
        } else if (reader->directCStringBuffer != NULL) {
            character = (unsigned char)reader->directCStringBuffer[first + index];
        } else {
            const CFIndex size = sizeof reader->buffer / sizeof *reader->buffer;
            const CFIndex place = index % size;
            const CFIndex block = index - place;
            /* The last block may be short. None is kept before the first
             * read: its end is 0, and no block ends there. */
            const CFIndex end = length - block < size ? length : block + size;
            if (reader->bufferedRangeStart != block || reader->bufferedRangeEnd != end) {
                CFStringGetCharacters(reader->theString, CFRangeMake(first + block, end - block), reader->buffer);
                reader->bufferedRangeStart = block;
                reader->bufferedRangeEnd = end;
            }
            character = reader->buffer[place];
        }
    }
    return character;
}

/* A description of an object, or of a string's storage, on standard error. */
CF_EXPORT void CFShow(CFTypeRef object);
CF_EXPORT void CFShowStr(CFStringRef string);

CF_IMPLICIT_BRIDGING_DISABLED
CF_EXTERN_C_END

#endif
