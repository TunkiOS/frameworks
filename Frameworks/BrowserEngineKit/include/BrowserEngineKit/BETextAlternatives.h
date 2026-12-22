#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <BrowserEngineKit/BEMacros.h>

@class NSArray<__covariant ObjectType>;
@class NSString;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.4)) API_UNAVAILABLE(watchos)
@interface BETextAlternatives : NSObject
@property (readonly) NSString * _Nonnull primaryString;
@property (readonly) NSArray<NSString *> * _Nonnull alternativeStrings;
- (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
