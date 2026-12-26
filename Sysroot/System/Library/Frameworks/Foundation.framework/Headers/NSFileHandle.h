/* Open files, pipes and sockets as objects. See NSFileHandle and NSPipe in
 * Apple's Foundation documentation. */
#ifndef _SYSROOT_NS_FILEHANDLE_H
#define _SYSROOT_NS_FILEHANDLE_H

#include <Foundation/NSObject.h>

@class NSData, NSError, NSFileHandle, NSString, NSURL;

NS_ASSUME_NONNULL_BEGIN

FOUNDATION_EXPORT NS_SWIFT_SENDABLE NS_SWIFT_NAME(FileHandle)
@interface NSFileHandle : NSObject <NSSecureCoding>

- (instancetype)initWithFileDescriptor:(int)descriptor closeOnDealloc:(BOOL)close NS_DESIGNATED_INITIALIZER;
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;

@property (readonly, copy) NSData *availableData;

/* Each fails with an error. Swift's own versions are under other names. */
- (nullable NSData *)readDataToEndOfFileAndReturnError:(NSError **)error NS_REFINED_FOR_SWIFT;
- (nullable NSData *)readDataUpToLength:(NSUInteger)length error:(NSError **)error NS_REFINED_FOR_SWIFT;
- (BOOL)writeData:(NSData *)data error:(NSError **)error NS_REFINED_FOR_SWIFT;
- (BOOL)getOffset:(unsigned long long *)offset error:(NSError **)error NS_REFINED_FOR_SWIFT;
- (BOOL)seekToEndReturningOffset:(unsigned long long *_Nullable)offset error:(NSError **)error NS_REFINED_FOR_SWIFT;
- (BOOL)seekToOffset:(unsigned long long)offset error:(NSError **)error NS_SWIFT_NAME(seek(toOffset:));
- (BOOL)truncateAtOffset:(unsigned long long)offset error:(NSError **)error;
- (BOOL)synchronizeAndReturnError:(NSError **)error;
- (BOOL)closeAndReturnError:(NSError **)error;

@end

@interface NSFileHandle (NSFileHandleCreation)

@property (class, readonly, strong) NSFileHandle *fileHandleWithStandardInput __attribute__((__swift_name__("standardInput")));
@property (class, readonly, strong) NSFileHandle *fileHandleWithStandardOutput __attribute__((__swift_name__("standardOutput")));
@property (class, readonly, strong) NSFileHandle *fileHandleWithStandardError __attribute__((__swift_name__("standardError")));
@property (class, readonly, strong) NSFileHandle *fileHandleWithNullDevice __attribute__((__swift_name__("nullDevice")));

+ (nullable instancetype)fileHandleForReadingAtPath:(NSString *)path;
+ (nullable instancetype)fileHandleForWritingAtPath:(NSString *)path;
+ (nullable instancetype)fileHandleForUpdatingAtPath:(NSString *)path;
+ (nullable instancetype)fileHandleForReadingFromURL:(NSURL *)url error:(NSError **)error;
+ (nullable instancetype)fileHandleForWritingToURL:(NSURL *)url error:(NSError **)error;
+ (nullable instancetype)fileHandleForUpdatingURL:(NSURL *)url error:(NSError **)error;

@end

@interface NSFileHandle (NSFileHandlePlatformSpecific)
- (instancetype)initWithFileDescriptor:(int)descriptor;
@property (readonly) int fileDescriptor;
@end

/* The same, raising an exception for an error. */
@interface NSFileHandle ()
- (NSData *)readDataToEndOfFile;
- (NSData *)readDataOfLength:(NSUInteger)length;
- (void)writeData:(NSData *)data;
@property (readonly) unsigned long long offsetInFile;
- (unsigned long long)seekToEndOfFile;
- (void)seekToFileOffset:(unsigned long long)offset;
- (void)truncateFileAtOffset:(unsigned long long)offset;
- (void)synchronizeFile;
- (void)closeFile;
@end

/* What is written at one end is read at the other: pipe(2). */
FOUNDATION_EXPORT NS_SWIFT_SENDABLE NS_SWIFT_NAME(Pipe)
@interface NSPipe : NSObject
@property (readonly, retain) NSFileHandle *fileHandleForReading;
@property (readonly, retain) NSFileHandle *fileHandleForWriting;
+ (NSPipe *)pipe;
@end

NS_ASSUME_NONNULL_END

#endif
