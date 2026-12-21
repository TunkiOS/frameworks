#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>

NS_ASSUME_NONNULL_BEGIN

/// The settings of a group of animated changes: how long they take, their timing, and what runs
/// when they are done. Groups nest; each thread has one context whose settings a group saves on
/// entry and restores on exit. Changes made through an animator take effect at once here, so a
/// group's completion handler runs on the main queue soon after the group ends.
API_AVAILABLE(macos(10.5))
@interface NSAnimationContext : NSObject

/// Runs the changes in a new group, then the handler when the group is done.
+ (void)runAnimationGroup:(void (NS_NOESCAPE ^)(NSAnimationContext *context))changes completionHandler:(nullable void (^)(void))completionHandler API_AVAILABLE(macos(10.7));
/// Runs the changes in a new group.
+ (void)runAnimationGroup:(void (NS_NOESCAPE ^)(NSAnimationContext *context))changes API_AVAILABLE(macos(10.12));
/// Opens a group, which starts with the settings of the one around it.
+ (void)beginGrouping;
/// Closes the innermost group, restoring the settings it started with.
+ (void)endGrouping;

/// The context of the current thread.
@property (class, readonly, strong) NSAnimationContext *currentContext;

/// How long the group's animations take, in seconds; a quarter of a second at first.
@property NSTimeInterval duration;
/// The pacing of the group's animations; nil for the default.
@property (nullable, strong) CAMediaTimingFunction *timingFunction API_AVAILABLE(macos(10.7));
/// What runs when the group's animations are done.
@property (nullable, copy) void (^completionHandler)(void) API_AVAILABLE(macos(10.7));
/// Whether changes made without an animator animate too.
@property BOOL allowsImplicitAnimation API_AVAILABLE(macos(10.8));

@end

NS_ASSUME_NONNULL_END
