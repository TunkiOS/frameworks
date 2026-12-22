#pragma once
#include <os/availability.h>
#import <Cocoa/Cocoa.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) API_UNAVAILABLE(ios, tvos, watchos) NSPreferencePaneUnselectReply : NSUInteger;
typedef enum NSPreferencePaneUnselectReply NSPreferencePaneUnselectReply API_UNAVAILABLE(ios, tvos, watchos);

enum API_UNAVAILABLE(ios, tvos, watchos) NSPreferencePaneUnselectReply : NSUInteger {
    NSUnselectCancel API_UNAVAILABLE(ios, tvos, watchos) = 0,
    NSUnselectNow API_UNAVAILABLE(ios, tvos, watchos) = 1,
    NSUnselectLater API_UNAVAILABLE(ios, tvos, watchos) = 2
};
API_UNAVAILABLE(ios, tvos, watchos) extern NSString *const _Nonnull NSPreferencePaneDoUnselectNotification;
API_UNAVAILABLE(ios, tvos, watchos) extern NSString *const _Nonnull NSPreferencePaneCancelUnselectNotification;
API_UNAVAILABLE(ios, tvos, watchos) extern NSString *const _Nonnull NSPreferencePaneSwitchToPaneNotification;
API_UNAVAILABLE(ios, tvos, watchos) extern NSString *const _Nonnull NSPreferencePrefPaneIsAvailableNotification;
API_UNAVAILABLE(ios, tvos, watchos) extern NSString *const _Nonnull NSPreferencePaneUpdateHelpMenuNotification;
API_UNAVAILABLE(ios, tvos, watchos) extern NSString *const _Nonnull NSPrefPaneHelpMenuInfoPListKey;
API_UNAVAILABLE(ios, tvos, watchos) extern NSString *const _Nonnull NSPrefPaneHelpMenuTitleKey;
API_UNAVAILABLE(ios, tvos, watchos) extern NSString *const _Nonnull NSPrefPaneHelpMenuAnchorKey;

API_UNAVAILABLE(ios, tvos, watchos)
@interface NSPreferencePane : NSObject {
@private
    NSWindow * _Nullable _window;
    NSView * _Nullable _initialKeyView;
    NSView * _Nullable _firstKeyView;
    NSView * _Nullable _lastKeyView;
    NSView * _Nonnull _mainView;
    NSBundle * _Nonnull _bundle;
    id _Nullable _reserved1;
    id _Nullable _reserved2;
    id _Nullable _reserved3;
}
- (nonnull instancetype)initWithBundle:(nonnull NSBundle *)bundle API_UNAVAILABLE(ios, tvos, watchos);
@property (readonly, strong, nonnull) NSBundle *bundle;
- (nonnull NSView *)loadMainView API_UNAVAILABLE(ios, tvos, watchos);
- (void)mainViewDidLoad API_UNAVAILABLE(ios, tvos, watchos);
@property (readonly, strong, nonnull) NSString *mainNibName;
- (void)assignMainView API_UNAVAILABLE(ios, tvos, watchos);
- (void)willSelect API_UNAVAILABLE(ios, tvos, watchos);
- (void)didSelect API_UNAVAILABLE(ios, tvos, watchos);
@property (readonly) NSPreferencePaneUnselectReply shouldUnselect;
- (void)replyToShouldUnselect:(BOOL)shouldUnselect API_UNAVAILABLE(ios, tvos, watchos);
- (void)willUnselect API_UNAVAILABLE(ios, tvos, watchos);
- (void)didUnselect API_UNAVAILABLE(ios, tvos, watchos);
@property (strong, nonnull) NSView *mainView;
@property (strong, nullable) NSView *initialKeyView;
@property (strong, nullable) NSView *firstKeyView;
@property (strong, nullable) NSView *lastKeyView;
@property (readonly) BOOL autoSaveTextFields;
@property (readonly, getter=isSelected) BOOL selected;
- (void)updateHelpMenuWithArray:(nullable NSArray<NSDictionary<NSString *,NSString *> *> *)inArrayOfMenuItems API_UNAVAILABLE(ios, tvos, watchos);
@end

#ifdef __cplusplus
}
#endif
