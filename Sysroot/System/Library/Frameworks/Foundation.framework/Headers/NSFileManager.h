/* What is in the file system, and changes to it. See NSFileManager in
 * Apple's Foundation documentation; the attributes are those of stat(2) and
 * statfs(2). */
#ifndef _SYSROOT_NS_FILEMANAGER_H
#define _SYSROOT_NS_FILEMANAGER_H

#include <Foundation/NSDictionary.h>
#include <Foundation/NSEnumerator.h>
#include <Foundation/NSObject.h>
#include <Foundation/NSPathUtilities.h>
#include <Foundation/NSURL.h>

@class NSArray<ObjectType>, NSData, NSDate, NSError, NSFileProviderService, NSString, NSXPCConnection;
@protocol NSFileManagerDelegate;

NS_ASSUME_NONNULL_BEGIN

typedef NSString *NSFileAttributeKey NS_TYPED_EXTENSIBLE_ENUM NS_SWIFT_NAME(FileAttributeKey);
typedef NSString *NSFileAttributeType NS_TYPED_ENUM NS_SWIFT_NAME(FileAttributeType);
typedef NSString *NSFileProtectionType NS_TYPED_ENUM NS_SWIFT_NAME(FileProtectionType);
typedef NSString *NSFileProviderServiceName NS_TYPED_EXTENSIBLE_ENUM;

/* A file's kind, and the kinds there are. */
FOUNDATION_EXPORT const NSFileAttributeKey NSFileType;
FOUNDATION_EXPORT const NSFileAttributeType NSFileTypeRegular;
FOUNDATION_EXPORT const NSFileAttributeType NSFileTypeDirectory;
FOUNDATION_EXPORT const NSFileAttributeType NSFileTypeSymbolicLink;
FOUNDATION_EXPORT const NSFileAttributeType NSFileTypeSocket;
FOUNDATION_EXPORT const NSFileAttributeType NSFileTypeCharacterSpecial;
FOUNDATION_EXPORT const NSFileAttributeType NSFileTypeBlockSpecial;
FOUNDATION_EXPORT const NSFileAttributeType NSFileTypeUnknown;

/* Its other attributes. */
FOUNDATION_EXPORT const NSFileAttributeKey NSFileSize;
FOUNDATION_EXPORT const NSFileAttributeKey NSFileCreationDate;
FOUNDATION_EXPORT const NSFileAttributeKey NSFileModificationDate;
FOUNDATION_EXPORT const NSFileAttributeKey NSFileReferenceCount;
FOUNDATION_EXPORT const NSFileAttributeKey NSFileDeviceIdentifier;
FOUNDATION_EXPORT const NSFileAttributeKey NSFilePosixPermissions;
FOUNDATION_EXPORT const NSFileAttributeKey NSFileOwnerAccountID;
FOUNDATION_EXPORT const NSFileAttributeKey NSFileOwnerAccountName;
FOUNDATION_EXPORT const NSFileAttributeKey NSFileGroupOwnerAccountID;
FOUNDATION_EXPORT const NSFileAttributeKey NSFileGroupOwnerAccountName;
FOUNDATION_EXPORT const NSFileAttributeKey NSFileSystemFileNumber;
FOUNDATION_EXPORT const NSFileAttributeKey NSFileImmutable;
FOUNDATION_EXPORT const NSFileAttributeKey NSFileAppendOnly;
FOUNDATION_EXPORT const NSFileAttributeKey NSFileBusy;
FOUNDATION_EXPORT const NSFileAttributeKey NSFileExtensionHidden;
FOUNDATION_EXPORT const NSFileAttributeKey NSFileHFSCreatorCode;
FOUNDATION_EXPORT const NSFileAttributeKey NSFileHFSTypeCode;

/* When its data can be read: whether or not the device is locked, not
 * while it is, and so on. */
FOUNDATION_EXPORT const NSFileAttributeKey NSFileProtectionKey;
FOUNDATION_EXPORT const NSFileProtectionType NSFileProtectionNone;
FOUNDATION_EXPORT const NSFileProtectionType NSFileProtectionComplete;
FOUNDATION_EXPORT const NSFileProtectionType NSFileProtectionCompleteUnlessOpen;
FOUNDATION_EXPORT const NSFileProtectionType NSFileProtectionCompleteUntilFirstUserAuthentication;

/* The file system's attributes: bytes and files, all and free. */
FOUNDATION_EXPORT const NSFileAttributeKey NSFileSystemNumber;
FOUNDATION_EXPORT const NSFileAttributeKey NSFileSystemSize;
FOUNDATION_EXPORT const NSFileAttributeKey NSFileSystemFreeSize;
FOUNDATION_EXPORT const NSFileAttributeKey NSFileSystemNodes;
FOUNDATION_EXPORT const NSFileAttributeKey NSFileSystemFreeNodes;

/* Which volumes a list has, and how their URLs are written. */
typedef NS_OPTIONS(NSUInteger, NSVolumeEnumerationOptions) {
    NSVolumeEnumerationSkipHiddenVolumes = 1UL << 1,
    NSVolumeEnumerationProduceFileReferenceURLs = 1UL << 2
} NS_SWIFT_NAME(FileManager.VolumeEnumerationOptions);

/* What an enumeration passes over. */
typedef NS_OPTIONS(NSUInteger, NSDirectoryEnumerationOptions) {
    NSDirectoryEnumerationSkipsSubdirectoryDescendants = 1UL << 0,
    NSDirectoryEnumerationSkipsPackageDescendants = 1UL << 1,
    NSDirectoryEnumerationSkipsHiddenFiles = 1UL << 2,
    NSDirectoryEnumerationIncludesDirectoriesPostOrder = 1UL << 3,
    NSDirectoryEnumerationProducesRelativePathURLs = 1UL << 4
} NS_SWIFT_NAME(FileManager.DirectoryEnumerationOptions);

/* Putting one file in another's place. */
typedef NS_OPTIONS(NSUInteger, NSFileManagerItemReplacementOptions) {
    NSFileManagerItemReplacementUsingNewMetadataOnly = 1UL << 0,
    NSFileManagerItemReplacementWithoutDeletingBackupItem = 1UL << 1
} NS_SWIFT_NAME(FileManager.ItemReplacementOptions);

typedef NS_ENUM(NSInteger, NSURLRelationship) {
    NSURLRelationshipContains,
    NSURLRelationshipSame,
    NSURLRelationshipOther
} NS_SWIFT_NAME(FileManager.URLRelationship);

/* Walks a directory and what is below it. */
FOUNDATION_EXPORT NS_SWIFT_NONSENDABLE NS_SWIFT_NAME(FileManager.DirectoryEnumerator)
@interface NSDirectoryEnumerator<ObjectType> : NSEnumerator<ObjectType>

/* Of the last file it gave, and of the directory it started in. */
@property (nullable, readonly, copy) NSDictionary<NSFileAttributeKey, id> *fileAttributes;
@property (nullable, readonly, copy) NSDictionary<NSFileAttributeKey, id> *directoryAttributes;
@property (readonly) NSUInteger level;
- (void)skipDescendants;
- (void)skipDescendents;

@end

FOUNDATION_EXPORT NS_SWIFT_NAME(FileManager)
@interface NSFileManager : NSObject

@property (class, readonly, strong) NSFileManager *defaultManager __attribute__((__swift_name__("default")));
@property (nullable, assign) id<NSFileManagerDelegate> delegate;

/* The system's directories. */
- (NSArray<NSURL *> *)URLsForDirectory:(NSSearchPathDirectory)directory inDomains:(NSSearchPathDomainMask)domains NS_SWIFT_NAME(urls(for:in:));
- (nullable NSURL *)URLForDirectory:(NSSearchPathDirectory)directory
                           inDomain:(NSSearchPathDomainMask)domain
                  appropriateForURL:(nullable NSURL *)url
                             create:(BOOL)create
                              error:(NSError **)error;
- (nullable NSURL *)containerURLForSecurityApplicationGroupIdentifier:(NSString *)group;
@property (readonly, copy) NSString *currentDirectoryPath;
- (BOOL)changeCurrentDirectoryPath:(NSString *)path;

/* Is it there, and what may be done to it? */
- (BOOL)fileExistsAtPath:(NSString *)path;
- (BOOL)fileExistsAtPath:(NSString *)path isDirectory:(nullable BOOL *)directory;
- (BOOL)isReadableFileAtPath:(NSString *)path;
- (BOOL)isWritableFileAtPath:(NSString *)path;
- (BOOL)isExecutableFileAtPath:(NSString *)path;
- (BOOL)isDeletableFileAtPath:(NSString *)path;
- (BOOL)contentsEqualAtPath:(NSString *)path andPath:(NSString *)other;
- (BOOL)getRelationship:(NSURLRelationship *)relationship
       ofDirectoryAtURL:(NSURL *)directory
            toItemAtURL:(NSURL *)item
                  error:(NSError **)error;
- (NSString *)displayNameAtPath:(NSString *)path;

- (nullable NSArray<NSURL *> *)mountedVolumeURLsIncludingResourceValuesForKeys:(nullable NSArray<NSURLResourceKey> *)keys
                                                                       options:(NSVolumeEnumerationOptions)options
    NS_SWIFT_NAME(mountedVolumeURLs(includingResourceValuesForKeys:options:));

/* What a directory holds. */
- (nullable NSArray<NSString *> *)contentsOfDirectoryAtPath:(NSString *)path error:(NSError **)error;
- (nullable NSArray<NSURL *> *)contentsOfDirectoryAtURL:(NSURL *)url
                             includingPropertiesForKeys:(nullable NSArray<NSURLResourceKey> *)keys
                                                options:(NSDirectoryEnumerationOptions)options
                                                  error:(NSError **)error;
- (nullable NSArray<NSString *> *)subpathsAtPath:(NSString *)path;
- (nullable NSArray<NSString *> *)subpathsOfDirectoryAtPath:(NSString *)path error:(NSError **)error;
- (nullable NSDirectoryEnumerator<NSString *> *)enumeratorAtPath:(NSString *)path;
/* The block says whether to go on after an error. */
- (nullable NSDirectoryEnumerator<NSURL *> *)enumeratorAtURL:(NSURL *)url
                                  includingPropertiesForKeys:(nullable NSArray<NSURLResourceKey> *)keys
                                                     options:(NSDirectoryEnumerationOptions)options
                                                errorHandler:(nullable BOOL (^)(NSURL *url, NSError *error))handler
    NS_REFINED_FOR_SWIFT;

/* Attributes. */
- (nullable NSDictionary<NSFileAttributeKey, id> *)attributesOfItemAtPath:(NSString *)path error:(NSError **)error;
- (nullable NSDictionary<NSFileAttributeKey, id> *)attributesOfFileSystemForPath:(NSString *)path error:(NSError **)error;
- (BOOL)setAttributes:(NSDictionary<NSFileAttributeKey, id> *)attributes ofItemAtPath:(NSString *)path error:(NSError **)error;

/* Making, */
- (BOOL)createDirectoryAtPath:(NSString *)path
  withIntermediateDirectories:(BOOL)intermediate
                   attributes:(nullable NSDictionary<NSFileAttributeKey, id> *)attributes
                        error:(NSError **)error;
- (BOOL)createDirectoryAtURL:(NSURL *)url
 withIntermediateDirectories:(BOOL)intermediate
                  attributes:(nullable NSDictionary<NSFileAttributeKey, id> *)attributes
                       error:(NSError **)error;
- (BOOL)createFileAtPath:(NSString *)path
                contents:(nullable NSData *)data
              attributes:(nullable NSDictionary<NSFileAttributeKey, id> *)attributes;
- (nullable NSData *)contentsAtPath:(NSString *)path;

/* linking, */
- (BOOL)createSymbolicLinkAtPath:(NSString *)path withDestinationPath:(NSString *)destination error:(NSError **)error;
- (BOOL)createSymbolicLinkAtURL:(NSURL *)url withDestinationURL:(NSURL *)destination error:(NSError **)error;
- (nullable NSString *)destinationOfSymbolicLinkAtPath:(NSString *)path error:(NSError **)error;
- (BOOL)linkItemAtPath:(NSString *)path toPath:(NSString *)destination error:(NSError **)error;
- (BOOL)linkItemAtURL:(NSURL *)url toURL:(NSURL *)destination error:(NSError **)error;

/* copying, moving, replacing, */
- (BOOL)copyItemAtPath:(NSString *)path toPath:(NSString *)destination error:(NSError **)error;
- (BOOL)copyItemAtURL:(NSURL *)url toURL:(NSURL *)destination error:(NSError **)error;
- (BOOL)moveItemAtPath:(NSString *)path toPath:(NSString *)destination error:(NSError **)error;
- (BOOL)moveItemAtURL:(NSURL *)url toURL:(NSURL *)destination error:(NSError **)error;
- (BOOL)replaceItemAtURL:(NSURL *)url
           withItemAtURL:(NSURL *)item
          backupItemName:(nullable NSString *)backup
                 options:(NSFileManagerItemReplacementOptions)options
        resultingItemURL:(NSURL *_Nullable *_Nullable)result
                   error:(NSError **)error;

/* and removing. */
- (BOOL)removeItemAtPath:(NSString *)path error:(NSError **)error;
- (BOOL)removeItemAtURL:(NSURL *)url error:(NSError **)error;
- (BOOL)trashItemAtURL:(NSURL *)url
      resultingItemURL:(NSURL *_Nullable *_Nullable)result
                 error:(NSError **)error;

/* Between a string and a path as the system has it. */
- (const char *)fileSystemRepresentationWithPath:(NSString *)path NS_RETURNS_INNER_POINTER;
- (NSString *)stringWithFileSystemRepresentation:(const char *)path length:(NSUInteger)length;

/* The services that the provider of a file has for it, by name. */
- (void)getFileProviderServicesForItemAtURL:(NSURL *)url
                          completionHandler:(void (NS_SWIFT_SENDABLE ^)(NSDictionary<NSFileProviderServiceName, NSFileProviderService *> *_Nullable services, NSError *_Nullable error))done;

@end

@interface NSFileManager (NSUserInformation)
@property (readonly, copy) NSURL *homeDirectoryForCurrentUser;
@property (readonly, copy) NSURL *temporaryDirectory;
- (nullable NSURL *)homeDirectoryForUser:(NSString *)user;
@end

/* Asked before each file, and after each error, of a copy, move, link or
 * removal: go on? */
NS_SWIFT_NAME(FileManagerDelegate)
@protocol NSFileManagerDelegate <NSObject>
@optional
- (BOOL)fileManager:(NSFileManager *)manager shouldCopyItemAtPath:(NSString *)path toPath:(NSString *)destination;
- (BOOL)fileManager:(NSFileManager *)manager shouldCopyItemAtURL:(NSURL *)url toURL:(NSURL *)destination;
- (BOOL)fileManager:(NSFileManager *)manager
    shouldProceedAfterError:(NSError *)error
          copyingItemAtPath:(NSString *)path
                     toPath:(NSString *)destination;
- (BOOL)fileManager:(NSFileManager *)manager
    shouldProceedAfterError:(NSError *)error
           copyingItemAtURL:(NSURL *)url
                      toURL:(NSURL *)destination;
- (BOOL)fileManager:(NSFileManager *)manager shouldMoveItemAtPath:(NSString *)path toPath:(NSString *)destination;
- (BOOL)fileManager:(NSFileManager *)manager shouldMoveItemAtURL:(NSURL *)url toURL:(NSURL *)destination;
- (BOOL)fileManager:(NSFileManager *)manager
    shouldProceedAfterError:(NSError *)error
           movingItemAtPath:(NSString *)path
                     toPath:(NSString *)destination;
- (BOOL)fileManager:(NSFileManager *)manager
    shouldProceedAfterError:(NSError *)error
            movingItemAtURL:(NSURL *)url
                      toURL:(NSURL *)destination;
- (BOOL)fileManager:(NSFileManager *)manager shouldLinkItemAtPath:(NSString *)path toPath:(NSString *)destination;
- (BOOL)fileManager:(NSFileManager *)manager shouldLinkItemAtURL:(NSURL *)url toURL:(NSURL *)destination;
- (BOOL)fileManager:(NSFileManager *)manager
    shouldProceedAfterError:(NSError *)error
          linkingItemAtPath:(NSString *)path
                     toPath:(NSString *)destination;
- (BOOL)fileManager:(NSFileManager *)manager
    shouldProceedAfterError:(NSError *)error
           linkingItemAtURL:(NSURL *)url
                      toURL:(NSURL *)destination;
- (BOOL)fileManager:(NSFileManager *)manager shouldRemoveItemAtPath:(NSString *)path;
- (BOOL)fileManager:(NSFileManager *)manager shouldRemoveItemAtURL:(NSURL *)url;
- (BOOL)fileManager:(NSFileManager *)manager shouldProceedAfterError:(NSError *)error removingItemAtPath:(NSString *)path;
- (BOOL)fileManager:(NSFileManager *)manager shouldProceedAfterError:(NSError *)error removingItemAtURL:(NSURL *)url;
@end

/* What the provider of a file, such as a cloud's, offers besides it: a way
 * to talk to the provider. */
FOUNDATION_EXPORT NS_SWIFT_SENDABLE
@interface NSFileProviderService : NSObject
@property (readonly, copy) NSFileProviderServiceName name;
- (void)getFileProviderConnectionWithCompletionHandler:(void (NS_SWIFT_SENDABLE ^)(NSXPCConnection *_Nullable connection, NSError *_Nullable error))done;
@end

/* A dictionary of attributes, read by name. */
@interface NSDictionary<KeyType, ObjectType> (NSFileAttributes)
- (unsigned long long)fileSize;
- (nullable NSString *)fileType;
- (nullable NSDate *)fileCreationDate;
- (nullable NSDate *)fileModificationDate;
- (NSUInteger)filePosixPermissions;
@end

NS_ASSUME_NONNULL_END

#endif
