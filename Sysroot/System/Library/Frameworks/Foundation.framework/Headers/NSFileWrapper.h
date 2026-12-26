/* A file, a directory with all that is in it, or a symbolic link, held in
 * memory. See NSFileWrapper in Apple's Foundation documentation. */
#ifndef _SYSROOT_NS_FILEWRAPPER_H
#define _SYSROOT_NS_FILEWRAPPER_H

#include <Foundation/NSObject.h>

@class NSData, NSDictionary<KeyType, ObjectType>, NSError, NSString, NSURL;

NS_ASSUME_NONNULL_BEGIN

typedef NS_OPTIONS(NSUInteger, NSFileWrapperReadingOptions) {
    /* All of it now, not when it is asked for, */
    NSFileWrapperReadingImmediate = 1UL << 0,
    /* and in memory that stays when the volume goes. */
    NSFileWrapperReadingWithoutMapping = 1UL << 1
} NS_SWIFT_NAME(FileWrapper.ReadingOptions);

typedef NS_OPTIONS(NSUInteger, NSFileWrapperWritingOptions) {
    NSFileWrapperWritingAtomic = 1UL << 0,
    /* The wrapper takes the names it was written with. */
    NSFileWrapperWritingWithNameUpdating = 1UL << 1
} NS_SWIFT_NAME(FileWrapper.WritingOptions);

FOUNDATION_EXPORT NS_SWIFT_NAME(FileWrapper)
@interface NSFileWrapper : NSObject <NSSecureCoding>

- (nullable instancetype)initWithURL:(NSURL *)url
                             options:(NSFileWrapperReadingOptions)options
                               error:(NSError **)error NS_DESIGNATED_INITIALIZER;
- (instancetype)initDirectoryWithFileWrappers:(NSDictionary<NSString *, NSFileWrapper *> *)children NS_DESIGNATED_INITIALIZER;
- (instancetype)initRegularFileWithContents:(NSData *)contents NS_DESIGNATED_INITIALIZER;
- (instancetype)initSymbolicLinkWithDestinationURL:(NSURL *)url NS_DESIGNATED_INITIALIZER;
- (nullable instancetype)initWithSerializedRepresentation:(NSData *)data NS_DESIGNATED_INITIALIZER;
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;

@property (readonly, getter=isDirectory) BOOL directory;
@property (readonly, getter=isRegularFile) BOOL regularFile;
@property (readonly, getter=isSymbolicLink) BOOL symbolicLink;

/* The name wanted, the name it has on disk, and what else is known. */
@property (nullable, copy) NSString *preferredFilename;
@property (nullable, copy) NSString *filename;
@property (copy) NSDictionary<NSString *, id> *fileAttributes;

/* Against the disk. The original's files that did not change are linked to,
 * not written again. */
- (BOOL)matchesContentsOfURL:(NSURL *)url;
- (BOOL)readFromURL:(NSURL *)url options:(NSFileWrapperReadingOptions)options error:(NSError **)error;
- (BOOL)writeToURL:(NSURL *)url
                options:(NSFileWrapperWritingOptions)options
    originalContentsURL:(nullable NSURL *)original
                  error:(NSError **)error;
@property (nullable, readonly, copy) NSData *serializedRepresentation;

/* Of a directory: its children, by the key each was given, which is its
 * preferred name if no other has it. */
@property (nullable, readonly, copy) NSDictionary<NSString *, NSFileWrapper *> *fileWrappers;
- (NSString *)addFileWrapper:(NSFileWrapper *)child;
- (NSString *)addRegularFileWithContents:(NSData *)contents preferredFilename:(NSString *)name;
- (void)removeFileWrapper:(NSFileWrapper *)child;
- (nullable NSString *)keyForFileWrapper:(NSFileWrapper *)child NS_SWIFT_NAME(keyForChildFileWrapper(_:));

/* Of a file, and of a link. */
@property (nullable, readonly, copy) NSData *regularFileContents;
@property (nullable, readonly, copy) NSURL *symbolicLinkDestinationURL;

@end

NS_ASSUME_NONNULL_END

#endif
