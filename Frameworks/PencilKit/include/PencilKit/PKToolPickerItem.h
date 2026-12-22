#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class PKTool;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(18.0), visionos(2.0), macos(26.0))
@interface PKToolPickerItem : NSObject <NSCopying>
- (nonnull instancetype)init __attribute__((unavailable));
@property (readonly, nonatomic) NSString * _Nonnull identifier;
@property (readonly, nonatomic, nullable) PKTool *tool __attribute__((swift_private)) API_AVAILABLE(ios(26.0), visionos(26.0));
@end

#ifdef __cplusplus
}
#endif
