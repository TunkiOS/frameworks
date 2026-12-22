#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class INIntent;
@class INShortcut;
@class INVoiceShortcut;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(12.0), macos(12.0), watchos(5.0)) API_UNAVAILABLE(tvos)
@interface INVoiceShortcutCenter : NSObject
@property (readonly, strong, class) INVoiceShortcutCenter * _Nonnull sharedCenter;
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
- (void)getAllVoiceShortcutsWithCompletion:(nonnull void (^)(NSArray<INVoiceShortcut *> * _Nullable __strong, NSError * _Nullable))completionHandler;
- (void)getVoiceShortcutWithIdentifier:(nonnull NSUUID *)identifier completion:(nonnull void (^)(INVoiceShortcut * _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_name("getVoiceShortcut(with:completion:)")));
- (void)setShortcutSuggestions:(nonnull NSArray<INShortcut *> *)suggestions;
@end

#ifdef __cplusplus
}
#endif
