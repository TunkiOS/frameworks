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

#ifdef __cplusplus
}
#endif

#endif /* __HIARCHIVE__ */
