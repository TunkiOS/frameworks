#pragma once
#include <os/availability.h>
#import <CallKit/CXCallAction.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) CXPlayDTMFCallActionType : NSInteger;
typedef enum CXPlayDTMFCallActionType CXPlayDTMFCallActionType;

enum API_AVAILABLE(ios(10.0), macCatalyst(13.0), watchos(9.0)) API_UNAVAILABLE(macos, tvos) CXPlayDTMFCallActionType : NSInteger {
    CXPlayDTMFCallActionTypeSingleTone = 1,
    CXPlayDTMFCallActionTypeSoftPause = 2,
    CXPlayDTMFCallActionTypeHardPause = 3
};

__attribute__((visibility("default"))) API_AVAILABLE(ios(10.0), macCatalyst(13.0), watchos(9.0)) API_UNAVAILABLE(macos, tvos)
@interface CXPlayDTMFCallAction : CXCallAction
- (nonnull instancetype)initWithCallUUID:(nonnull NSUUID *)callUUID digits:(nonnull NSString *)digits type:(CXPlayDTMFCallActionType)type __attribute__((objc_designated_initializer));
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)aDecoder __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithCallUUID:(nonnull NSUUID *)callUUID __attribute__((unavailable));
@property (copy, nonatomic) NSString * _Nonnull digits;
@property (nonatomic) CXPlayDTMFCallActionType type;
@end

#ifdef __cplusplus
}
#endif
