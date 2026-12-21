#import <Foundation/Foundation.h>
#import <AppKit/NSResponder.h>
#if __has_include(<AppKit/AppKitPlaceholders.h>)
#import <AppKit/AppKitPlaceholders.h>
#endif

// The responder's conformances to protocols that are declared after the
// classes, so this header comes after them.

NS_ASSUME_NONNULL_BEGIN

@protocol NSStandardKeyBindingResponding;
@protocol NSUserActivityRestoring;

/// The editing commands the standard key bindings send. A plain responder answers only
/// insertText: and doCommandBySelector:, passing them on; subclasses answer the rest.
@interface NSResponder (NSStandardKeyBindingMethods) <NSStandardKeyBindingResponding>
@end

/// Taking back the state of a handed-off activity; a plain responder takes nothing.
@interface NSResponder (NSUserActivityRestoring) <NSUserActivityRestoring>
@end

NS_ASSUME_NONNULL_END
