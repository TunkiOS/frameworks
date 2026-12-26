/* A command that a script gave, while it is carried out. See
 * NSScriptCommand in Apple's Foundation documentation. */
#ifndef _SYSROOT_NS_SCRIPTCOMMAND_H
#define _SYSROOT_NS_SCRIPTCOMMAND_H

#include <Foundation/NSObject.h>

@class NSAppleEventDescriptor, NSDictionary<KeyType, ObjectType>, NSScriptCommandDescription, NSScriptObjectSpecifier, NSString;

NS_ASSUME_NONNULL_BEGIN

FOUNDATION_EXPORT
@interface NSScriptCommand : NSObject <NSCoding>

- (instancetype)initWithCommandDescription:(NSScriptCommandDescription *)description NS_DESIGNATED_INITIALIZER;
- (nullable instancetype)initWithCoder:(NSCoder *)coder;
/* The one this thread is carrying out. */
+ (nullable NSScriptCommand *)currentCommand;
@property (readonly, retain) NSScriptCommandDescription *commandDescription;
@property (nullable, readonly, copy) NSAppleEventDescriptor *appleEvent;

/* What was said: to whom, and with what; and the objects that means. */
@property (nullable, retain) id directParameter;
@property (nullable, retain) NSScriptObjectSpecifier *receiversSpecifier;
@property (nullable, readonly, retain) id evaluatedReceivers;
@property (nullable, copy) NSDictionary<NSString *, id> *arguments;
@property (nullable, readonly, copy) NSDictionary<NSString *, id> *evaluatedArguments;
@property (readonly, getter=isWellFormed) BOOL wellFormed;

/* Doing it: a subclass gives the first. */
- (nullable id)performDefaultImplementation;
- (nullable id)executeCommand;
/* The answer comes later. */
- (void)suspendExecution;
- (void)resumeExecutionWithResult:(nullable id)result;

/* What went wrong. */
@property NSInteger scriptErrorNumber;
@property (nullable, copy) NSString *scriptErrorString;
@property (nullable, retain) NSAppleEventDescriptor *scriptErrorOffendingObjectDescriptor;
@property (nullable, retain) NSAppleEventDescriptor *scriptErrorExpectedTypeDescriptor;

@end

NS_ASSUME_NONNULL_END

#endif
