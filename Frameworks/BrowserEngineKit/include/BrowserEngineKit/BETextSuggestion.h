#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <BrowserEngineKit/BEMacros.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.4)) API_UNAVAILABLE(watchos)
@interface BETextSuggestion : NSObject
- (nonnull instancetype)initWithInputText:(nonnull NSString *)inputText;
@property (readonly, copy, nonatomic) NSString * _Nonnull inputText;
- (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
