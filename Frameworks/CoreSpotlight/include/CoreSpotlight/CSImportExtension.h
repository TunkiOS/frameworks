#pragma once
#include <os/availability.h>
#import <CoreSpotlight/CSSearchableItemAttributeSet.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(12.0), ios(15.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos)
@interface CSImportExtension : NSObject <NSExtensionRequestHandling>
- (BOOL)updateAttributes:(CSSearchableItemAttributeSet * _Nonnull)attributes forFileAtURL:(NSURL * _Nonnull)contentURL error:(NSError * _Nullable * _Nonnull)error;
@end

#ifdef __cplusplus
}
#endif
