/* Sets of Unicode characters. See "CFCharacterSet" and "CFMutableCharacterSet"
 * in Apple's Core Foundation documentation. */
#ifndef _SYSROOT_CF_CHARACTERSET_H
#define _SYSROOT_CF_CHARACTERSET_H

#include <CoreFoundation/CFBase.h>
#include <CoreFoundation/CFData.h>

CF_EXTERN_C_BEGIN
CF_IMPLICIT_BRIDGING_ENABLED

struct CF_BRIDGED_TYPE(NSCharacterSet) CF_BRIDGED_MUTABLE_TYPE(NSMutableCharacterSet) __CFCharacterSet;
typedef const struct __CFCharacterSet *CFCharacterSetRef;
typedef struct __CFCharacterSet *CFMutableCharacterSetRef;

/* The sets that exist already, most by Unicode's general category. */
typedef CF_ENUM(CFIndex, CFCharacterSetPredefinedSet) {
    kCFCharacterSetControl = 1,
    kCFCharacterSetWhitespace = 2,
    kCFCharacterSetWhitespaceAndNewline = 3,
    kCFCharacterSetNewline = 15,
    kCFCharacterSetDecimalDigit = 4,
    kCFCharacterSetLetter = 5,
    kCFCharacterSetLowercaseLetter = 6,
    kCFCharacterSetUppercaseLetter = 7,
    kCFCharacterSetCapitalizedLetter = 13,
    kCFCharacterSetAlphaNumeric = 10,
    kCFCharacterSetNonBase = 8,
    kCFCharacterSetDecomposable = 9,
    kCFCharacterSetPunctuation = 11,
    kCFCharacterSetSymbol = 14,
    kCFCharacterSetIllegal = 12
};

CF_EXPORT CFTypeID CFCharacterSetGetTypeID(void);

/* Making sets. A bitmap has 8192 bytes for the first plane and, for each
 * further one, its number and as many again. */
CF_EXPORT CFCharacterSetRef CFCharacterSetGetPredefined(CFCharacterSetPredefinedSet identifier);
CF_EXPORT CFCharacterSetRef CFCharacterSetCreateWithCharactersInRange(CFAllocatorRef allocator, CFRange range);
CF_EXPORT CFCharacterSetRef CFCharacterSetCreateWithCharactersInString(CFAllocatorRef allocator, CFStringRef string);
CF_EXPORT CFCharacterSetRef CFCharacterSetCreateWithBitmapRepresentation(CFAllocatorRef allocator, CFDataRef bitmap);
CF_EXPORT CFCharacterSetRef CFCharacterSetCreateInvertedSet(CFAllocatorRef allocator, CFCharacterSetRef set);
CF_EXPORT CFCharacterSetRef CFCharacterSetCreateCopy(CFAllocatorRef allocator, CFCharacterSetRef set);
CF_EXPORT CFMutableCharacterSetRef CFCharacterSetCreateMutable(CFAllocatorRef allocator);
CF_EXPORT CFMutableCharacterSetRef CFCharacterSetCreateMutableCopy(CFAllocatorRef allocator, CFCharacterSetRef set);

/* Asking. A long character is a whole one, not a UTF-16 unit. */
CF_EXPORT Boolean CFCharacterSetIsCharacterMember(CFCharacterSetRef set, UniChar character);
CF_EXPORT Boolean CFCharacterSetIsLongCharacterMember(CFCharacterSetRef set, UTF32Char character);
CF_EXPORT Boolean CFCharacterSetHasMemberInPlane(CFCharacterSetRef set, CFIndex plane);
CF_EXPORT Boolean CFCharacterSetIsSupersetOfSet(CFCharacterSetRef set, CFCharacterSetRef part);
CF_EXPORT CFDataRef CFCharacterSetCreateBitmapRepresentation(CFAllocatorRef allocator, CFCharacterSetRef set);

/* Changing. */
CF_EXPORT void CFCharacterSetAddCharactersInRange(CFMutableCharacterSetRef set, CFRange range);
CF_EXPORT void CFCharacterSetAddCharactersInString(CFMutableCharacterSetRef set, CFStringRef string);
CF_EXPORT void CFCharacterSetRemoveCharactersInRange(CFMutableCharacterSetRef set, CFRange range);
CF_EXPORT void CFCharacterSetRemoveCharactersInString(CFMutableCharacterSetRef set, CFStringRef string);
CF_EXPORT void CFCharacterSetUnion(CFMutableCharacterSetRef set, CFCharacterSetRef other);
CF_EXPORT void CFCharacterSetIntersect(CFMutableCharacterSetRef set, CFCharacterSetRef other);
CF_EXPORT void CFCharacterSetInvert(CFMutableCharacterSetRef set);

CF_IMPLICIT_BRIDGING_DISABLED
CF_EXTERN_C_END

#endif
