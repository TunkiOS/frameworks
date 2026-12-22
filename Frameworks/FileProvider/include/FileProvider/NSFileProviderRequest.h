#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <FileProvider/NSFileProviderDefines.h>
#import <FileProvider/NSFileProviderManager.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(11.0), ios(16.0)) API_UNAVAILABLE(watchos, tvos, macCatalyst)
@interface NSFileProviderRequest : NSObject
@property (readonly, nonatomic) BOOL isSystemRequest;
@property (readonly, nonatomic) BOOL isFileViewerRequest;
@property (readonly, copy, nonatomic, nullable) NSURL *requestingExecutable API_UNAVAILABLE(ios);
@property (readonly, nonatomic, nullable) NSFileProviderDomainVersion *domainVersion API_AVAILABLE(ios(16.0), macos(11.3)) API_UNAVAILABLE(macCatalyst, tvos, watchos);
@end

#ifdef __cplusplus
}
#endif
