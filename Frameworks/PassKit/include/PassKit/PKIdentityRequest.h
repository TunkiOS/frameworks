#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <PassKit/PKIdentityDocumentDescriptor.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface PKIdentityRequest : NSObject
@property (nonatomic, strong, nullable) id<PKIdentityDocumentDescriptor> descriptor;
@property (copy, nonatomic, nullable) NSData *nonce;
@property (copy, nonatomic, nullable) NSString *merchantIdentifier;
@property (copy, nonatomic, nullable) NSString *usageDescriptionKey API_AVAILABLE(ios(26.2), visionos(26.2));
@end

#ifdef __cplusplus
}
#endif
