/* Archives as they were before keys: values are read in the order they were
 * written. Deprecated: new code uses NSKeyedArchiver. See NSArchiver in
 * Apple's Foundation documentation. */
#ifndef _SYSROOT_NS_ARCHIVER_H
#define _SYSROOT_NS_ARCHIVER_H

#include <Foundation/NSCoder.h>
#include <Foundation/NSException.h>
#include <Foundation/NSObject.h>

@class NSData, NSMutableData, NSString;

NS_ASSUME_NONNULL_BEGIN

/* Raised for data that is not an archive. */
FOUNDATION_EXPORT const NSExceptionName NSInconsistentArchiveException;

FOUNDATION_EXPORT
@interface NSArchiver : NSCoder

- (instancetype)initForWritingWithMutableData:(NSMutableData *)data NS_DESIGNATED_INITIALIZER;
@property (readonly, retain) NSMutableData *archiverData;
- (void)encodeRootObject:(id)root;
/* Written only if something else writes it, too. */
- (void)encodeConditionalObject:(nullable id)object;
+ (NSData *)archivedDataWithRootObject:(id)root;
+ (BOOL)archiveRootObject:(id)root toFile:(NSString *)path;

/* Another name for a class, another object for one. */
- (void)encodeClassName:(NSString *)name intoClassName:(NSString *)archived;
- (nullable NSString *)classNameEncodedForTrueClassName:(NSString *)name;
- (void)replaceObject:(id)object withObject:(id)replacement;

@end

FOUNDATION_EXPORT
@interface NSUnarchiver : NSCoder

- (nullable instancetype)initForReadingWithData:(NSData *)data NS_DESIGNATED_INITIALIZER;
@property (readonly, getter=isAtEnd) BOOL atEnd;
@property (readonly) unsigned int systemVersion;
+ (nullable id)unarchiveObjectWithData:(NSData *)data;
+ (nullable id)unarchiveObjectWithFile:(NSString *)path;

+ (void)decodeClassName:(NSString *)archived asClassName:(NSString *)name;
- (void)decodeClassName:(NSString *)archived asClassName:(NSString *)name;
+ (NSString *)classNameDecodedForArchiveClassName:(NSString *)archived;
- (NSString *)classNameDecodedForArchiveClassName:(NSString *)archived;
- (void)replaceObject:(id)object withObject:(id)replacement;

@end

/* What an object has written in its place. */
@interface NSObject (NSArchiverCallback)
@property (nullable, readonly) Class classForArchiver;
- (nullable id)replacementObjectForArchiver:(NSArchiver *)archiver;
@end

NS_ASSUME_NONNULL_END

#endif
