#pragma once
#include <os/availability.h>
#import <Matter/MTRClusterConstants.h>
#import <Matter/MTRDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.6), macos(14.6), watchos(10.6), tvos(17.6)) extern NSString *MTRClusterNameForID(MTRClusterIDType clusterID);
__attribute__((visibility("default"))) API_AVAILABLE(ios(17.6), macos(14.6), watchos(10.6), tvos(17.6)) extern NSString *MTRAttributeNameForID(MTRClusterIDType clusterID, MTRAttributeIDType attributeID);
__attribute__((visibility("default"))) API_AVAILABLE(ios(18.2), macos(15.2), watchos(11.2), tvos(18.2)) extern NSString *MTRRequestCommandNameForID(MTRClusterIDType clusterID, MTRCommandIDType commandID);
__attribute__((visibility("default"))) API_AVAILABLE(ios(18.2), macos(15.2), watchos(11.2), tvos(18.2)) extern NSString *MTRResponseCommandNameForID(MTRClusterIDType clusterID, MTRCommandIDType commandID);
__attribute__((visibility("default"))) API_AVAILABLE(ios(18.2), macos(15.2), watchos(11.2), tvos(18.2)) extern NSString *MTREventNameForID(MTRClusterIDType clusterID, MTREventIDType eventID);

#ifdef __cplusplus
}
#endif
