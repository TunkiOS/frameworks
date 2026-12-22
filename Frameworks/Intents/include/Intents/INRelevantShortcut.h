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

enum API_AVAILABLE(ios(12.0), watchos(5.0)) API_UNAVAILABLE(macos, tvos) INRelevantShortcutRole : NSInteger {
    INRelevantShortcutRoleAction,
    INRelevantShortcutRoleInformation
};

API_AVAILABLE(ios(12.0), watchos(5.0)) API_UNAVAILABLE(macos, tvos)
@interface INRelevantShortcut : NSObject <NSSecureCoding, NSCopying>
@property (copy, atomic) NSArray<INRelevanceProvider *> * _Nonnull relevanceProviders;
@property (copy, atomic, nullable) INDefaultCardTemplate *watchTemplate;
@property (copy, atomic, nullable) NSString *widgetKind API_AVAILABLE(ios(15.0), watchos(8.0));
@property (atomic) INRelevantShortcutRole shortcutRole;
@property (readonly, copy, atomic) INShortcut * _Nonnull shortcut;
- (nonnull instancetype)initWithShortcut:(nonnull INShortcut *)shortcut __attribute__((objc_designated_initializer));
@end

#ifdef __cplusplus
}
#endif
