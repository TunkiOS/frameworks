/* Earlier versions of a file, and versions in conflict. See NSFileVersion in
 * Apple's Foundation documentation. */
#ifndef _SYSROOT_NS_FILEVERSION_H
#define _SYSROOT_NS_FILEVERSION_H

#include <Foundation/NSObject.h>

@class NSArray<ObjectType>, NSDate, NSError, NSPersonNameComponents, NSString, NSURL;

NS_ASSUME_NONNULL_BEGIN

/* The file given is moved into the version, not copied, */
typedef NS_OPTIONS(NSUInteger, NSFileVersionAddingOptions) {
    NSFileVersionAddingByMoving = 1UL << 0
} NS_SWIFT_NAME(NSFileVersion.AddingOptions);
/* or the version's file into the place of the current one. */
typedef NS_OPTIONS(NSUInteger, NSFileVersionReplacingOptions) {
    NSFileVersionReplacingByMoving = 1UL << 0
} NS_SWIFT_NAME(NSFileVersion.ReplacingOptions);

FOUNDATION_EXPORT
@interface NSFileVersion : NSObject

/* Finding versions of the file at a URL. */
+ (nullable NSFileVersion *)currentVersionOfItemAtURL:(NSURL *)url;
+ (nullable NSArray<NSFileVersion *> *)otherVersionsOfItemAtURL:(NSURL *)url;
+ (nullable NSArray<NSFileVersion *> *)unresolvedConflictVersionsOfItemAtURL:(NSURL *)url;
+ (nullable NSFileVersion *)versionOfItemAtURL:(NSURL *)url forPersistentIdentifier:(id)identifier
    NS_SWIFT_NAME(version(itemAt:forPersistentIdentifier:));
/* Those on a server, which may have to be downloaded. */
+ (void)getNonlocalVersionsOfItemAtURL:(NSURL *)url
                     completionHandler:(void (NS_SWIFT_SENDABLE ^)(NSArray<NSFileVersion *> *_Nullable versions, NSError *_Nullable error))done;

/* Adding one, from a file that may be made in the directory given here. */
+ (nullable NSFileVersion *)addVersionOfItemAtURL:(NSURL *)url
                                withContentsOfURL:(NSURL *)contents
                                          options:(NSFileVersionAddingOptions)options
                                            error:(NSError **)error;
+ (NSURL *)temporaryDirectoryURLForNewVersionOfItemAtURL:(NSURL *)url;

/* What is known of it. */
@property (readonly, copy) NSURL *URL;
@property (nullable, readonly, copy) NSString *localizedName;
@property (nullable, readonly, copy) NSString *localizedNameOfSavingComputer;
@property (nullable, readonly, copy) NSPersonNameComponents *originatorNameComponents;
@property (nullable, readonly, copy) NSDate *modificationDate;
@property (readonly, retain) id<NSCoding> persistentIdentifier;
@property (readonly) BOOL hasLocalContents;
@property (readonly) BOOL hasThumbnail;

/* A conflict stays until someone marks it as resolved. */
@property (readonly, getter=isConflict) BOOL conflict;
@property (getter=isResolved) BOOL resolved;
/* May the system delete it for room? */
@property (getter=isDiscardable) BOOL discardable;

- (nullable NSURL *)replaceItemAtURL:(NSURL *)url
                             options:(NSFileVersionReplacingOptions)options
                               error:(NSError **)error;
- (BOOL)removeAndReturnError:(NSError **)error;
+ (BOOL)removeOtherVersionsOfItemAtURL:(NSURL *)url error:(NSError **)error;

@end

NS_ASSUME_NONNULL_END

#endif
