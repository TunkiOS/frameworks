#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macCatalyst(27.0), macos(27.0)) API_UNAVAILABLE(ios)
@interface AEAssessmentBinaryExecutableConfiguration : NSObject <NSCopying>
@property (assign, nonatomic) BOOL allowsNetworkAccess API_AVAILABLE(macCatalyst(27.0), macos(27.0)) API_UNAVAILABLE(ios);
@property (getter=isRequired, assign, nonatomic) BOOL required API_AVAILABLE(macCatalyst(27.0), macos(27.0)) API_UNAVAILABLE(ios);
- (nonnull instancetype)init API_AVAILABLE(macCatalyst(27.0), macos(27.0)) API_UNAVAILABLE(ios);
+ (nonnull instancetype)new API_AVAILABLE(macCatalyst(27.0), macos(27.0)) API_UNAVAILABLE(ios);
@end

#ifdef __cplusplus
}
#endif
