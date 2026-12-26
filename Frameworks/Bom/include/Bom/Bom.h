// Bom is a private framework: Apple publishes no header for it. The names are those that its library exports, and what they take and
// give was observed on macOS 27.0 (see the README).
#pragma once
#include <CoreFoundation/CoreFoundation.h>
#include <stdint.h>
#include <sys/types.h>

CF_EXTERN_C_BEGIN

/// Copies files, folders, and what is in archives.
typedef struct _BOMCopier *BOMCopierRef;

/// What an item is.
typedef CF_ENUM(int32_t, BOMCopierItemType) {
    kBOMCopierItemFile = 1,
    kBOMCopierItemDirectory = 2,
    kBOMCopierItemSymbolicLink = 3,
};

/// What a function of the program wants to happen. Others than these mean that the copy goes on.
typedef CF_ENUM(int32_t, BOMCopierAnswer) {
    kBOMCopierContinue = 0,
    /// Leave the item out, or, for an error, let it pass.
    kBOMCopierSkip = 1,
    /// End the copy.
    kBOMCopierStop = 2,
};

/// An item is next, with its path from the source on, and its size.
typedef int32_t (*BOMCopierCopyFileStartedHandler)(BOMCopierRef copier, const char *path, int32_t type, off_t size);
/// An item is done.
typedef void (*BOMCopierCopyFileFinishedHandler)(BOMCopierRef copier, const char *path, int32_t type, off_t size);
/// More of a file was written: how much there is, and how much of that is new.
typedef void (*BOMCopierCopyFileUpdateHandler)(BOMCopierRef copier, const char *path, off_t written, off_t added);
/// The copy ended because of something that has no file.
typedef void (*BOMCopierFatalErrorHandler)(BOMCopierRef copier, const char *message);
/// The copy ended because of a file.
typedef void (*BOMCopierFatalFileErrorHandler)(BOMCopierRef copier, const char *path, int32_t error);
/// A folder is where another item should go, or the other way around. `BOMCopierFileErrorHandler` follows.
typedef int32_t (*BOMCopierFileConflictErrorHandler)(BOMCopierRef copier, const char *path, int32_t existingType, int32_t type);
/// An item can't be copied, for a reason that is an `errno`.
typedef int32_t (*BOMCopierFileErrorHandler)(BOMCopierRef copier, const char *path, int32_t error);

/// Makes a copier.
CF_EXPORT BOMCopierRef BOMCopierNew(void);
/// Frees a copier.
CF_EXPORT void BOMCopierFree(BOMCopierRef copier);

/// Keeps something of the program's with a copier.
CF_EXPORT void BOMCopierSetUserData(BOMCopierRef copier, void *data);
/// What the program keeps with a copier.
CF_EXPORT void *BOMCopierUserData(BOMCopierRef copier);

CF_EXPORT void BOMCopierSetCopyFileStartedHandler(BOMCopierRef copier, BOMCopierCopyFileStartedHandler handler);
CF_EXPORT void BOMCopierSetCopyFileFinishedHandler(BOMCopierRef copier, BOMCopierCopyFileFinishedHandler handler);
CF_EXPORT void BOMCopierSetCopyFileUpdateHandler(BOMCopierRef copier, BOMCopierCopyFileUpdateHandler handler);
CF_EXPORT void BOMCopierSetFatalErrorHandler(BOMCopierRef copier, BOMCopierFatalErrorHandler handler);
CF_EXPORT void BOMCopierSetFatalFileErrorHandler(BOMCopierRef copier, BOMCopierFatalFileErrorHandler handler);
CF_EXPORT void BOMCopierSetFileConflictErrorHandler(BOMCopierRef copier, BOMCopierFileConflictErrorHandler handler);
CF_EXPORT void BOMCopierSetFileErrorHandler(BOMCopierRef copier, BOMCopierFileErrorHandler handler);

/// Copies a file or a folder. Gives 0, 1 if something is missing, or 2 if the copy was ended.
CF_EXPORT int32_t BOMCopierCopy(BOMCopierRef copier, const char *source, const char *destination);
/// `BOMCopierCopy` with a dictionary that says how: "extractPKZip" and "extractCPIO" unpack an archive into a folder, and
/// "copyExtendedAttributes" copies those too.
CF_EXPORT int32_t BOMCopierCopyWithOptions(BOMCopierRef copier, const char *source, const char *destination, CFDictionaryRef options);
/// Ends the copy that is going on. Any thread may call it, and the program's functions too.
CF_EXPORT void BOMCopierCancelCopy(BOMCopierRef copier);
/// How many items an archive has. Gives 0, or the reason why it can't be read.
CF_EXPORT int32_t BOMCopierCountFilesInArchive(BOMCopierRef copier, const char *archive, uint64_t *count, CFDictionaryRef options);

CF_EXTERN_C_END
