#pragma once
#include <os/availability.h>
#import <Intents/INRelevanceProvider.h>
#import <Intents/INDefaultCardTemplate.h>
#import <Intents/INShortcut.h>

@class INShortcut;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INRelevantShortcutRole : NSInteger;
typedef enum INRelevantShortcutRole INRelevantShortcutRole;

/// Whether something does something or tells something.
enum API_AVAILABLE(ios(12.0), watchos(5.0)) API_UNAVAILABLE(macos, tvos) INRelevantShortcutRole : NSInteger {
    /// Action.
    INRelevantShortcutRoleAction,
    /// Information.
    INRelevantShortcutRoleInformation
};

/// Something to offer when it is useful.
API_AVAILABLE(ios(12.0), watchos(5.0)) API_UNAVAILABLE(macos, tvos)
@interface INRelevantShortcut : NSObject <NSSecureCoding, NSCopying>
/// The relevance providers.
@property (copy, atomic) NSArray<INRelevanceProvider *> * _Nonnull relevanceProviders;
/// The watch template.
@property (copy, atomic, nullable) INDefaultCardTemplate *watchTemplate;
/// The widget kind.
@property (copy, atomic, nullable) NSString *widgetKind API_AVAILABLE(ios(15.0), watchos(8.0));
/// The shortcut role.
@property (atomic) INRelevantShortcutRole shortcutRole;
/// The shortcut.
@property (readonly, copy, atomic) INShortcut * _Nonnull shortcut;
/// Makes one with its shortcut.
- (nonnull instancetype)initWithShortcut:(nonnull INShortcut *)shortcut __attribute__((objc_designated_initializer));
@end

#ifdef __cplusplus
}
#endif
