/// Archiving and unarchiving HIObjects to and from data.
#ifndef __HIARCHIVE__
#define __HIARCHIVE__

#include <HIToolbox/HIToolboxDependencies.h>
#include <HIToolbox/HIObject.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The opaque struct behind an HI archive ref reference.
struct OpaqueHIArchiveRef;

/// An opaque reference to an HI archive.
typedef struct OpaqueHIArchiveRef *HIArchiveRef;

/// Hi archive values.
enum {
    /// Error: hi archive type mismatch.
    hiArchiveTypeMismatchErr = -6780,
    /// Error: hi archive key not available.
    hiArchiveKeyNotAvailableErr = -6781,
    /// Error: hi archive encoding complete.
    hiArchiveEncodingCompleteErr = -6782,
    /// Error: hi archive HI object ignores archiving.
    hiArchiveHIObjectIgnoresArchivingErr = -6783
};

/// HI archive values.
enum {
    /// HI archive: decode superclass for unregistered objects.
    kHIArchiveDecodeSuperclassForUnregisteredObjects = (1 << 0),
    /// HI archive: decoding for editor.
    kHIArchiveDecodingForEditor = (1 << 1)
};

#if !__LP64__
/// The Core Foundation type of every HIArchiveRef.
extern CFTypeID HIArchiveGetTypeID(void);

/// Makes an empty archive to write, which the caller releases.
extern OSStatus HIArchiveCreateForEncoding(HIArchiveRef *outEncoder);

/// Stores a Boolean under a key.
extern OSStatus HIArchiveEncodeBoolean(HIArchiveRef inEncoder, CFStringRef inKey, Boolean inBoolean);

/// Stores a number of a given type under a key.
extern OSStatus HIArchiveEncodeNumber(HIArchiveRef inEncoder, CFStringRef inKey, CFNumberType inNumberType, const void *inNumberValue);

/// Stores property list data under a key, or an HIObject, which is sent the encode event.
extern OSStatus HIArchiveEncodeCFType(HIArchiveRef inEncoder, CFStringRef inKey, CFTypeRef inCFType);

/// Gives the archive as data, which the caller releases, and closes it to more writing.
extern OSStatus HIArchiveCopyEncodedData(HIArchiveRef inEncoder, CFDataRef *outData);

/// Makes an archive to read from data, which the caller releases.
extern OSStatus HIArchiveCreateForDecoding(CFDataRef inData, OptionBits inOptions, HIArchiveRef *outDecoder);

/// Reads the Boolean under a key.
extern OSStatus HIArchiveDecodeBoolean(HIArchiveRef inDecoder, CFStringRef inKey, Boolean *outBoolean);

/// Reads the number under a key, converted to a given type.
extern OSStatus HIArchiveDecodeNumber(HIArchiveRef inDecoder, CFStringRef inKey, CFNumberType inNumberType, void *outNumberValue);

/// Reads the data under a key, or makes its HIObject, which can read the archive as it is initialized. The caller releases it.
extern OSStatus HIArchiveCopyDecodedCFType(HIArchiveRef inDecoder, CFStringRef inKey, CFTypeRef *outCFType);
#endif /* !__LP64__ */

#ifdef __cplusplus
}
#endif

#endif /* __HIARCHIVE__ */
