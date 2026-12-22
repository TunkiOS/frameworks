#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class CNChangeHistoryAnchor;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0))
@interface CNFetchResult<ValueType> : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, nonatomic, strong) ValueType _Nonnull value;
@property (readonly, copy, nonatomic) NSData * _Nonnull currentHistoryToken;
@end

#ifdef __cplusplus
}
#endif
