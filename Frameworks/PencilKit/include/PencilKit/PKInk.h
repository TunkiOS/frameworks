#pragma once
#include <os/availability.h>
#import <PencilKit/PKInkType.h>
#import <PencilKit/PKContentVersion.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(14.0), macos(11.0))
@interface PKInk : NSObject <NSCopying>
- (nonnull instancetype)initWithInkType:(nonnull PKInkType)type color:(nonnull NSColor *)color __attribute__((objc_designated_initializer));
@property (readonly, nonatomic) PKInkType _Nonnull inkType;
@property (readonly, nonatomic) NSColor * _Nonnull color;
@property (readonly, nonatomic) PKContentVersion requiredContentVersion API_AVAILABLE(ios(17.0), macos(14.0));
@end

#ifdef __cplusplus
}
#endif
