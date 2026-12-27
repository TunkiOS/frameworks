/* Addresses of files and of things elsewhere, by their parts as RFC 3986
 * names them. See NSURL, NSURLComponents and NSURLQueryItem in Apple's
 * Foundation documentation. */
#ifndef _SYSROOT_NS_URL_H
#define _SYSROOT_NS_URL_H

#include <CoreFoundation/CFURL.h>
#include <Foundation/NSCharacterSet.h>
#include <Foundation/NSObject.h>
#include <Foundation/NSRange.h>

@class NSArray<ObjectType>, NSData, NSDictionary<KeyType, ObjectType>, NSError, NSNumber, NSString;

NS_ASSUME_NONNULL_BEGIN

/* What the file system knows of a file: the keys of its resource values. */
typedef NSString *NSURLResourceKey NS_TYPED_EXTENSIBLE_ENUM NS_SWIFT_NAME(URLResourceKey);

/* Its name, place and kind. */
FOUNDATION_EXPORT const NSURLResourceKey NSURLNameKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLLocalizedNameKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLPathKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLCanonicalPathKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLParentDirectoryURLKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLTypeIdentifierKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLContentTypeKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLFileResourceTypeKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLFileResourceIdentifierKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLFileContentIdentifierKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLLinkCountKey;

/* Numbers that are true or false. */
FOUNDATION_EXPORT const NSURLResourceKey NSURLIsRegularFileKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLIsDirectoryKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLIsSymbolicLinkKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLIsAliasFileKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLIsVolumeKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLIsPackageKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLIsApplicationKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLIsHiddenKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLHasHiddenExtensionKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLIsReadableKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLIsWritableKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLIsExecutableKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLIsUserImmutableKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLIsSystemImmutableKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLIsExcludedFromBackupKey;

/* Dates. */
FOUNDATION_EXPORT const NSURLResourceKey NSURLCreationDateKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLContentAccessDateKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLContentModificationDateKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLAttributeModificationDateKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLAddedToDirectoryDateKey;

/* Sizes in bytes: of the data, on the disk, and with what belongs to the
 * file besides its data. */
FOUNDATION_EXPORT const NSURLResourceKey NSURLFileSizeKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLFileAllocatedSizeKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLTotalFileSizeKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLTotalFileAllocatedSizeKey;

/* Pictures of the file, by size. */
typedef NSString *NSURLThumbnailDictionaryItem NS_TYPED_EXTENSIBLE_ENUM NS_SWIFT_NAME(URLThumbnailDictionaryItem);
FOUNDATION_EXPORT const NSURLResourceKey NSURLThumbnailDictionaryKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLThumbnailKey;
FOUNDATION_EXPORT const NSURLThumbnailDictionaryItem NSThumbnail1024x1024SizeKey;

/* A file kept in iCloud: whether it is, how its copies stand, */
FOUNDATION_EXPORT const NSURLResourceKey NSURLIsUbiquitousItemKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLUbiquitousItemHasUnresolvedConflictsKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLUbiquitousItemIsDownloadingKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLUbiquitousItemIsUploadedKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLUbiquitousItemIsUploadingKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLUbiquitousItemDownloadingErrorKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLUbiquitousItemUploadingErrorKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLUbiquitousItemDownloadingStatusKey;
/* with whom it is shared, */
FOUNDATION_EXPORT const NSURLResourceKey NSURLUbiquitousItemIsSharedKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLUbiquitousSharedItemOwnerNameComponentsKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLUbiquitousSharedItemMostRecentEditorNameComponentsKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLUbiquitousSharedItemCurrentUserRoleKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLUbiquitousSharedItemCurrentUserPermissionsKey;
/* and the values of those that are neither numbers nor names. */
typedef NSString *NSURLUbiquitousItemDownloadingStatus NS_TYPED_ENUM NS_SWIFT_NAME(URLUbiquitousItemDownloadingStatus);
FOUNDATION_EXPORT const NSURLUbiquitousItemDownloadingStatus NSURLUbiquitousItemDownloadingStatusNotDownloaded;
FOUNDATION_EXPORT const NSURLUbiquitousItemDownloadingStatus NSURLUbiquitousItemDownloadingStatusDownloaded;
FOUNDATION_EXPORT const NSURLUbiquitousItemDownloadingStatus NSURLUbiquitousItemDownloadingStatusCurrent;
typedef NSString *NSURLUbiquitousSharedItemRole NS_TYPED_ENUM NS_SWIFT_NAME(URLUbiquitousSharedItemRole);
FOUNDATION_EXPORT const NSURLUbiquitousSharedItemRole NSURLUbiquitousSharedItemRoleOwner;
FOUNDATION_EXPORT const NSURLUbiquitousSharedItemRole NSURLUbiquitousSharedItemRoleParticipant;
typedef NSString *NSURLUbiquitousSharedItemPermissions NS_TYPED_ENUM NS_SWIFT_NAME(URLUbiquitousSharedItemPermissions);
FOUNDATION_EXPORT const NSURLUbiquitousSharedItemPermissions NSURLUbiquitousSharedItemPermissionsReadOnly;
FOUNDATION_EXPORT const NSURLUbiquitousSharedItemPermissions NSURLUbiquitousSharedItemPermissionsReadWrite;

/* The volume the file is on. */
FOUNDATION_EXPORT const NSURLResourceKey NSURLVolumeURLKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLVolumeNameKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLVolumeIdentifierKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLVolumeTotalCapacityKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLVolumeAvailableCapacityKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLVolumeAvailableCapacityForImportantUsageKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLVolumeLocalizedFormatDescriptionKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLVolumeResourceCountKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLVolumeSupportsPersistentIDsKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLVolumeSupportsSymbolicLinksKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLVolumeSupportsHardLinksKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLVolumeSupportsJournalingKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLVolumeIsJournalingKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLVolumeSupportsSparseFilesKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLVolumeSupportsZeroRunsKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLVolumeSupportsCaseSensitiveNamesKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLVolumeSupportsCasePreservedNamesKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLVolumeSupportsRootDirectoryDatesKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLVolumeSupportsVolumeSizesKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLVolumeSupportsRenamingKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLVolumeSupportsAdvisoryFileLockingKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLVolumeSupportsExtendedSecurityKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLVolumeIsBrowsableKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLVolumeMaximumFileSizeKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLVolumeIsEjectableKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLVolumeIsRemovableKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLVolumeIsInternalKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLVolumeIsAutomountedKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLVolumeIsLocalKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLVolumeIsReadOnlyKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLVolumeCreationDateKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLVolumeURLForRemountingKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLVolumeUUIDStringKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLVolumeLocalizedNameKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLVolumeIsEncryptedKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLVolumeIsRootFileSystemKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLVolumeSupportsCompressionKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLVolumeSupportsFileCloningKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLVolumeSupportsSwapRenamingKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLVolumeSupportsExclusiveRenamingKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLVolumeSupportsImmutableFilesKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLVolumeSupportsAccessPermissionsKey;
API_AVAILABLE_BEGIN(macos(11.0))
FOUNDATION_EXPORT const NSURLResourceKey NSURLVolumeSupportsFileProtectionKey;
API_AVAILABLE_END
FOUNDATION_EXPORT const NSURLResourceKey NSURLVolumeAvailableCapacityForOpportunisticUsageKey;
API_AVAILABLE_BEGIN(macos(13.3))
FOUNDATION_EXPORT const NSURLResourceKey NSURLVolumeTypeNameKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLVolumeSubtypeKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLVolumeMountFromLocationKey;
API_AVAILABLE_END

/* More about the file itself, and about a copy of it that a service keeps. */
FOUNDATION_EXPORT const NSURLResourceKey NSURLKeysOfUnsetValuesKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLApplicationIsScriptableKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLLocalizedTypeDescriptionKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLLabelNumberKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLLabelColorKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLLocalizedLabelKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLEffectiveIconKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLCustomIconKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLPreferredIOBlockSizeKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLFileSecurityKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLTagNamesKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLIsMountTriggerKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLGenerationIdentifierKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLDocumentIdentifierKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLQuarantinePropertiesKey;
API_AVAILABLE_BEGIN(macos(13.3))
FOUNDATION_EXPORT const NSURLResourceKey NSURLFileIdentifierKey;
API_AVAILABLE_END
API_AVAILABLE_BEGIN(macos(11.0))
FOUNDATION_EXPORT const NSURLResourceKey NSURLMayShareFileContentKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLMayHaveExtendedAttributesKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLIsPurgeableKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLIsSparseKey;
API_AVAILABLE_END
FOUNDATION_EXPORT const NSURLResourceKey NSURLFileProtectionKey;
API_AVAILABLE_BEGIN(macos(14.0))
FOUNDATION_EXPORT const NSURLResourceKey NSURLDirectoryEntryCountKey;
API_AVAILABLE_END
FOUNDATION_EXPORT const NSURLResourceKey NSURLUbiquitousItemDownloadRequestedKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLUbiquitousItemContainerDisplayNameKey;
API_AVAILABLE_BEGIN(macos(11.3))
FOUNDATION_EXPORT const NSURLResourceKey NSURLUbiquitousItemIsExcludedFromSyncKey;
API_AVAILABLE_END
API_AVAILABLE_BEGIN(macos(26.0))
FOUNDATION_EXPORT const NSURLResourceKey NSURLUbiquitousItemSupportedSyncControlsKey;
FOUNDATION_EXPORT const NSURLResourceKey NSURLUbiquitousItemIsSyncPausedKey;
API_AVAILABLE_END

/* A bookmark finds its file again after it has moved. How one is made, */
typedef NS_OPTIONS(NSUInteger, NSURLBookmarkCreationOptions) {
    NSURLBookmarkCreationMinimalBookmark = 1UL << 9,
    NSURLBookmarkCreationSuitableForBookmarkFile = 1UL << 10,
    NSURLBookmarkCreationWithSecurityScope = 1UL << 11,
    NSURLBookmarkCreationSecurityScopeAllowOnlyReadAccess = 1UL << 12,
    NSURLBookmarkCreationWithoutImplicitSecurityScope = 1UL << 29
} NS_SWIFT_NAME(NSURL.BookmarkCreationOptions);

/* and how its file is found. */
typedef NS_OPTIONS(NSUInteger, NSURLBookmarkResolutionOptions) {
    NSURLBookmarkResolutionWithoutUI = 1UL << 8,
    NSURLBookmarkResolutionWithoutMounting = 1UL << 9,
    NSURLBookmarkResolutionWithSecurityScope = 1UL << 10,
    NSURLBookmarkResolutionWithoutImplicitStartAccessing = 1UL << 15
} NS_SWIFT_NAME(NSURL.BookmarkResolutionOptions);

/* Options of writing one to a file: there are none, and zero says so. */
typedef NSUInteger NSURLBookmarkFileCreationOptions NS_SWIFT_NAME(NSURL.BookmarkFileCreationOptions);

FOUNDATION_EXPORT NS_SWIFT_SENDABLE __attribute__((__swift_bridge__("URL")))
@interface NSURL : NSObject <NSSecureCoding, NSCopying>

/* From a string, against another URL when the string is relative. Null if
 * it is not a URL. */
- (nullable instancetype)initWithString:(NSString *)string;
- (nullable instancetype)initWithString:(NSString *)string relativeToURL:(nullable NSURL *)base NS_DESIGNATED_INITIALIZER;
+ (nullable instancetype)URLWithString:(NSString *)string;
+ (nullable instancetype)URLWithString:(NSString *)string relativeToURL:(nullable NSURL *)base;

/* From the path of a file. */
- (instancetype)initFileURLWithPath:(NSString *)path NS_DESIGNATED_INITIALIZER;
- (instancetype)initFileURLWithPath:(NSString *)path isDirectory:(BOOL)directory NS_DESIGNATED_INITIALIZER;
- (instancetype)initFileURLWithPath:(NSString *)path relativeToURL:(nullable NSURL *)base NS_DESIGNATED_INITIALIZER;
- (instancetype)initFileURLWithPath:(NSString *)path
                        isDirectory:(BOOL)directory
                      relativeToURL:(nullable NSURL *)base NS_DESIGNATED_INITIALIZER;
- (instancetype)initFileURLWithFileSystemRepresentation:(const char *)path
                                            isDirectory:(BOOL)directory
                                          relativeToURL:(nullable NSURL *)base NS_DESIGNATED_INITIALIZER;
+ (NSURL *)fileURLWithPath:(NSString *)path;
+ (NSURL *)fileURLWithPath:(NSString *)path isDirectory:(BOOL)directory;
+ (NSURL *)fileURLWithPath:(NSString *)path relativeToURL:(nullable NSURL *)base;
+ (NSURL *)fileURLWithPath:(NSString *)path isDirectory:(BOOL)directory relativeToURL:(nullable NSURL *)base;
+ (NSURL *)fileURLWithFileSystemRepresentation:(const char *)path
                                   isDirectory:(BOOL)directory
                                 relativeToURL:(nullable NSURL *)base;

/* From the bytes of its string, which need not be in any encoding. */
- (instancetype)initWithDataRepresentation:(NSData *)data relativeToURL:(nullable NSURL *)base NS_DESIGNATED_INITIALIZER;
- (instancetype)initAbsoluteURLWithDataRepresentation:(NSData *)data
                                        relativeToURL:(nullable NSURL *)base NS_DESIGNATED_INITIALIZER;
+ (NSURL *)URLWithDataRepresentation:(NSData *)data relativeToURL:(nullable NSURL *)base;
+ (NSURL *)absoluteURLWithDataRepresentation:(NSData *)data relativeToURL:(nullable NSURL *)base;
@property (readonly, copy) NSData *dataRepresentation;

/* The whole, and what it was made from. */
@property (nullable, readonly, copy) NSString *absoluteString;
@property (nullable, readonly, copy) NSURL *absoluteURL __attribute__((__swift_name__("absoluteURL")));
@property (readonly, copy) NSString *relativeString;
@property (nullable, readonly, copy) NSURL *baseURL __attribute__((__swift_name__("baseURL")));

/* The parts. The user, host and path are percent-decoded; the password,
 * query and fragment are as written. */
@property (nullable, readonly, copy) NSString *scheme;
@property (nullable, readonly, copy) NSString *resourceSpecifier;
@property (nullable, readonly, copy) NSString *user;
@property (nullable, readonly, copy) NSString *password;
@property (nullable, readonly, copy) NSString *host;
@property (nullable, readonly, copy) NSNumber *port;
@property (nullable, readonly, copy) NSString *path;
@property (nullable, readonly, copy) NSString *relativePath;
@property (nullable, readonly, copy) NSString *query;
@property (nullable, readonly, copy) NSString *fragment;
@property (readonly) BOOL hasDirectoryPath;
@property (nullable, readonly, copy) NSURL *standardizedURL;

/* The file's path, as the system's calls take it. */
@property (readonly, getter=isFileURL) BOOL fileURL;
@property (readonly) const char *fileSystemRepresentation NS_RETURNS_INNER_POINTER;
- (BOOL)getFileSystemRepresentation:(char *)buffer maxLength:(NSUInteger)size;

/* URLs by file number rather than by path. */
- (BOOL)isFileReferenceURL;
- (nullable NSURL *)fileReferenceURL NS_SWIFT_NAME(fileReferenceURL());
@property (nullable, readonly, copy) NSURL *filePathURL __attribute__((__swift_name__("filePathURL")));

/* Resource values, read once and kept until the run loop turns. */
- (BOOL)getResourceValue:(out id _Nullable *_Nonnull)value
                  forKey:(NSURLResourceKey)key
                   error:(out NSError **)error;
- (nullable NSDictionary<NSURLResourceKey, id> *)resourceValuesForKeys:(NSArray<NSURLResourceKey> *)keys
                                                                 error:(NSError **)error;
- (BOOL)setResourceValue:(nullable id)value forKey:(NSURLResourceKey)key error:(NSError **)error;
- (BOOL)setResourceValues:(NSDictionary<NSURLResourceKey, id> *)values error:(NSError **)error;
- (void)setTemporaryResourceValue:(nullable NS_SWIFT_SENDABLE id)value forKey:(NSURLResourceKey)key;
- (void)removeCachedResourceValueForKey:(NSURLResourceKey)key;
- (void)removeAllCachedResourceValues;

/* Bookmarks. */
- (nullable NSData *)bookmarkDataWithOptions:(NSURLBookmarkCreationOptions)options
              includingResourceValuesForKeys:(nullable NSArray<NSURLResourceKey> *)keys
                               relativeToURL:(nullable NSURL *)base
                                       error:(NSError **)error;
- (nullable instancetype)initByResolvingBookmarkData:(NSData *)bookmark
                                             options:(NSURLBookmarkResolutionOptions)options
                                       relativeToURL:(nullable NSURL *)base
                                 bookmarkDataIsStale:(BOOL *_Nullable)stale
                                               error:(NSError **)error
    NS_SWIFT_NAME(init(resolvingBookmarkData:options:relativeTo:bookmarkDataIsStale:));
/* A file can hold a bookmark, as an alias does. */
+ (nullable NSData *)bookmarkDataWithContentsOfURL:(NSURL *)file error:(NSError **)error;
+ (BOOL)writeBookmarkData:(NSData *)bookmark
                    toURL:(NSURL *)file
                  options:(NSURLBookmarkFileCreationOptions)options
                    error:(NSError **)error;
+ (nullable instancetype)URLByResolvingBookmarkData:(NSData *)bookmark
                                            options:(NSURLBookmarkResolutionOptions)options
                                      relativeToURL:(nullable NSURL *)base
                                bookmarkDataIsStale:(BOOL *_Nullable)stale
                                              error:(NSError **)error
    NS_SWIFT_NAME(init(resolvingBookmarkData:options:relativeTo:bookmarkDataIsStale:));

/* Files outside the sandbox that the person using the app chose. */
- (BOOL)startAccessingSecurityScopedResource;
- (void)stopAccessingSecurityScopedResource;

@end

/* The path a component at a time. */
@interface NSURL (NSURLPathUtilities)

+ (nullable NSURL *)fileURLWithPathComponents:(NSArray<NSString *> *)components;
@property (nullable, readonly, copy) NSArray<NSString *> *pathComponents;
@property (nullable, readonly, copy) NSString *lastPathComponent;
@property (nullable, readonly, copy) NSString *pathExtension;

- (nullable NSURL *)URLByAppendingPathComponent:(NSString *)component;
- (nullable NSURL *)URLByAppendingPathComponent:(NSString *)component isDirectory:(BOOL)directory;
- (nullable NSURL *)URLByAppendingPathExtension:(NSString *)extension;
@property (nullable, readonly, copy) NSURL *URLByDeletingLastPathComponent;
@property (nullable, readonly, copy) NSURL *URLByDeletingPathExtension;
@property (nullable, readonly, copy) NSURL *URLByStandardizingPath;
@property (nullable, readonly, copy) NSURL *URLByResolvingSymlinksInPath;

/* Is the file there? */
- (BOOL)checkResourceIsReachableAndReturnError:(NSError **)error NS_SWIFT_NOTHROW;

@end

/* A name and a value of a query. */
FOUNDATION_EXPORT NS_SWIFT_SENDABLE __attribute__((__swift_bridge__("URLQueryItem")))
@interface NSURLQueryItem : NSObject <NSSecureCoding, NSCopying>

- (instancetype)initWithName:(NSString *)name value:(nullable NSString *)value NS_DESIGNATED_INITIALIZER;
+ (instancetype)queryItemWithName:(NSString *)name value:(nullable NSString *)value;
@property (readonly) NSString *name;
@property (nullable, readonly) NSString *value;

@end

/* A URL taken apart, to change a part and put it together again. */
FOUNDATION_EXPORT __attribute__((__swift_bridge__("URLComponents")))
@interface NSURLComponents : NSObject <NSCopying>

- (instancetype)init;
- (nullable instancetype)initWithString:(NSString *)string;
- (nullable instancetype)initWithURL:(NSURL *)url resolvingAgainstBaseURL:(BOOL)resolve;
+ (nullable instancetype)componentsWithString:(NSString *)string;
+ (nullable instancetype)componentsWithURL:(NSURL *)url resolvingAgainstBaseURL:(BOOL)resolve;

/* The parts together. Null if they make no URL. */
@property (nullable, readonly, copy) NSURL *URL;
- (nullable NSURL *)URLRelativeToURL:(nullable NSURL *)base NS_SWIFT_NAME(url(relativeTo:));
@property (nullable, readonly, copy) NSString *string;

/* Each part as people read it, */
@property (nullable, copy) NSString *scheme;
@property (nullable, copy) NSString *user;
@property (nullable, copy) NSString *password;
@property (nullable, copy) NSString *host;
@property (nullable, copy) NSNumber *port;
@property (nullable, copy) NSString *path;
@property (nullable, copy) NSString *query;
@property (nullable, copy) NSString *fragment;
@property (nullable, copy) NSArray<NSURLQueryItem *> *queryItems;

/* and as the URL has it. */
@property (nullable, copy) NSString *percentEncodedUser;
@property (nullable, copy) NSString *percentEncodedPassword;
@property (nullable, copy) NSString *percentEncodedHost;
@property (nullable, copy) NSString *encodedHost;
@property (nullable, copy) NSString *percentEncodedPath;
@property (nullable, copy) NSString *percentEncodedQuery;
@property (nullable, copy) NSString *percentEncodedFragment;
@property (nullable, copy) NSArray<NSURLQueryItem *> *percentEncodedQueryItems;

/* Where each part is in -string; NSNotFound for one it lacks. */
@property (readonly) NSRange rangeOfScheme;
@property (readonly) NSRange rangeOfUser;
@property (readonly) NSRange rangeOfPassword;
@property (readonly) NSRange rangeOfHost;
@property (readonly) NSRange rangeOfPort;
@property (readonly) NSRange rangeOfPath;
@property (readonly) NSRange rangeOfQuery;
@property (readonly) NSRange rangeOfFragment;

@end

/* The characters each part may have without percent encoding. */
@interface NSCharacterSet (NSURLUtilities)
@property (class, readonly, copy) NSCharacterSet *URLUserAllowedCharacterSet;
@property (class, readonly, copy) NSCharacterSet *URLPasswordAllowedCharacterSet;
@property (class, readonly, copy) NSCharacterSet *URLHostAllowedCharacterSet;
@property (class, readonly, copy) NSCharacterSet *URLPathAllowedCharacterSet;
@property (class, readonly, copy) NSCharacterSet *URLQueryAllowedCharacterSet;
@property (class, readonly, copy) NSCharacterSet *URLFragmentAllowedCharacterSet;
@end

@interface NSString (NSURLUtilities)
- (nullable NSString *)stringByAddingPercentEncodingWithAllowedCharacters:(NSCharacterSet *)allowed;
@property (nullable, readonly, copy) NSString *stringByRemovingPercentEncoding;
@end

NS_ASSUME_NONNULL_END

#endif
