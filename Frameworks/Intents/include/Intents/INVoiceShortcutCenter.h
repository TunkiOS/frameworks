#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class INIntent;
@class INShortcut;
@class INVoiceShortcut;

#ifdef __cplusplus
extern "C" {
#endif

/// The user's phrases.
API_AVAILABLE(ios(12.0), macos(12.0), watchos(5.0)) API_UNAVAILABLE(tvos)
@interface INVoiceShortcutCenter : NSObject
/// The one there is.
@property (readonly, strong, class) INVoiceShortcutCenter * _Nonnull sharedCenter;
/// Not for programs.
+ (nonnull instancetype)new __attribute__((unavailable));
/// Makes one with nothing in it.
- (nonnull instancetype)init __attribute__((unavailable));
/// Reads all phrases.
- (void)getAllVoiceShortcutsWithCompletion:(nonnull void (^)(NSArray<INVoiceShortcut *> * _Nullable __strong, NSError * _Nullable))completionHandler;
/// Reads one phrase.
- (void)getVoiceShortcutWithIdentifier:(nonnull NSUUID *)identifier completion:(nonnull void (^)(INVoiceShortcut * _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_name("getVoiceShortcut(with:completion:)")));
/// Sets what the user could make phrases for.
- (void)setShortcutSuggestions:(nonnull NSArray<INShortcut *> *)suggestions;
@end

#ifdef __cplusplus
}
#endif
