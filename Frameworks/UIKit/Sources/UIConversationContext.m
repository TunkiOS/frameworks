#import <UIKit/UIKit.h>

// The conversation a reply is written in, for the keyboard's reply
// suggestions. Every property is plain storage that the compiler synthesizes:
// an object is nil until set and copied as it is set, a flag is NO and an
// enumeration its first case.
//
// QUIRK: the object properties are declared nonnull and are nil in an object
// just made; observed by key-value coding on Mac Catalyst 27.0, pinned by
// TextInputTests. Swift cannot return nil for a nonnull property, so these
// classes are written in Objective-C.

@implementation UIConversationContext
@end

@implementation UIConversationEntry
@end

@implementation UIMailConversationContext
@end

@implementation UIMailConversationEntry
@end

@implementation UIMessageConversationContext
@end

@implementation UIMessageConversationEntry
@end
