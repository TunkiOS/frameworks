#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <ClassKit/CLSDefines.h>

@class CLSContext;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(12.2), macCatalyst(14.0), macos(11.0)) API_UNAVAILABLE(tvos, watchos)
@protocol CLSContextProvider
- (void)updateDescendantsOfContext:(nonnull CLSContext *)context completion:(nonnull void (^)(NSError * _Nullable))completion;
@end

#ifdef __cplusplus
}
#endif
