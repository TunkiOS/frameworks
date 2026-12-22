#pragma once
#include <os/availability.h>
#import <CallKit/CXCallAction.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) CXPlayDTMFCallActionType : NSInteger;
typedef enum CXPlayDTMFCallActionType CXPlayDTMFCallActionType;

/// What tones are for.
enum API_AVAILABLE(ios(10.0), macCatalyst(13.0), watchos(9.0)) API_UNAVAILABLE(macos, tvos) CXPlayDTMFCallActionType : NSInteger {
    /// Someone pressed a key.
    CXPlayDTMFCallActionTypeSingleTone = 1,
    /// The digits after a short pause.
    CXPlayDTMFCallActionTypeSoftPause = 2,
    /// The digits after a wait for the user.
    CXPlayDTMFCallActionTypeHardPause = 3
};

/// To send tones.
__attribute__((visibility("default"))) API_AVAILABLE(ios(10.0), macCatalyst(13.0), watchos(9.0)) API_UNAVAILABLE(macos, tvos)
@interface CXPlayDTMFCallAction : CXCallAction
/// Makes an action that sends digits.
- (nonnull instancetype)initWithCallUUID:(nonnull NSUUID *)callUUID digits:(nonnull NSString *)digits type:(CXPlayDTMFCallActionType)type __attribute__((objc_designated_initializer));
/// Reads one from an archive.
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)aDecoder __attribute__((objc_designated_initializer));
/// Not for programs: use the method that says what to do.
- (nonnull instancetype)initWithCallUUID:(nonnull NSUUID *)callUUID __attribute__((unavailable));
/// What to send: digits, `*`, `#` and letters from A to D.
@property (copy, nonatomic) NSString * _Nonnull digits;
/// What the tones are for.
@property (nonatomic) CXPlayDTMFCallActionType type;
@end

#ifdef __cplusplus
}
#endif
