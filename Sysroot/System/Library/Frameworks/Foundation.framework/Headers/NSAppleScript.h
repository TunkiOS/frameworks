/* Running a script in AppleScript. See NSAppleScript in Apple's Foundation
 * documentation. */
#ifndef _SYSROOT_NS_APPLESCRIPT_H
#define _SYSROOT_NS_APPLESCRIPT_H

#include <Foundation/NSObject.h>

@class NSAppleEventDescriptor, NSDictionary<KeyType, ObjectType>, NSString, NSURL;

NS_ASSUME_NONNULL_BEGIN

/* What the dictionaries that tell of an error hold: what is wrong, in short
 * and in full, whose fault it is, and where in the source. */
FOUNDATION_EXPORT NSString *_Null_unspecified const NSAppleScriptErrorNumber __attribute__((__swift_name__("NSAppleScript.errorNumber")));
FOUNDATION_EXPORT NSString *_Null_unspecified const NSAppleScriptErrorBriefMessage __attribute__((__swift_name__("NSAppleScript.errorBriefMessage")));
FOUNDATION_EXPORT NSString *_Null_unspecified const NSAppleScriptErrorMessage __attribute__((__swift_name__("NSAppleScript.errorMessage")));
FOUNDATION_EXPORT NSString *_Null_unspecified const NSAppleScriptErrorAppName __attribute__((__swift_name__("NSAppleScript.errorAppName")));
FOUNDATION_EXPORT NSString *_Null_unspecified const NSAppleScriptErrorRange __attribute__((__swift_name__("NSAppleScript.errorRange")));

FOUNDATION_EXPORT
@interface NSAppleScript : NSObject <NSCopying>

- (nullable instancetype)initWithSource:(NSString *)source NS_DESIGNATED_INITIALIZER;
- (nullable instancetype)initWithContentsOfURL:(NSURL *)url
                                         error:(NSDictionary<NSString *, id> *_Nullable *_Nullable)error NS_DESIGNATED_INITIALIZER;
@property (nullable, readonly, copy) NSString *source;

@property (readonly, getter=isCompiled) BOOL compiled;
- (BOOL)compileAndReturnError:(NSDictionary<NSString *, id> *_Nullable *_Nullable)error;
/* Compiles it if that is not done. */
- (NSAppleEventDescriptor *)executeAndReturnError:(NSDictionary<NSString *, id> *_Nullable *_Nullable)error;
- (NSAppleEventDescriptor *)executeAppleEvent:(NSAppleEventDescriptor *)event
                                        error:(NSDictionary<NSString *, id> *_Nullable *_Nullable)error;

@end

NS_ASSUME_NONNULL_END

#endif
