#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class INRelevantShortcut;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(12.0), watchos(5.0)) API_UNAVAILABLE(macos, tvos)
@interface INRelevantShortcutStore : NSObject
@property (readonly, strong, class) INRelevantShortcutStore * _Nonnull defaultStore;
- (void)setRelevantShortcuts:(nonnull NSArray<INRelevantShortcut *> *)shortcuts completionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler;
- (nonnull instancetype)init __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
