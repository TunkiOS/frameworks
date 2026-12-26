/* The commands every scriptable app knows. See NSCloseCommand and
 * NSQuitCommand in Apple's Foundation documentation. */
#ifndef _SYSROOT_NS_SCRIPTSTANDARDSUITECOMMANDS_H
#define _SYSROOT_NS_SCRIPTSTANDARDSUITECOMMANDS_H

#include <Foundation/NSScriptCommand.h>

@class NSDictionary<KeyType, ObjectType>, NSScriptClassDescription, NSScriptObjectSpecifier, NSString;

NS_ASSUME_NONNULL_BEGIN

/* What becomes of changes that are not saved. */
typedef NS_ENUM(NSUInteger, NSSaveOptions) {
    NSSaveOptionsYes = 0,
    NSSaveOptionsNo,
    NSSaveOptionsAsk
};

/* Closing, and leaving the app. */
FOUNDATION_EXPORT
@interface NSCloseCommand : NSScriptCommand
@property (readonly) NSSaveOptions saveOptions;
@end

FOUNDATION_EXPORT
@interface NSQuitCommand : NSScriptCommand
@property (readonly) NSSaveOptions saveOptions;
@end

/* Asking. */
FOUNDATION_EXPORT
@interface NSCountCommand : NSScriptCommand
@end

FOUNDATION_EXPORT
@interface NSExistsCommand : NSScriptCommand
@end

FOUNDATION_EXPORT
@interface NSGetCommand : NSScriptCommand
@end

/* Changing. Here the receivers are the containers, and the key is what was
 * named in them. */
FOUNDATION_EXPORT
@interface NSCreateCommand : NSScriptCommand
@property (readonly, retain) NSScriptClassDescription *createClassDescription;
@property (readonly, copy) NSDictionary<NSString *, id> *resolvedKeyDictionary;
@end

FOUNDATION_EXPORT
@interface NSSetCommand : NSScriptCommand
- (void)setReceiversSpecifier:(nullable NSScriptObjectSpecifier *)specifier;
@property (readonly, retain) NSScriptObjectSpecifier *keySpecifier;
@end

FOUNDATION_EXPORT
@interface NSDeleteCommand : NSScriptCommand
- (void)setReceiversSpecifier:(nullable NSScriptObjectSpecifier *)specifier;
@property (readonly, retain) NSScriptObjectSpecifier *keySpecifier;
@end

FOUNDATION_EXPORT
@interface NSMoveCommand : NSScriptCommand
- (void)setReceiversSpecifier:(nullable NSScriptObjectSpecifier *)specifier;
@property (readonly, retain) NSScriptObjectSpecifier *keySpecifier;
@end

FOUNDATION_EXPORT
@interface NSCloneCommand : NSScriptCommand
- (void)setReceiversSpecifier:(nullable NSScriptObjectSpecifier *)specifier;
@property (readonly, retain) NSScriptObjectSpecifier *keySpecifier;
@end

NS_ASSUME_NONNULL_END

#endif
