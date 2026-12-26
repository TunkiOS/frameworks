/* What is left of archives without keys: what a class says of itself to one,
 * and the exception a bad one raises. The classes that write and read them,
 * NSArchiver and NSUnarchiver, are deprecated and not declared here; use
 * those of NSKeyedArchiver.h. */
#ifndef _SYSROOT_NS_ARCHIVER_H
#define _SYSROOT_NS_ARCHIVER_H

#include <Foundation/NSCoder.h>
#include <Foundation/NSException.h>

@class NSData, NSMutableData, NSString;

NS_ASSUME_NONNULL_BEGIN

FOUNDATION_EXPORT const NSExceptionName NSInconsistentArchiveException;

/* The class an archive of this kind is to name for the object. */
@interface NSObject (NSArchiverCallback)
@property (nullable, readonly) Class classForArchiver;
@end

NS_ASSUME_NONNULL_END

#endif
