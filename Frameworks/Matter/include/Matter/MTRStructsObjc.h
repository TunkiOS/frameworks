#pragma once
#include <os/availability.h>
#import <Matter/MTRDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRDataTypeCurrencyStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull currency __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull decimalPoints __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRDataTypePriceStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull amount __attribute__((unavailable));
@property (copy, nonatomic) MTRDataTypeCurrencyStruct * _Nonnull currency __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRDataTypeMeasurementAccuracyRangeStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull rangeMin __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull rangeMax __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable percentMax __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable percentMin __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable percentTypical __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable fixedMax __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable fixedMin __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable fixedTypical __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRDataTypeMeasurementAccuracyStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull measurementType __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull measured __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull minMeasuredValue __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull maxMeasuredValue __attribute__((unavailable));
@property (copy, nonatomic) NSArray * _Nonnull accuracyRanges __attribute__((unavailable));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRDataTypeAtomicAttributeStatusStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull attributeID API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull statusCode API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRDataTypeICECandidateStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSString * _Nonnull candidate __attribute__((unavailable));
@property (copy, nonatomic) NSString * _Nullable sdpMid __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable sdpmLineIndex __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRDataTypeICEServerStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSArray * _Nonnull urls __attribute__((unavailable));
@property (copy, nonatomic) NSString * _Nullable username __attribute__((unavailable));
@property (copy, nonatomic) NSString * _Nullable credential __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable caid __attribute__((unavailable));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRDataTypeLocationDescriptorStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSString * _Nonnull locationName API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nullable floorNumber API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nullable areaType API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRDataTypePowerThresholdStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable powerThreshold __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable apparentPowerThreshold __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable powerThresholdSource __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRDataTypeSemanticTagStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable mfgCode __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull namespaceID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull tag __attribute__((unavailable));
@property (copy, nonatomic) NSString * _Nullable label __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRDataTypeTestGlobalStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSString * _Nonnull name __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable myBitmap __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable myEnum __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRDataTypeViewportStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull x1 __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull y1 __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull x2 __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull y2 __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRDataTypeWebRTCSessionStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull id __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull peerNodeID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull peerEndpointID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull streamUsage __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable videoStreamID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable audioStreamID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull metadataEnabled __attribute__((unavailable));
@property (copy, nonatomic) NSArray * _Nullable videoStreams __attribute__((unavailable));
@property (copy, nonatomic) NSArray * _Nullable audioStreams __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull fabricIndex __attribute__((unavailable));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.2), macos(13.1), watchos(9.2), tvos(16.2))
@interface MTRDescriptorClusterDeviceTypeStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull deviceType API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nonnull type API_DEPRECATED("No longer supported.", ios(16.2, 16.4), macos(13.1, 13.3), tvos(16.2, 16.4), watchos(9.2, 9.4));
@property (copy, nonatomic) NSNumber * _Nonnull revision API_AVAILABLE(ios(16.2), macos(13.1), tvos(16.2), watchos(9.2));
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTRDescriptorClusterDeviceType : MTRDescriptorClusterDeviceTypeStruct
@property (copy, nonatomic) NSNumber * _Nonnull revision API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRBindingClusterTargetStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable node API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable group API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable endpoint API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable cluster API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull fabricIndex API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRAccessControlClusterAccessRestrictionStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull type API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nullable id API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRAccessControlClusterCommissioningAccessRestrictionEntryStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull endpoint API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull cluster API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSArray * _Nonnull restrictions API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRAccessControlClusterAccessRestrictionEntryStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull endpoint API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull cluster API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSArray * _Nonnull restrictions API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull fabricIndex API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0))
@interface MTRAccessControlClusterAccessControlTargetStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable cluster API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0));
@property (copy, nonatomic) NSNumber * _Nullable endpoint API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0));
@property (copy, nonatomic) NSNumber * _Nullable deviceType API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0));
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 17.0), macos(13.0, 14.0), watchos(9.1, 10.0), tvos(16.1, 17.0))
@interface MTRAccessControlClusterTarget : MTRAccessControlClusterAccessControlTargetStruct
@property (copy, nonatomic) NSNumber * _Nullable cluster API_DEPRECATED("No longer supported.", ios(16.1, 17.0), macos(13.0, 14.0), tvos(16.1, 17.0), watchos(9.1, 10.0));
@property (copy, nonatomic) NSNumber * _Nullable endpoint API_DEPRECATED("No longer supported.", ios(16.1, 17.0), macos(13.0, 14.0), tvos(16.1, 17.0), watchos(9.1, 10.0));
@property (copy, nonatomic) NSNumber * _Nullable deviceType API_DEPRECATED("No longer supported.", ios(16.1, 17.0), macos(13.0, 14.0), tvos(16.1, 17.0), watchos(9.1, 10.0));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTRAccessControlClusterAccessControlEntryStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull privilege API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nonnull authMode API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSArray * _Nullable subjects API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSArray * _Nullable targets API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nullable auxiliaryType __attribute__((unavailable)) API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nonnull fabricIndex API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTRAccessControlClusterAccessControlEntry : MTRAccessControlClusterAccessControlEntryStruct
@property (copy, nonatomic) NSNumber * _Nonnull privilege API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nonnull authMode API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSArray * _Nullable subjects API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSArray * _Nullable targets API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nonnull fabricIndex API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTRAccessControlClusterAccessControlExtensionStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSData * _Nonnull data API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nonnull fabricIndex API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTRAccessControlClusterExtensionEntry : MTRAccessControlClusterAccessControlExtensionStruct
@property (copy, nonatomic) NSData * _Nonnull data API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nonnull fabricIndex API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRAccessControlClusterAccessControlEntryChangedEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable adminNodeID API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable adminPasscodeID API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull changeType API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) MTRAccessControlClusterAccessControlEntryStruct * _Nullable latestValue API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull fabricIndex API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRAccessControlClusterAccessControlExtensionChangedEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable adminNodeID API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable adminPasscodeID API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull changeType API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) MTRAccessControlClusterAccessControlExtensionStruct * _Nullable latestValue API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull fabricIndex API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRAccessControlClusterFabricRestrictionReviewUpdateEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull token API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSString * _Nullable instruction API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSString * _Nullable arlRequestFlowUrl __attribute__((unavailable)) API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull fabricIndex API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRAccessControlClusterAuxiliaryAccessUpdatedEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable adminNodeID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull fabricIndex __attribute__((unavailable));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRActionsClusterActionStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull actionID API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSString * _Nonnull name API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull type API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull endpointListID API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull supportedCommands API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull state API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRActionsClusterEndpointListStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull endpointListID API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSString * _Nonnull name API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull type API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSArray * _Nonnull endpoints API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRActionsClusterStateChangedEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull actionID API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull invokeID API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (getter=getNewState, copy, nonatomic) NSNumber * _Nonnull newState API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRActionsClusterActionFailedEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull actionID API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull invokeID API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (getter=getNewState, copy, nonatomic) NSNumber * _Nonnull newState API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull error API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTRBasicInformationClusterCapabilityMinimaStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull caseSessionsPerFabric API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nonnull subscriptionsPerFabric API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nullable simultaneousInvocationsSupported __attribute__((unavailable)) API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nullable simultaneousWritesSupported __attribute__((unavailable)) API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nullable readPathsSupported __attribute__((unavailable)) API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nullable subscribePathsSupported __attribute__((unavailable)) API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTRBasicClusterCapabilityMinimaStruct : MTRBasicInformationClusterCapabilityMinimaStruct
@property (copy, nonatomic) NSNumber * _Nonnull caseSessionsPerFabric API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nonnull subscriptionsPerFabric API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0))
@interface MTRBasicInformationClusterProductAppearanceStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull finish API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0));
@property (copy, nonatomic) NSNumber * _Nullable primaryColor API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTRBasicInformationClusterStartUpEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull softwareVersion API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTRBasicClusterStartUpEvent : MTRBasicInformationClusterStartUpEvent
@property (copy, nonatomic) NSNumber * _Nonnull softwareVersion API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTRBasicInformationClusterShutDownEvent : NSObject <NSCopying>
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTRBasicClusterShutDownEvent : MTRBasicInformationClusterShutDownEvent
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTRBasicInformationClusterLeaveEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull fabricIndex API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTRBasicClusterLeaveEvent : MTRBasicInformationClusterLeaveEvent
@property (copy, nonatomic) NSNumber * _Nonnull fabricIndex API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTRBasicInformationClusterReachableChangedEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull reachableNewValue API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTRBasicClusterReachableChangedEvent : MTRBasicInformationClusterReachableChangedEvent
@property (copy, nonatomic) NSNumber * _Nonnull reachableNewValue API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTROTASoftwareUpdateRequestorClusterProviderLocation : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull providerNodeID API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nonnull endpoint API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nonnull fabricIndex API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTROtaSoftwareUpdateRequestorClusterProviderLocation : MTROTASoftwareUpdateRequestorClusterProviderLocation
@property (copy, nonatomic) NSNumber * _Nonnull providerNodeID API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nonnull endpoint API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nonnull fabricIndex API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTROTASoftwareUpdateRequestorClusterStateTransitionEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull previousState API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (getter=getNewState, copy, nonatomic) NSNumber * _Nonnull newState API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nonnull reason API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nullable targetSoftwareVersion API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTROtaSoftwareUpdateRequestorClusterStateTransitionEvent : MTROTASoftwareUpdateRequestorClusterStateTransitionEvent
@property (copy, nonatomic) NSNumber * _Nonnull previousState API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (getter=getNewState, copy, nonatomic) NSNumber * _Nonnull newState API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nonnull reason API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nullable targetSoftwareVersion API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTROTASoftwareUpdateRequestorClusterVersionAppliedEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull softwareVersion API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nonnull productID API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTROtaSoftwareUpdateRequestorClusterVersionAppliedEvent : MTROTASoftwareUpdateRequestorClusterVersionAppliedEvent
@property (copy, nonatomic) NSNumber * _Nonnull softwareVersion API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nonnull productID API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTROTASoftwareUpdateRequestorClusterDownloadErrorEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull softwareVersion API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nonnull bytesDownloaded API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nullable progressPercent API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nullable platformCode API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTROtaSoftwareUpdateRequestorClusterDownloadErrorEvent : MTROTASoftwareUpdateRequestorClusterDownloadErrorEvent
@property (copy, nonatomic) NSNumber * _Nonnull softwareVersion API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nonnull bytesDownloaded API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nullable progressPercent API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nullable platformCode API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTRPowerSourceClusterBatChargeFaultChangeType : NSObject <NSCopying>
@property (copy, nonatomic) NSArray * _Nonnull current API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSArray * _Nonnull previous API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTRPowerSourceClusterBatFaultChangeType : NSObject <NSCopying>
@property (copy, nonatomic) NSArray * _Nonnull current API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSArray * _Nonnull previous API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTRPowerSourceClusterWiredFaultChangeType : NSObject <NSCopying>
@property (copy, nonatomic) NSArray * _Nonnull current API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSArray * _Nonnull previous API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTRPowerSourceClusterWiredFaultChangeEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSArray * _Nonnull current API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSArray * _Nonnull previous API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTRPowerSourceClusterBatFaultChangeEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSArray * _Nonnull current API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSArray * _Nonnull previous API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTRPowerSourceClusterBatChargeFaultChangeEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSArray * _Nonnull current API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSArray * _Nonnull previous API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRGeneralCommissioningClusterBasicCommissioningInfo : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull failSafeExpiryLengthSeconds API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull maxCumulativeFailsafeSeconds API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0))
@interface MTRNetworkCommissioningClusterNetworkInfoStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSData * _Nonnull networkID API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0));
@property (copy, nonatomic) NSNumber * _Nonnull connected API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0));
@property (copy, nonatomic) NSData * _Nullable networkIdentifier __attribute__((unavailable)) API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0));
@property (copy, nonatomic) NSData * _Nullable clientIdentifier __attribute__((unavailable)) API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0));
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 17.0), macos(13.0, 14.0), watchos(9.1, 10.0), tvos(16.1, 17.0))
@interface MTRNetworkCommissioningClusterNetworkInfo : MTRNetworkCommissioningClusterNetworkInfoStruct
@property (copy, nonatomic) NSData * _Nonnull networkID API_DEPRECATED("No longer supported.", ios(16.1, 17.0), macos(13.0, 14.0), tvos(16.1, 17.0), watchos(9.1, 10.0));
@property (copy, nonatomic) NSNumber * _Nonnull connected API_DEPRECATED("No longer supported.", ios(16.1, 17.0), macos(13.0, 14.0), tvos(16.1, 17.0), watchos(9.1, 10.0));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0))
@interface MTRNetworkCommissioningClusterThreadInterfaceScanResultStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull panId API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0));
@property (copy, nonatomic) NSNumber * _Nonnull extendedPanId API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0));
@property (copy, nonatomic) NSString * _Nonnull networkName API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0));
@property (copy, nonatomic) NSNumber * _Nonnull channel API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0));
@property (copy, nonatomic) NSNumber * _Nonnull version API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0));
@property (copy, nonatomic) NSData * _Nonnull extendedAddress API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0));
@property (copy, nonatomic) NSNumber * _Nonnull rssi API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0));
@property (copy, nonatomic) NSNumber * _Nonnull lqi API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0));
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 17.0), macos(13.0, 14.0), watchos(9.1, 10.0), tvos(16.1, 17.0))
@interface MTRNetworkCommissioningClusterThreadInterfaceScanResult : MTRNetworkCommissioningClusterThreadInterfaceScanResultStruct
@property (copy, nonatomic) NSNumber * _Nonnull panId API_DEPRECATED("No longer supported.", ios(16.1, 17.0), macos(13.0, 14.0), tvos(16.1, 17.0), watchos(9.1, 10.0));
@property (copy, nonatomic) NSNumber * _Nonnull extendedPanId API_DEPRECATED("No longer supported.", ios(16.1, 17.0), macos(13.0, 14.0), tvos(16.1, 17.0), watchos(9.1, 10.0));
@property (copy, nonatomic) NSString * _Nonnull networkName API_DEPRECATED("No longer supported.", ios(16.1, 17.0), macos(13.0, 14.0), tvos(16.1, 17.0), watchos(9.1, 10.0));
@property (copy, nonatomic) NSNumber * _Nonnull channel API_DEPRECATED("No longer supported.", ios(16.1, 17.0), macos(13.0, 14.0), tvos(16.1, 17.0), watchos(9.1, 10.0));
@property (copy, nonatomic) NSNumber * _Nonnull version API_DEPRECATED("No longer supported.", ios(16.1, 17.0), macos(13.0, 14.0), tvos(16.1, 17.0), watchos(9.1, 10.0));
@property (copy, nonatomic) NSData * _Nonnull extendedAddress API_DEPRECATED("No longer supported.", ios(16.1, 17.0), macos(13.0, 14.0), tvos(16.1, 17.0), watchos(9.1, 10.0));
@property (copy, nonatomic) NSNumber * _Nonnull rssi API_DEPRECATED("No longer supported.", ios(16.1, 17.0), macos(13.0, 14.0), tvos(16.1, 17.0), watchos(9.1, 10.0));
@property (copy, nonatomic) NSNumber * _Nonnull lqi API_DEPRECATED("No longer supported.", ios(16.1, 17.0), macos(13.0, 14.0), tvos(16.1, 17.0), watchos(9.1, 10.0));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0))
@interface MTRNetworkCommissioningClusterWiFiInterfaceScanResultStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull security API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0));
@property (copy, nonatomic) NSData * _Nonnull ssid API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0));
@property (copy, nonatomic) NSData * _Nonnull bssid API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0));
@property (copy, nonatomic) NSNumber * _Nonnull channel API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0));
@property (copy, nonatomic) NSNumber * _Nonnull wiFiBand API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0));
@property (copy, nonatomic) NSNumber * _Nonnull rssi API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0));
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 17.0), macos(13.0, 14.0), watchos(9.1, 10.0), tvos(16.1, 17.0))
@interface MTRNetworkCommissioningClusterWiFiInterfaceScanResult : MTRNetworkCommissioningClusterWiFiInterfaceScanResultStruct
@property (copy, nonatomic) NSNumber * _Nonnull security API_DEPRECATED("No longer supported.", ios(16.1, 17.0), macos(13.0, 14.0), tvos(16.1, 17.0), watchos(9.1, 10.0));
@property (copy, nonatomic) NSData * _Nonnull ssid API_DEPRECATED("No longer supported.", ios(16.1, 17.0), macos(13.0, 14.0), tvos(16.1, 17.0), watchos(9.1, 10.0));
@property (copy, nonatomic) NSData * _Nonnull bssid API_DEPRECATED("No longer supported.", ios(16.1, 17.0), macos(13.0, 14.0), tvos(16.1, 17.0), watchos(9.1, 10.0));
@property (copy, nonatomic) NSNumber * _Nonnull channel API_DEPRECATED("No longer supported.", ios(16.1, 17.0), macos(13.0, 14.0), tvos(16.1, 17.0), watchos(9.1, 10.0));
@property (copy, nonatomic) NSNumber * _Nonnull wiFiBand API_DEPRECATED("No longer supported.", ios(16.1, 17.0), macos(13.0, 14.0), tvos(16.1, 17.0), watchos(9.1, 10.0));
@property (copy, nonatomic) NSNumber * _Nonnull rssi API_DEPRECATED("No longer supported.", ios(16.1, 17.0), macos(13.0, 14.0), tvos(16.1, 17.0), watchos(9.1, 10.0));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRGeneralDiagnosticsClusterDeviceLoadStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull currentSubscriptions __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull currentSubscriptionsForFabric __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull totalSubscriptionsEstablished __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull totalInteractionModelMessagesSent __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull totalInteractionModelMessagesReceived __attribute__((unavailable));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTRGeneralDiagnosticsClusterNetworkInterface : NSObject <NSCopying>
@property (copy, nonatomic) NSString * _Nonnull name API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nonnull isOperational API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nullable offPremiseServicesReachableIPv4 API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nullable offPremiseServicesReachableIPv6 API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSData * _Nonnull hardwareAddress API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSArray * _Nonnull iPv4Addresses API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSArray * _Nonnull iPv6Addresses API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nonnull type API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTRGeneralDiagnosticsClusterNetworkInterfaceType : MTRGeneralDiagnosticsClusterNetworkInterface
@property (copy, nonatomic) NSString * _Nonnull name API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nonnull isOperational API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nullable offPremiseServicesReachableIPv4 API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nullable offPremiseServicesReachableIPv6 API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSData * _Nonnull hardwareAddress API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSArray * _Nonnull iPv4Addresses API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSArray * _Nonnull iPv6Addresses API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nonnull type API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRGeneralDiagnosticsClusterHardwareFaultChangeEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSArray * _Nonnull current API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSArray * _Nonnull previous API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRGeneralDiagnosticsClusterRadioFaultChangeEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSArray * _Nonnull current API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSArray * _Nonnull previous API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRGeneralDiagnosticsClusterNetworkFaultChangeEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSArray * _Nonnull current API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSArray * _Nonnull previous API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRGeneralDiagnosticsClusterBootReasonEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull bootReason API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTRSoftwareDiagnosticsClusterThreadMetricsStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull id API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSString * _Nullable name API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nullable stackFreeCurrent API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nullable stackFreeMinimum API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nullable stackSize API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTRSoftwareDiagnosticsClusterThreadMetrics : MTRSoftwareDiagnosticsClusterThreadMetricsStruct
@property (copy, nonatomic) NSNumber * _Nonnull id API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSString * _Nullable name API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nullable stackFreeCurrent API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nullable stackFreeMinimum API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nullable stackSize API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRSoftwareDiagnosticsClusterSoftwareFaultEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull id API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSString * _Nullable name API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSData * _Nullable faultRecording API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0))
@interface MTRThreadNetworkDiagnosticsClusterNeighborTableStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull extAddress API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0));
@property (copy, nonatomic) NSNumber * _Nonnull age API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0));
@property (copy, nonatomic) NSNumber * _Nonnull rloc16 API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0));
@property (copy, nonatomic) NSNumber * _Nonnull linkFrameCounter API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0));
@property (copy, nonatomic) NSNumber * _Nonnull mleFrameCounter API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0));
@property (copy, nonatomic) NSNumber * _Nonnull lqi API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0));
@property (copy, nonatomic) NSNumber * _Nullable averageRssi API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0));
@property (copy, nonatomic) NSNumber * _Nullable lastRssi API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0));
@property (copy, nonatomic) NSNumber * _Nonnull frameErrorRate API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0));
@property (copy, nonatomic) NSNumber * _Nonnull messageErrorRate API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0));
@property (copy, nonatomic) NSNumber * _Nonnull rxOnWhenIdle API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0));
@property (copy, nonatomic) NSNumber * _Nonnull fullThreadDevice API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0));
@property (copy, nonatomic) NSNumber * _Nonnull fullNetworkData API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0));
@property (copy, nonatomic) NSNumber * _Nonnull isChild API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0));
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 17.0), macos(13.0, 14.0), watchos(9.1, 10.0), tvos(16.1, 17.0))
@interface MTRThreadNetworkDiagnosticsClusterNeighborTable : MTRThreadNetworkDiagnosticsClusterNeighborTableStruct
@property (copy, nonatomic) NSNumber * _Nonnull extAddress API_DEPRECATED("No longer supported.", ios(16.1, 17.0), macos(13.0, 14.0), tvos(16.1, 17.0), watchos(9.1, 10.0));
@property (copy, nonatomic) NSNumber * _Nonnull age API_DEPRECATED("No longer supported.", ios(16.1, 17.0), macos(13.0, 14.0), tvos(16.1, 17.0), watchos(9.1, 10.0));
@property (copy, nonatomic) NSNumber * _Nonnull rloc16 API_DEPRECATED("No longer supported.", ios(16.1, 17.0), macos(13.0, 14.0), tvos(16.1, 17.0), watchos(9.1, 10.0));
@property (copy, nonatomic) NSNumber * _Nonnull linkFrameCounter API_DEPRECATED("No longer supported.", ios(16.1, 17.0), macos(13.0, 14.0), tvos(16.1, 17.0), watchos(9.1, 10.0));
@property (copy, nonatomic) NSNumber * _Nonnull mleFrameCounter API_DEPRECATED("No longer supported.", ios(16.1, 17.0), macos(13.0, 14.0), tvos(16.1, 17.0), watchos(9.1, 10.0));
@property (copy, nonatomic) NSNumber * _Nonnull lqi API_DEPRECATED("No longer supported.", ios(16.1, 17.0), macos(13.0, 14.0), tvos(16.1, 17.0), watchos(9.1, 10.0));
@property (copy, nonatomic) NSNumber * _Nullable averageRssi API_DEPRECATED("No longer supported.", ios(16.1, 17.0), macos(13.0, 14.0), tvos(16.1, 17.0), watchos(9.1, 10.0));
@property (copy, nonatomic) NSNumber * _Nullable lastRssi API_DEPRECATED("No longer supported.", ios(16.1, 17.0), macos(13.0, 14.0), tvos(16.1, 17.0), watchos(9.1, 10.0));
@property (copy, nonatomic) NSNumber * _Nonnull frameErrorRate API_DEPRECATED("No longer supported.", ios(16.1, 17.0), macos(13.0, 14.0), tvos(16.1, 17.0), watchos(9.1, 10.0));
@property (copy, nonatomic) NSNumber * _Nonnull messageErrorRate API_DEPRECATED("No longer supported.", ios(16.1, 17.0), macos(13.0, 14.0), tvos(16.1, 17.0), watchos(9.1, 10.0));
@property (copy, nonatomic) NSNumber * _Nonnull rxOnWhenIdle API_DEPRECATED("No longer supported.", ios(16.1, 17.0), macos(13.0, 14.0), tvos(16.1, 17.0), watchos(9.1, 10.0));
@property (copy, nonatomic) NSNumber * _Nonnull fullThreadDevice API_DEPRECATED("No longer supported.", ios(16.1, 17.0), macos(13.0, 14.0), tvos(16.1, 17.0), watchos(9.1, 10.0));
@property (copy, nonatomic) NSNumber * _Nonnull fullNetworkData API_DEPRECATED("No longer supported.", ios(16.1, 17.0), macos(13.0, 14.0), tvos(16.1, 17.0), watchos(9.1, 10.0));
@property (copy, nonatomic) NSNumber * _Nonnull isChild API_DEPRECATED("No longer supported.", ios(16.1, 17.0), macos(13.0, 14.0), tvos(16.1, 17.0), watchos(9.1, 10.0));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRThreadNetworkDiagnosticsClusterOperationalDatasetComponents : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull activeTimestampPresent API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull pendingTimestampPresent API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull masterKeyPresent API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull networkNamePresent API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull extendedPanIdPresent API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull meshLocalPrefixPresent API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull delayPresent API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull panIdPresent API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull channelPresent API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull pskcPresent API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull securityPolicyPresent API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull channelMaskPresent API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0))
@interface MTRThreadNetworkDiagnosticsClusterRouteTableStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull extAddress API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0));
@property (copy, nonatomic) NSNumber * _Nonnull rloc16 API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0));
@property (copy, nonatomic) NSNumber * _Nonnull routerId API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0));
@property (copy, nonatomic) NSNumber * _Nonnull nextHop API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0));
@property (copy, nonatomic) NSNumber * _Nonnull pathCost API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0));
@property (copy, nonatomic) NSNumber * _Nonnull lqiIn API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0));
@property (copy, nonatomic) NSNumber * _Nonnull lqiOut API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0));
@property (copy, nonatomic) NSNumber * _Nonnull age API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0));
@property (copy, nonatomic) NSNumber * _Nonnull allocated API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0));
@property (copy, nonatomic) NSNumber * _Nonnull linkEstablished API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0));
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 17.0), macos(13.0, 14.0), watchos(9.1, 10.0), tvos(16.1, 17.0))
@interface MTRThreadNetworkDiagnosticsClusterRouteTable : MTRThreadNetworkDiagnosticsClusterRouteTableStruct
@property (copy, nonatomic) NSNumber * _Nonnull extAddress API_DEPRECATED("No longer supported.", ios(16.1, 17.0), macos(13.0, 14.0), tvos(16.1, 17.0), watchos(9.1, 10.0));
@property (copy, nonatomic) NSNumber * _Nonnull rloc16 API_DEPRECATED("No longer supported.", ios(16.1, 17.0), macos(13.0, 14.0), tvos(16.1, 17.0), watchos(9.1, 10.0));
@property (copy, nonatomic) NSNumber * _Nonnull routerId API_DEPRECATED("No longer supported.", ios(16.1, 17.0), macos(13.0, 14.0), tvos(16.1, 17.0), watchos(9.1, 10.0));
@property (copy, nonatomic) NSNumber * _Nonnull nextHop API_DEPRECATED("No longer supported.", ios(16.1, 17.0), macos(13.0, 14.0), tvos(16.1, 17.0), watchos(9.1, 10.0));
@property (copy, nonatomic) NSNumber * _Nonnull pathCost API_DEPRECATED("No longer supported.", ios(16.1, 17.0), macos(13.0, 14.0), tvos(16.1, 17.0), watchos(9.1, 10.0));
@property (copy, nonatomic) NSNumber * _Nonnull lqiIn API_DEPRECATED("No longer supported.", ios(16.1, 17.0), macos(13.0, 14.0), tvos(16.1, 17.0), watchos(9.1, 10.0));
@property (copy, nonatomic) NSNumber * _Nonnull lqiOut API_DEPRECATED("No longer supported.", ios(16.1, 17.0), macos(13.0, 14.0), tvos(16.1, 17.0), watchos(9.1, 10.0));
@property (copy, nonatomic) NSNumber * _Nonnull age API_DEPRECATED("No longer supported.", ios(16.1, 17.0), macos(13.0, 14.0), tvos(16.1, 17.0), watchos(9.1, 10.0));
@property (copy, nonatomic) NSNumber * _Nonnull allocated API_DEPRECATED("No longer supported.", ios(16.1, 17.0), macos(13.0, 14.0), tvos(16.1, 17.0), watchos(9.1, 10.0));
@property (copy, nonatomic) NSNumber * _Nonnull linkEstablished API_DEPRECATED("No longer supported.", ios(16.1, 17.0), macos(13.0, 14.0), tvos(16.1, 17.0), watchos(9.1, 10.0));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRThreadNetworkDiagnosticsClusterSecurityPolicy : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull rotationTime API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull flags API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRThreadNetworkDiagnosticsClusterConnectionStatusEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull connectionStatus API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRThreadNetworkDiagnosticsClusterNetworkFaultChangeEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSArray * _Nonnull current API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSArray * _Nonnull previous API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRWiFiNetworkDiagnosticsClusterDisconnectionEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull reasonCode API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRWiFiNetworkDiagnosticsClusterAssociationFailureEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull associationFailureCause API_AVAILABLE(ios(17.4), macos(14.4), tvos(17.4), watchos(10.4));
@property (copy, nonatomic) NSNumber * _Nonnull associationFailure API_DEPRECATED("No longer supported.", ios(16.1, 17.4), macos(13.0, 14.4), tvos(16.1, 17.4), watchos(9.1, 10.4));
@property (copy, nonatomic) NSNumber * _Nonnull status API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRWiFiNetworkDiagnosticsClusterConnectionStatusEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull connectionStatus API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.5), macos(13.4), watchos(9.5), tvos(16.5))
@interface MTRTimeSynchronizationClusterDSTOffsetStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull offset API_AVAILABLE(ios(16.5), macos(13.4), tvos(16.5), watchos(9.5));
@property (copy, nonatomic) NSNumber * _Nonnull validStarting API_AVAILABLE(ios(16.5), macos(13.4), tvos(16.5), watchos(9.5));
@property (copy, nonatomic) NSNumber * _Nullable validUntil API_AVAILABLE(ios(16.5), macos(13.4), tvos(16.5), watchos(9.5));
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.5), macos(13.0, 13.4), watchos(9.1, 9.5), tvos(16.1, 16.5))
@interface MTRTimeSynchronizationClusterDstOffsetType : MTRTimeSynchronizationClusterDSTOffsetStruct
@property (copy, nonatomic) NSNumber * _Nonnull offset API_DEPRECATED("No longer supported.", ios(16.1, 16.5), macos(13.0, 13.4), tvos(16.1, 16.5), watchos(9.1, 9.5));
@property (copy, nonatomic) NSNumber * _Nonnull validStarting API_DEPRECATED("No longer supported.", ios(16.1, 16.5), macos(13.0, 13.4), tvos(16.1, 16.5), watchos(9.1, 9.5));
@property (copy, nonatomic) NSNumber * _Nullable validUntil API_DEPRECATED("No longer supported.", ios(16.1, 16.5), macos(13.0, 13.4), tvos(16.1, 16.5), watchos(9.1, 9.5));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRTimeSynchronizationClusterFabricScopedTrustedTimeSourceStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull nodeID API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull endpoint API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.5), macos(13.4), watchos(9.5), tvos(16.5))
@interface MTRTimeSynchronizationClusterTimeZoneStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull offset API_AVAILABLE(ios(16.5), macos(13.4), tvos(16.5), watchos(9.5));
@property (copy, nonatomic) NSNumber * _Nonnull validAt API_AVAILABLE(ios(16.5), macos(13.4), tvos(16.5), watchos(9.5));
@property (copy, nonatomic) NSString * _Nullable name API_AVAILABLE(ios(16.5), macos(13.4), tvos(16.5), watchos(9.5));
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.5), macos(13.0, 13.4), watchos(9.1, 9.5), tvos(16.1, 16.5))
@interface MTRTimeSynchronizationClusterTimeZoneType : MTRTimeSynchronizationClusterTimeZoneStruct
@property (copy, nonatomic) NSNumber * _Nonnull offset API_DEPRECATED("No longer supported.", ios(16.1, 16.5), macos(13.0, 13.4), tvos(16.1, 16.5), watchos(9.1, 9.5));
@property (copy, nonatomic) NSNumber * _Nonnull validAt API_DEPRECATED("No longer supported.", ios(16.1, 16.5), macos(13.0, 13.4), tvos(16.1, 16.5), watchos(9.1, 9.5));
@property (copy, nonatomic) NSString * _Nullable name API_DEPRECATED("No longer supported.", ios(16.1, 16.5), macos(13.0, 13.4), tvos(16.1, 16.5), watchos(9.1, 9.5));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRTimeSynchronizationClusterTrustedTimeSourceStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull fabricIndex API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull nodeID API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull endpoint API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRTimeSynchronizationClusterDSTTableEmptyEvent : NSObject <NSCopying>
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRTimeSynchronizationClusterDSTStatusEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull dstOffsetActive API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRTimeSynchronizationClusterTimeZoneStatusEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull offset API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSString * _Nullable name API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRTimeSynchronizationClusterTimeFailureEvent : NSObject <NSCopying>
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRTimeSynchronizationClusterMissingTrustedTimeSourceEvent : NSObject <NSCopying>
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0))
@interface MTRBridgedDeviceBasicInformationClusterProductAppearanceStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull finish API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0));
@property (copy, nonatomic) NSNumber * _Nullable primaryColor API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTRBridgedDeviceBasicInformationClusterStartUpEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull softwareVersion API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 17.0), macos(13.0, 14.0), watchos(9.1, 10.0), tvos(16.1, 17.0))
@interface MTRBridgedDeviceBasicClusterStartUpEvent : MTRBridgedDeviceBasicInformationClusterStartUpEvent
@property (copy, nonatomic) NSNumber * _Nonnull softwareVersion API_DEPRECATED("No longer supported.", ios(16.1, 17.0), macos(13.0, 14.0), tvos(16.1, 17.0), watchos(9.1, 10.0));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTRBridgedDeviceBasicInformationClusterShutDownEvent : NSObject <NSCopying>
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 17.0), macos(13.0, 14.0), watchos(9.1, 10.0), tvos(16.1, 17.0))
@interface MTRBridgedDeviceBasicClusterShutDownEvent : MTRBridgedDeviceBasicInformationClusterShutDownEvent
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTRBridgedDeviceBasicInformationClusterLeaveEvent : NSObject <NSCopying>
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 17.0), macos(13.0, 14.0), watchos(9.1, 10.0), tvos(16.1, 17.0))
@interface MTRBridgedDeviceBasicClusterLeaveEvent : MTRBridgedDeviceBasicInformationClusterLeaveEvent
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTRBridgedDeviceBasicInformationClusterReachableChangedEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull reachableNewValue API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 17.0), macos(13.0, 14.0), watchos(9.1, 10.0), tvos(16.1, 17.0))
@interface MTRBridgedDeviceBasicClusterReachableChangedEvent : MTRBridgedDeviceBasicInformationClusterReachableChangedEvent
@property (copy, nonatomic) NSNumber * _Nonnull reachableNewValue API_DEPRECATED("No longer supported.", ios(16.1, 17.0), macos(13.0, 14.0), tvos(16.1, 17.0), watchos(9.1, 10.0));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRBridgedDeviceBasicInformationClusterActiveChangedEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull promisedActiveDuration API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRSwitchClusterSwitchLatchedEvent : NSObject <NSCopying>
@property (getter=getNewPosition, copy, nonatomic) NSNumber * _Nonnull newPosition API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRSwitchClusterInitialPressEvent : NSObject <NSCopying>
@property (getter=getNewPosition, copy, nonatomic) NSNumber * _Nonnull newPosition API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRSwitchClusterLongPressEvent : NSObject <NSCopying>
@property (getter=getNewPosition, copy, nonatomic) NSNumber * _Nonnull newPosition API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRSwitchClusterShortReleaseEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull previousPosition API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRSwitchClusterLongReleaseEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull previousPosition API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRSwitchClusterMultiPressOngoingEvent : NSObject <NSCopying>
@property (getter=getNewPosition, copy, nonatomic) NSNumber * _Nonnull newPosition API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull currentNumberOfPressesCounted API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRSwitchClusterMultiPressCompleteEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull previousPosition API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (getter=getNewPosition, copy, nonatomic) NSNumber * _Nonnull newPosition API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nonnull totalNumberOfPressesCounted API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTROperationalCredentialsClusterFabricDescriptorStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSData * _Nonnull rootPublicKey API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nonnull vendorID API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nonnull vendorId API_DEPRECATED("No longer supported.", ios(16.4, 16.4), macos(13.3, 13.3), tvos(16.4, 16.4), watchos(9.4, 9.4));
@property (copy, nonatomic) NSNumber * _Nonnull fabricID API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nonnull fabricId API_DEPRECATED("No longer supported.", ios(16.4, 16.4), macos(13.3, 13.3), tvos(16.4, 16.4), watchos(9.4, 9.4));
@property (copy, nonatomic) NSNumber * _Nonnull nodeID API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nonnull nodeId API_DEPRECATED("No longer supported.", ios(16.4, 16.4), macos(13.3, 13.3), tvos(16.4, 16.4), watchos(9.4, 9.4));
@property (copy, nonatomic) NSString * _Nonnull label API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSData * _Nullable vidVerificationStatement __attribute__((unavailable)) API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nonnull fabricIndex API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTROperationalCredentialsClusterFabricDescriptor : MTROperationalCredentialsClusterFabricDescriptorStruct
@property (copy, nonatomic) NSData * _Nonnull rootPublicKey API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSString * _Nonnull label API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nonnull fabricIndex API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTROperationalCredentialsClusterNOCStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSData * _Nonnull noc API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSData * _Nullable icac API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSData * _Nullable vvsc __attribute__((unavailable)) API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull fabricIndex API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTROperationalCredentialsClusterPQCDeviceAttestationProfileStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull paaSupportedProfiles __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull paiSupportedProfiles __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull dacSupportedProfiles __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull cdSupportedProfiles __attribute__((unavailable));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRGroupKeyManagementClusterGroupInfoMapStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull groupId API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSArray * _Nonnull endpoints API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSString * _Nullable groupName API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull fabricIndex API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRGroupKeyManagementClusterGroupKeyMapStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull groupId API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull groupKeySetID API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull fabricIndex API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRGroupKeyManagementClusterGroupKeySetStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull groupKeySetID API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull groupKeySecurityPolicy API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSData * _Nullable epochKey0 API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable epochStartTime0 API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSData * _Nullable epochKey1 API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable epochStartTime1 API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSData * _Nullable epochKey2 API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable epochStartTime2 API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRFixedLabelClusterLabelStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSString * _Nonnull label API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSString * _Nonnull value API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRUserLabelClusterLabelStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSString * _Nonnull label API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSString * _Nonnull value API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRBooleanStateClusterStateChangeEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull stateValue API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRICDManagementClusterMonitoringRegistrationStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull checkInNodeID API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull monitoredSubject API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull clientType API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull fabricIndex API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTROvenCavityOperationalStateClusterErrorStateStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull errorStateID API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSString * _Nullable errorStateLabel API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSString * _Nullable errorStateDetails API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTROvenCavityOperationalStateClusterOperationalStateStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull operationalStateID API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSString * _Nullable operationalStateLabel API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTROvenCavityOperationalStateClusterOperationalErrorEvent : NSObject <NSCopying>
@property (copy, nonatomic) MTROvenCavityOperationalStateClusterErrorStateStruct * _Nonnull errorState API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTROvenCavityOperationalStateClusterOperationCompletionEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull completionErrorCode API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nullable totalOperationalTime API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nullable pausedTime API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTROvenModeClusterModeTagStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable mfgCode API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull value API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTROvenModeClusterModeOptionStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSString * _Nonnull label API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull mode API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSArray * _Nonnull modeTags API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTRModeSelectClusterSemanticTagStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull mfgCode API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nonnull value API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTRModeSelectClusterSemanticTag : MTRModeSelectClusterSemanticTagStruct
@property (copy, nonatomic) NSNumber * _Nonnull mfgCode API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nonnull value API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRModeSelectClusterModeOptionStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSString * _Nonnull label API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull mode API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSArray * _Nonnull semanticTags API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRLaundryWasherModeClusterModeTagStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable mfgCode API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull value API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRLaundryWasherModeClusterModeOptionStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSString * _Nonnull label API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull mode API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSArray * _Nonnull modeTags API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRRefrigeratorAndTemperatureControlledCabinetModeClusterModeTagStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable mfgCode API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull value API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRRefrigeratorAndTemperatureControlledCabinetModeClusterModeOptionStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSString * _Nonnull label API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull mode API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSArray * _Nonnull modeTags API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.4), macos(14.4), watchos(10.4), tvos(17.4))
@interface MTRRVCRunModeClusterModeTagStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable mfgCode API_AVAILABLE(ios(17.4), macos(14.4), tvos(17.4), watchos(10.4));
@property (copy, nonatomic) NSNumber * _Nonnull value API_AVAILABLE(ios(17.4), macos(14.4), tvos(17.4), watchos(10.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.4), macos(14.4), watchos(10.4), tvos(17.4))
@interface MTRRVCRunModeClusterModeOptionStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSString * _Nonnull label API_AVAILABLE(ios(17.4), macos(14.4), tvos(17.4), watchos(10.4));
@property (copy, nonatomic) NSNumber * _Nonnull mode API_AVAILABLE(ios(17.4), macos(14.4), tvos(17.4), watchos(10.4));
@property (copy, nonatomic) NSArray * _Nonnull modeTags API_AVAILABLE(ios(17.4), macos(14.4), tvos(17.4), watchos(10.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.4), macos(14.4), watchos(10.4), tvos(17.4))
@interface MTRRVCCleanModeClusterModeTagStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable mfgCode API_AVAILABLE(ios(17.4), macos(14.4), tvos(17.4), watchos(10.4));
@property (copy, nonatomic) NSNumber * _Nonnull value API_AVAILABLE(ios(17.4), macos(14.4), tvos(17.4), watchos(10.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.4), macos(14.4), watchos(10.4), tvos(17.4))
@interface MTRRVCCleanModeClusterModeOptionStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSString * _Nonnull label API_AVAILABLE(ios(17.4), macos(14.4), tvos(17.4), watchos(10.4));
@property (copy, nonatomic) NSNumber * _Nonnull mode API_AVAILABLE(ios(17.4), macos(14.4), tvos(17.4), watchos(10.4));
@property (copy, nonatomic) NSArray * _Nonnull modeTags API_AVAILABLE(ios(17.4), macos(14.4), tvos(17.4), watchos(10.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRRefrigeratorAlarmClusterNotifyEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull active API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull inactive API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull state API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull mask API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRDishwasherModeClusterModeTagStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable mfgCode API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull value API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRDishwasherModeClusterModeOptionStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSString * _Nonnull label API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull mode API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSArray * _Nonnull modeTags API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.6), macos(14.6), watchos(10.6), tvos(17.6))
@interface MTRSmokeCOAlarmClusterSmokeAlarmEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull alarmSeverityLevel API_AVAILABLE(ios(17.6), macos(14.6), tvos(17.6), watchos(10.6));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.6), macos(14.6), watchos(10.6), tvos(17.6))
@interface MTRSmokeCOAlarmClusterCOAlarmEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull alarmSeverityLevel API_AVAILABLE(ios(17.6), macos(14.6), tvos(17.6), watchos(10.6));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.6), macos(14.6), watchos(10.6), tvos(17.6))
@interface MTRSmokeCOAlarmClusterLowBatteryEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull alarmSeverityLevel API_AVAILABLE(ios(17.6), macos(14.6), tvos(17.6), watchos(10.6));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.6), macos(14.6), watchos(10.6), tvos(17.6))
@interface MTRSmokeCOAlarmClusterHardwareFaultEvent : NSObject <NSCopying>
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.6), macos(14.6), watchos(10.6), tvos(17.6))
@interface MTRSmokeCOAlarmClusterEndOfServiceEvent : NSObject <NSCopying>
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.6), macos(14.6), watchos(10.6), tvos(17.6))
@interface MTRSmokeCOAlarmClusterSelfTestCompleteEvent : NSObject <NSCopying>
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.6), macos(14.6), watchos(10.6), tvos(17.6))
@interface MTRSmokeCOAlarmClusterAlarmMutedEvent : NSObject <NSCopying>
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.6), macos(14.6), watchos(10.6), tvos(17.6))
@interface MTRSmokeCOAlarmClusterMuteEndedEvent : NSObject <NSCopying>
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.6), macos(14.6), watchos(10.6), tvos(17.6))
@interface MTRSmokeCOAlarmClusterInterconnectSmokeAlarmEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull alarmSeverityLevel API_AVAILABLE(ios(17.6), macos(14.6), tvos(17.6), watchos(10.6));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.6), macos(14.6), watchos(10.6), tvos(17.6))
@interface MTRSmokeCOAlarmClusterInterconnectCOAlarmEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull alarmSeverityLevel API_AVAILABLE(ios(17.6), macos(14.6), tvos(17.6), watchos(10.6));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.6), macos(14.6), watchos(10.6), tvos(17.6))
@interface MTRSmokeCOAlarmClusterAllClearEvent : NSObject <NSCopying>
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRDishwasherAlarmClusterNotifyEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull active API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull inactive API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull state API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull mask API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRMicrowaveOvenModeClusterModeTagStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable mfgCode API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull value API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRMicrowaveOvenModeClusterModeOptionStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSString * _Nonnull label API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull mode API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSArray * _Nonnull modeTags API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.4), macos(14.4), watchos(10.4), tvos(17.4))
@interface MTROperationalStateClusterErrorStateStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull errorStateID API_AVAILABLE(ios(17.4), macos(14.4), tvos(17.4), watchos(10.4));
@property (copy, nonatomic) NSString * _Nullable errorStateLabel API_AVAILABLE(ios(17.4), macos(14.4), tvos(17.4), watchos(10.4));
@property (copy, nonatomic) NSString * _Nullable errorStateDetails API_AVAILABLE(ios(17.4), macos(14.4), tvos(17.4), watchos(10.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.4), macos(14.4), watchos(10.4), tvos(17.4))
@interface MTROperationalStateClusterOperationalStateStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull operationalStateID API_AVAILABLE(ios(17.4), macos(14.4), tvos(17.4), watchos(10.4));
@property (copy, nonatomic) NSString * _Nullable operationalStateLabel API_AVAILABLE(ios(17.4), macos(14.4), tvos(17.4), watchos(10.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.4), macos(14.4), watchos(10.4), tvos(17.4))
@interface MTROperationalStateClusterOperationalErrorEvent : NSObject <NSCopying>
@property (copy, nonatomic) MTROperationalStateClusterErrorStateStruct * _Nonnull errorState API_AVAILABLE(ios(17.4), macos(14.4), tvos(17.4), watchos(10.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.4), macos(14.4), watchos(10.4), tvos(17.4))
@interface MTROperationalStateClusterOperationCompletionEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull completionErrorCode API_AVAILABLE(ios(17.4), macos(14.4), tvos(17.4), watchos(10.4));
@property (copy, nonatomic) NSNumber * _Nullable totalOperationalTime API_AVAILABLE(ios(17.4), macos(14.4), tvos(17.4), watchos(10.4));
@property (copy, nonatomic) NSNumber * _Nullable pausedTime API_AVAILABLE(ios(17.4), macos(14.4), tvos(17.4), watchos(10.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.4), macos(14.4), watchos(10.4), tvos(17.4))
@interface MTRRVCOperationalStateClusterErrorStateStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull errorStateID API_AVAILABLE(ios(17.4), macos(14.4), tvos(17.4), watchos(10.4));
@property (copy, nonatomic) NSString * _Nullable errorStateLabel API_AVAILABLE(ios(17.4), macos(14.4), tvos(17.4), watchos(10.4));
@property (copy, nonatomic) NSString * _Nullable errorStateDetails API_AVAILABLE(ios(17.4), macos(14.4), tvos(17.4), watchos(10.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.4), macos(14.4), watchos(10.4), tvos(17.4))
@interface MTRRVCOperationalStateClusterOperationalStateStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull operationalStateID API_AVAILABLE(ios(17.4), macos(14.4), tvos(17.4), watchos(10.4));
@property (copy, nonatomic) NSString * _Nullable operationalStateLabel API_AVAILABLE(ios(17.4), macos(14.4), tvos(17.4), watchos(10.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.4), macos(14.4), watchos(10.4), tvos(17.4))
@interface MTRRVCOperationalStateClusterOperationalErrorEvent : NSObject <NSCopying>
@property (copy, nonatomic) MTRRVCOperationalStateClusterErrorStateStruct * _Nonnull errorState API_AVAILABLE(ios(17.4), macos(14.4), tvos(17.4), watchos(10.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.4), macos(14.4), watchos(10.4), tvos(17.4))
@interface MTRRVCOperationalStateClusterOperationCompletionEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull completionErrorCode API_AVAILABLE(ios(17.4), macos(14.4), tvos(17.4), watchos(10.4));
@property (copy, nonatomic) NSNumber * _Nullable totalOperationalTime API_AVAILABLE(ios(17.4), macos(14.4), tvos(17.4), watchos(10.4));
@property (copy, nonatomic) NSNumber * _Nullable pausedTime API_AVAILABLE(ios(17.4), macos(14.4), tvos(17.4), watchos(10.4));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRScenesManagementClusterAttributeValuePairStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull attributeID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable valueUnsigned8 __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable valueSigned8 __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable valueUnsigned16 __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable valueSigned16 __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable valueUnsigned32 __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable valueSigned32 __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable valueUnsigned64 __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable valueSigned64 __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRScenesManagementClusterExtensionFieldSetStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull clusterID __attribute__((unavailable));
@property (copy, nonatomic) NSArray * _Nonnull attributeValueList __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRScenesManagementClusterSceneInfoStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull sceneCount __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull currentScene __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull currentGroup __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull sceneValid __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull remainingCapacity __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull fabricIndex __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRThermostatModeClusterModeTagStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable mfgCode __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull value __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRThermostatModeClusterModeOptionStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSString * _Nonnull label __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull mode __attribute__((unavailable));
@property (copy, nonatomic) NSArray * _Nonnull modeTags __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRGroupcastClusterMembershipStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull groupID __attribute__((unavailable));
@property (copy, nonatomic) NSArray * _Nullable endpoints __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull keySetID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable hasAuxiliaryACL __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull mcastAddrPolicy __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull fabricIndex __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRGroupcastClusterGroupcastTestingEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSData * _Nullable sourceIpAddress __attribute__((unavailable));
@property (copy, nonatomic) NSData * _Nullable destinationIpAddress __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable groupID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable endpointID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable clusterID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable elementID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable accessAllowed __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull groupcastTestResult __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull fabricIndex __attribute__((unavailable));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.6), macos(14.6), watchos(10.6), tvos(17.6))
@interface MTRHEPAFilterMonitoringClusterReplacementProductStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull productIdentifierType API_AVAILABLE(ios(17.6), macos(14.6), tvos(17.6), watchos(10.6));
@property (copy, nonatomic) NSString * _Nonnull productIdentifierValue API_AVAILABLE(ios(17.6), macos(14.6), tvos(17.6), watchos(10.6));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.6), macos(14.6), watchos(10.6), tvos(17.6))
@interface MTRActivatedCarbonFilterMonitoringClusterReplacementProductStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull productIdentifierType API_AVAILABLE(ios(17.6), macos(14.6), tvos(17.6), watchos(10.6));
@property (copy, nonatomic) NSString * _Nonnull productIdentifierValue API_AVAILABLE(ios(17.6), macos(14.6), tvos(17.6), watchos(10.6));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRWaterTankLevelMonitoringClusterReplacementProductStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull productIdentifierType __attribute__((unavailable));
@property (copy, nonatomic) NSString * _Nonnull productIdentifierValue __attribute__((unavailable));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.6), macos(14.6), watchos(10.6), tvos(17.6))
@interface MTRBooleanStateConfigurationClusterAlarmsStateChangedEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull alarmsActive API_AVAILABLE(ios(17.6), macos(14.6), tvos(17.6), watchos(10.6));
@property (copy, nonatomic) NSNumber * _Nullable alarmsSuppressed API_AVAILABLE(ios(17.6), macos(14.6), tvos(17.6), watchos(10.6));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.6), macos(14.6), watchos(10.6), tvos(17.6))
@interface MTRBooleanStateConfigurationClusterSensorFaultEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull sensorFault API_AVAILABLE(ios(17.6), macos(14.6), tvos(17.6), watchos(10.6));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.6), macos(14.6), watchos(10.6), tvos(17.6))
@interface MTRValveConfigurationAndControlClusterValveStateChangedEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull valveState API_AVAILABLE(ios(17.6), macos(14.6), tvos(17.6), watchos(10.6));
@property (copy, nonatomic) NSNumber * _Nullable valveLevel API_AVAILABLE(ios(17.6), macos(14.6), tvos(17.6), watchos(10.6));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.6), macos(14.6), watchos(10.6), tvos(17.6))
@interface MTRValveConfigurationAndControlClusterValveFaultEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull valveFault API_AVAILABLE(ios(17.6), macos(14.6), tvos(17.6), watchos(10.6));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.6), macos(14.6), watchos(10.6), tvos(17.6))
@interface MTRElectricalPowerMeasurementClusterMeasurementAccuracyRangeStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull rangeMin API_AVAILABLE(ios(17.6), macos(14.6), tvos(17.6), watchos(10.6));
@property (copy, nonatomic) NSNumber * _Nonnull rangeMax API_AVAILABLE(ios(17.6), macos(14.6), tvos(17.6), watchos(10.6));
@property (copy, nonatomic) NSNumber * _Nullable percentMax API_AVAILABLE(ios(17.6), macos(14.6), tvos(17.6), watchos(10.6));
@property (copy, nonatomic) NSNumber * _Nullable percentMin API_AVAILABLE(ios(17.6), macos(14.6), tvos(17.6), watchos(10.6));
@property (copy, nonatomic) NSNumber * _Nullable percentTypical API_AVAILABLE(ios(17.6), macos(14.6), tvos(17.6), watchos(10.6));
@property (copy, nonatomic) NSNumber * _Nullable fixedMax API_AVAILABLE(ios(17.6), macos(14.6), tvos(17.6), watchos(10.6));
@property (copy, nonatomic) NSNumber * _Nullable fixedMin API_AVAILABLE(ios(17.6), macos(14.6), tvos(17.6), watchos(10.6));
@property (copy, nonatomic) NSNumber * _Nullable fixedTypical API_AVAILABLE(ios(17.6), macos(14.6), tvos(17.6), watchos(10.6));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.6), macos(14.6), watchos(10.6), tvos(17.6))
@interface MTRElectricalPowerMeasurementClusterMeasurementAccuracyStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull measurementType API_AVAILABLE(ios(17.6), macos(14.6), tvos(17.6), watchos(10.6));
@property (copy, nonatomic) NSNumber * _Nonnull measured API_AVAILABLE(ios(17.6), macos(14.6), tvos(17.6), watchos(10.6));
@property (copy, nonatomic) NSNumber * _Nonnull minMeasuredValue API_AVAILABLE(ios(17.6), macos(14.6), tvos(17.6), watchos(10.6));
@property (copy, nonatomic) NSNumber * _Nonnull maxMeasuredValue API_AVAILABLE(ios(17.6), macos(14.6), tvos(17.6), watchos(10.6));
@property (copy, nonatomic) NSArray * _Nonnull accuracyRanges API_AVAILABLE(ios(17.6), macos(14.6), tvos(17.6), watchos(10.6));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.6), macos(14.6), watchos(10.6), tvos(17.6))
@interface MTRElectricalPowerMeasurementClusterHarmonicMeasurementStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull order API_AVAILABLE(ios(17.6), macos(14.6), tvos(17.6), watchos(10.6));
@property (copy, nonatomic) NSNumber * _Nullable measurement API_AVAILABLE(ios(17.6), macos(14.6), tvos(17.6), watchos(10.6));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.6), macos(14.6), watchos(10.6), tvos(17.6))
@interface MTRElectricalPowerMeasurementClusterMeasurementRangeStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull measurementType API_AVAILABLE(ios(17.6), macos(14.6), tvos(17.6), watchos(10.6));
@property (copy, nonatomic) NSNumber * _Nonnull min API_AVAILABLE(ios(17.6), macos(14.6), tvos(17.6), watchos(10.6));
@property (copy, nonatomic) NSNumber * _Nonnull max API_AVAILABLE(ios(17.6), macos(14.6), tvos(17.6), watchos(10.6));
@property (copy, nonatomic) NSNumber * _Nullable startTimestamp API_AVAILABLE(ios(17.6), macos(14.6), tvos(17.6), watchos(10.6));
@property (copy, nonatomic) NSNumber * _Nullable endTimestamp API_AVAILABLE(ios(17.6), macos(14.6), tvos(17.6), watchos(10.6));
@property (copy, nonatomic) NSNumber * _Nullable minTimestamp API_AVAILABLE(ios(17.6), macos(14.6), tvos(17.6), watchos(10.6));
@property (copy, nonatomic) NSNumber * _Nullable maxTimestamp API_AVAILABLE(ios(17.6), macos(14.6), tvos(17.6), watchos(10.6));
@property (copy, nonatomic) NSNumber * _Nullable startSystime API_AVAILABLE(ios(17.6), macos(14.6), tvos(17.6), watchos(10.6));
@property (copy, nonatomic) NSNumber * _Nullable endSystime API_AVAILABLE(ios(17.6), macos(14.6), tvos(17.6), watchos(10.6));
@property (copy, nonatomic) NSNumber * _Nullable minSystime API_AVAILABLE(ios(17.6), macos(14.6), tvos(17.6), watchos(10.6));
@property (copy, nonatomic) NSNumber * _Nullable maxSystime API_AVAILABLE(ios(17.6), macos(14.6), tvos(17.6), watchos(10.6));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.6), macos(14.6), watchos(10.6), tvos(17.6))
@interface MTRElectricalPowerMeasurementClusterMeasurementPeriodRangesEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSArray * _Nonnull ranges API_AVAILABLE(ios(17.6), macos(14.6), tvos(17.6), watchos(10.6));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRElectricalEnergyMeasurementClusterMeasurementAccuracyRangeStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull rangeMin API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull rangeMax API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nullable percentMax API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nullable percentMin API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nullable percentTypical API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nullable fixedMax API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nullable fixedMin API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nullable fixedTypical API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.6), macos(14.6), watchos(10.6), tvos(17.6))
@interface MTRElectricalEnergyMeasurementClusterMeasurementAccuracyStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull measurementType API_AVAILABLE(ios(17.6), macos(14.6), tvos(17.6), watchos(10.6));
@property (copy, nonatomic) NSNumber * _Nonnull measured API_AVAILABLE(ios(17.6), macos(14.6), tvos(17.6), watchos(10.6));
@property (copy, nonatomic) NSNumber * _Nonnull minMeasuredValue API_AVAILABLE(ios(17.6), macos(14.6), tvos(17.6), watchos(10.6));
@property (copy, nonatomic) NSNumber * _Nonnull maxMeasuredValue API_AVAILABLE(ios(17.6), macos(14.6), tvos(17.6), watchos(10.6));
@property (copy, nonatomic) NSArray * _Nonnull accuracyRanges API_AVAILABLE(ios(17.6), macos(14.6), tvos(17.6), watchos(10.6));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.6), macos(14.6), watchos(10.6), tvos(17.6))
@interface MTRElectricalEnergyMeasurementClusterCumulativeEnergyResetStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable importedResetTimestamp API_AVAILABLE(ios(17.6), macos(14.6), tvos(17.6), watchos(10.6));
@property (copy, nonatomic) NSNumber * _Nullable exportedResetTimestamp API_AVAILABLE(ios(17.6), macos(14.6), tvos(17.6), watchos(10.6));
@property (copy, nonatomic) NSNumber * _Nullable importedResetSystime API_AVAILABLE(ios(17.6), macos(14.6), tvos(17.6), watchos(10.6));
@property (copy, nonatomic) NSNumber * _Nullable exportedResetSystime API_AVAILABLE(ios(17.6), macos(14.6), tvos(17.6), watchos(10.6));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.6), macos(14.6), watchos(10.6), tvos(17.6))
@interface MTRElectricalEnergyMeasurementClusterEnergyMeasurementStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull energy API_AVAILABLE(ios(17.6), macos(14.6), tvos(17.6), watchos(10.6));
@property (copy, nonatomic) NSNumber * _Nullable startTimestamp API_AVAILABLE(ios(17.6), macos(14.6), tvos(17.6), watchos(10.6));
@property (copy, nonatomic) NSNumber * _Nullable endTimestamp API_AVAILABLE(ios(17.6), macos(14.6), tvos(17.6), watchos(10.6));
@property (copy, nonatomic) NSNumber * _Nullable startSystime API_AVAILABLE(ios(17.6), macos(14.6), tvos(17.6), watchos(10.6));
@property (copy, nonatomic) NSNumber * _Nullable endSystime API_AVAILABLE(ios(17.6), macos(14.6), tvos(17.6), watchos(10.6));
@property (copy, nonatomic) NSNumber * _Nullable apparentEnergy __attribute__((unavailable)) API_AVAILABLE(ios(17.6), macos(14.6), tvos(17.6), watchos(10.6));
@property (copy, nonatomic) NSNumber * _Nullable reactiveEnergy __attribute__((unavailable)) API_AVAILABLE(ios(17.6), macos(14.6), tvos(17.6), watchos(10.6));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.6), macos(14.6), watchos(10.6), tvos(17.6))
@interface MTRElectricalEnergyMeasurementClusterCumulativeEnergyMeasuredEvent : NSObject <NSCopying>
@property (copy, nonatomic) MTRElectricalEnergyMeasurementClusterEnergyMeasurementStruct * _Nullable energyImported API_AVAILABLE(ios(17.6), macos(14.6), tvos(17.6), watchos(10.6));
@property (copy, nonatomic) MTRElectricalEnergyMeasurementClusterEnergyMeasurementStruct * _Nullable energyExported API_AVAILABLE(ios(17.6), macos(14.6), tvos(17.6), watchos(10.6));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.6), macos(14.6), watchos(10.6), tvos(17.6))
@interface MTRElectricalEnergyMeasurementClusterPeriodicEnergyMeasuredEvent : NSObject <NSCopying>
@property (copy, nonatomic) MTRElectricalEnergyMeasurementClusterEnergyMeasurementStruct * _Nullable energyImported API_AVAILABLE(ios(17.6), macos(14.6), tvos(17.6), watchos(10.6));
@property (copy, nonatomic) MTRElectricalEnergyMeasurementClusterEnergyMeasurementStruct * _Nullable energyExported API_AVAILABLE(ios(17.6), macos(14.6), tvos(17.6), watchos(10.6));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRWaterHeaterManagementClusterWaterHeaterBoostInfoStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull duration API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nullable oneShot API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nullable emergencyBoost API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nullable temporarySetpoint API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nullable targetPercentage API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nullable targetReheat API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRWaterHeaterManagementClusterBoostStartedEvent : NSObject <NSCopying>
@property (copy, nonatomic) MTRWaterHeaterManagementClusterWaterHeaterBoostInfoStruct * _Nonnull boostInfo API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRWaterHeaterManagementClusterBoostEndedEvent : NSObject <NSCopying>
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRCommodityPriceClusterCommodityPriceComponentStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull price __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull source __attribute__((unavailable));
@property (copy, nonatomic) NSString * _Nullable descriptionString __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable tariffComponentID __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRCommodityPriceClusterCommodityPriceStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull periodStart __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable periodEnd __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable price __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable priceLevel __attribute__((unavailable));
@property (copy, nonatomic) NSString * _Nullable descriptionString __attribute__((unavailable));
@property (copy, nonatomic) NSArray * _Nullable components __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRCommodityPriceClusterPriceChangeEvent : NSObject <NSCopying>
@property (copy, nonatomic) MTRCommodityPriceClusterCommodityPriceStruct * _Nullable currentPrice __attribute__((unavailable));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRMessagesClusterMessageResponseOptionStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable messageResponseID API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSString * _Nullable label API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRMessagesClusterMessageStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSData * _Nonnull messageID API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull priority API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull messageControl API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nullable startTime API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nullable duration API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSString * _Nonnull messageText API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSArray * _Nullable responses API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSString * _Nullable languageCode __attribute__((unavailable)) API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSString * _Nullable messageURI __attribute__((unavailable)) API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRMessagesClusterMessageQueuedEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSData * _Nonnull messageID API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRMessagesClusterMessagePresentedEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSData * _Nonnull messageID API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRMessagesClusterMessageCompleteEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSData * _Nonnull messageID API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nullable responseID API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSString * _Nullable reply API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nullable futureMessagesPreference API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRMessagesClusterMessageNotPresentedEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSData * _Nonnull messageID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull removedFromQueue __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull fabricIndex __attribute__((unavailable));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRDeviceEnergyManagementClusterCostStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull costType API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull value API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull decimalPoints API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nullable currency API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRDeviceEnergyManagementClusterPowerAdjustStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull minPower API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull maxPower API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull minDuration API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull maxDuration API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRDeviceEnergyManagementClusterPowerAdjustCapabilityStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSArray * _Nullable powerAdjustCapability API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull cause API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRDeviceEnergyManagementClusterSlotStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull minDuration API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull maxDuration API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull defaultDuration API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull elapsedSlotTime API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull remainingSlotTime API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nullable slotIsPausable API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nullable minPauseDuration API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nullable maxPauseDuration API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nullable manufacturerESAState API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nullable nominalPower API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nullable minPower API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nullable maxPower API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nullable nominalEnergy API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSArray * _Nullable costs API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nullable minPowerAdjustment API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nullable maxPowerAdjustment API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nullable minDurationAdjustment API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nullable maxDurationAdjustment API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRDeviceEnergyManagementClusterForecastStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull forecastID API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nullable activeSlotNumber API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull startTime API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull endTime API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nullable earliestStartTime API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nullable latestEndTime API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull isPausable API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSArray * _Nonnull slots API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull forecastUpdateReason API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRDeviceEnergyManagementClusterConstraintsStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull startTime API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull duration API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nullable nominalPower API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nullable maximumEnergy API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nullable loadControl API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRDeviceEnergyManagementClusterPowerRangeAdjustStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable minPower __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable maxPower __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull cause __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull endTime __attribute__((unavailable));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRDeviceEnergyManagementClusterSlotAdjustmentStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull slotIndex API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nullable nominalPower API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull duration API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRDeviceEnergyManagementClusterPowerAdjustStartEvent : NSObject <NSCopying>
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRDeviceEnergyManagementClusterPowerAdjustEndEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull cause API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull duration API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull energyUse API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRDeviceEnergyManagementClusterPausedEvent : NSObject <NSCopying>
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRDeviceEnergyManagementClusterResumedEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull cause API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRDeviceEnergyManagementClusterPowerRangeAdjustStartEvent : NSObject <NSCopying>
@property (copy, nonatomic) MTRDeviceEnergyManagementClusterPowerRangeAdjustStruct * _Nonnull adjustment __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull duration __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRDeviceEnergyManagementClusterPowerRangeAdjustEndEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull cause __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull duration __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull energyUse __attribute__((unavailable));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTREnergyEVSEClusterChargingTargetStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull targetTimeMinutesPastMidnight API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nullable targetSoC API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nullable addedEnergy API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTREnergyEVSEClusterChargingTargetScheduleStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull dayOfWeekForSequence API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSArray * _Nonnull chargingTargets API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTREnergyEVSEClusterEVConnectedEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull sessionID API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTREnergyEVSEClusterEVNotDetectedEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull sessionID API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull state API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull sessionDuration API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull sessionEnergyCharged API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nullable sessionEnergyDischarged __attribute__((unavailable)) API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTREnergyEVSEClusterEnergyTransferStartedEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull sessionID API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull state API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull maximumCurrent API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nullable maximumDischargeCurrent __attribute__((unavailable)) API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTREnergyEVSEClusterEnergyTransferStoppedEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull sessionID API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull state API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull reason API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull energyTransferred API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nullable energyDischarged __attribute__((unavailable)) API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTREnergyEVSEClusterFaultEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable sessionID API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull state API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull faultStatePreviousState API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull faultStateCurrentState API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTREnergyEVSEClusterRFIDEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSData * _Nonnull uid API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTREnergyPreferenceClusterBalanceStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull step __attribute__((unavailable));
@property (copy, nonatomic) NSString * _Nullable label __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRPowerTopologyClusterCircuitNodeStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull node __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable endpoint __attribute__((unavailable));
@property (copy, nonatomic) NSString * _Nullable label __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull fabricIndex __attribute__((unavailable));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTREnergyEVSEModeClusterModeTagStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable mfgCode API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull value API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTREnergyEVSEModeClusterModeOptionStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSString * _Nonnull label API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull mode API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSArray * _Nonnull modeTags API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRWaterHeaterModeClusterModeTagStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable mfgCode API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull value API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRWaterHeaterModeClusterModeOptionStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSString * _Nonnull label API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull mode API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSArray * _Nonnull modeTags API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRDeviceEnergyManagementModeClusterModeTagStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable mfgCode API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull value API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRDeviceEnergyManagementModeClusterModeOptionStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSString * _Nonnull label API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull mode API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSArray * _Nonnull modeTags API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRElectricalGridConditionsClusterElectricalGridConditionsStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull periodStart __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable periodEnd __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull gridCarbonIntensity __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull gridCarbonLevel __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull localCarbonIntensity __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull localCarbonLevel __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRElectricalGridConditionsClusterCurrentConditionsChangedEvent : NSObject <NSCopying>
@property (copy, nonatomic) MTRElectricalGridConditionsClusterElectricalGridConditionsStruct * _Nullable currentConditions __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRElectricalAlarmClusterNotifyEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull active __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull inactive __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull state __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull mask __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRElectricalProtectionAlarmClusterArcFaultRatingsStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable seriesArcCurrentSensitivity __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable parallelArcCurrentSensitivity __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable supportedArcCauses __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRElectricalProtectionAlarmClusterOverLoadRatingsStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable tripCurrent __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable tripCurve __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable tripMechanism __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable ultimateMaxCurrent __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable serviceMaxCurrent __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRElectricalProtectionAlarmClusterOverVoltageRatingsStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable tripMechanism __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable tripVoltage __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable maxContinuousOperatingVoltage __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable responseTime __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRElectricalProtectionAlarmClusterResidualCurrentFaultRatingsStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable currentSensitivity __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable tripMechanism __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable voltageDependent __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable groundFaultClass __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable waveform __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable trippingCharacteristic __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable ultimateMaxCurrent __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable serviceMaxCurrent __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRElectricalProtectionAlarmClusterShortCircuitRatingsStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable tripCurrent __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable tripMechanism __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable tripCurve __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable ultimateMaxCurrent __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable serviceMaxCurrent __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable maxCurrent __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRElectricalProtectionAlarmClusterSurgeProtectionRatingsStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable tripMechanism __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable protectionClass __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable protectionType __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable maxContinuousOperatingVoltage __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable maxVoltageProtection __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable maxTemporaryVoltage __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable nominalDischargeCurrent __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable maximumDischargeCurrent __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable ratedShortCircuitCurrent __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable ratedShortTimeWithstandCurrent __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable energyAbsorptionCapability __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable responseTime __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRElectricalProtectionAlarmClusterNotifyEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull active __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull inactive __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull state __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull mask __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRDoorLockClusterAppleAliroCredentialStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull credentialType __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull credentialIndex __attribute__((unavailable));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTRDoorLockClusterCredentialStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull credentialType API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nonnull credentialIndex API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTRDoorLockClusterDlCredential : MTRDoorLockClusterCredentialStruct
@property (copy, nonatomic) NSNumber * _Nonnull credentialType API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nonnull credentialIndex API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRDoorLockClusterDoorLockAlarmEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull alarmCode API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRDoorLockClusterDoorStateChangeEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull doorState API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRDoorLockClusterLockOperationEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull lockOperationType API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull operationSource API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable userIndex API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable fabricIndex API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable sourceNode API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSArray * _Nullable credentials API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRDoorLockClusterLockOperationErrorEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull lockOperationType API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull operationSource API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull operationError API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable userIndex API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable fabricIndex API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable sourceNode API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSArray * _Nullable credentials API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRDoorLockClusterLockUserChangeEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull lockDataType API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull dataOperationType API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull operationSource API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable userIndex API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable fabricIndex API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable sourceNode API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable dataIndex API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRDoorLockClusterAppleAliroLockOperationEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull lockOperationType __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable userIndex __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable fabricIndex __attribute__((unavailable));
@property (copy, nonatomic) NSArray * _Nullable credentials __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRDoorLockClusterAppleAliroLockOperationErrorEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull lockOperationType __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull operationError __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable userIndex __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable fabricIndex __attribute__((unavailable));
@property (copy, nonatomic) NSArray * _Nullable credentials __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRDoorLockClusterAppleAliroLockUserChangeEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull lockDataType __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull dataOperationType __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull operationSource __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable userIndex __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable fabricIndex __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable sourceNode __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable dataIndex __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRClosureControlClusterOverallCurrentStateStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable position __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable latch __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable speed __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable secureState __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRClosureControlClusterOverallTargetStateStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable position __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable latch __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable speed __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRClosureControlClusterOperationalErrorEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSArray * _Nonnull errorState __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRClosureControlClusterMovementCompletedEvent : NSObject <NSCopying>
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRClosureControlClusterEngageStateChangedEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull engageValue __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRClosureControlClusterSecureStateChangedEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull secureValue __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRClosureDimensionClusterDimensionStateStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable position __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable latch __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable speed __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRClosureDimensionClusterRangePercent100thsStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull min __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull max __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRClosureDimensionClusterUnitRangeStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull min __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull max __attribute__((unavailable));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRServiceAreaClusterLandmarkInfoStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull landmarkTag API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nullable relativePositionTag API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRServiceAreaClusterAreaInfoStruct : NSObject <NSCopying>
@property (copy, nonatomic) MTRDataTypeLocationDescriptorStruct * _Nullable locationInfo API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) MTRServiceAreaClusterLandmarkInfoStruct * _Nullable landmarkInfo API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRServiceAreaClusterAreaStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull areaID API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nullable mapID API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) MTRServiceAreaClusterAreaInfoStruct * _Nonnull areaInfo API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRServiceAreaClusterMapStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull mapID API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSString * _Nonnull name API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRServiceAreaClusterProgressStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull areaID API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull status API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nullable totalOperationalTime API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nullable estimatedTime __attribute__((unavailable)) API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRPumpConfigurationAndControlClusterSupplyVoltageLowEvent : NSObject <NSCopying>
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRPumpConfigurationAndControlClusterSupplyVoltageHighEvent : NSObject <NSCopying>
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRPumpConfigurationAndControlClusterPowerMissingPhaseEvent : NSObject <NSCopying>
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRPumpConfigurationAndControlClusterSystemPressureLowEvent : NSObject <NSCopying>
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRPumpConfigurationAndControlClusterSystemPressureHighEvent : NSObject <NSCopying>
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRPumpConfigurationAndControlClusterDryRunningEvent : NSObject <NSCopying>
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRPumpConfigurationAndControlClusterMotorTemperatureHighEvent : NSObject <NSCopying>
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRPumpConfigurationAndControlClusterPumpMotorFatalFailureEvent : NSObject <NSCopying>
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRPumpConfigurationAndControlClusterElectronicTemperatureHighEvent : NSObject <NSCopying>
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRPumpConfigurationAndControlClusterPumpBlockedEvent : NSObject <NSCopying>
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRPumpConfigurationAndControlClusterSensorFailureEvent : NSObject <NSCopying>
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRPumpConfigurationAndControlClusterElectronicNonFatalFailureEvent : NSObject <NSCopying>
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRPumpConfigurationAndControlClusterElectronicFatalFailureEvent : NSObject <NSCopying>
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRPumpConfigurationAndControlClusterGeneralFaultEvent : NSObject <NSCopying>
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRPumpConfigurationAndControlClusterLeakageEvent : NSObject <NSCopying>
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRPumpConfigurationAndControlClusterAirDetectionEvent : NSObject <NSCopying>
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRPumpConfigurationAndControlClusterTurbineOperationEvent : NSObject <NSCopying>
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRThermostatClusterScheduleTransitionStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull dayOfWeek API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull transitionTime API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSData * _Nullable presetHandle API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nullable systemMode API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nullable coolingSetpoint API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nullable heatingSetpoint API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRThermostatClusterScheduleStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSData * _Nullable scheduleHandle API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull systemMode API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSString * _Nullable name API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSData * _Nullable presetHandle API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSArray * _Nonnull transitions API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nullable builtIn API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRThermostatClusterPresetStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSData * _Nullable presetHandle API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull presetScenario API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSString * _Nullable name API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nullable coolingSetpoint API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nullable heatingSetpoint API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nullable builtIn API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRThermostatClusterPresetTypeStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull presetScenario API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull numberOfPresets API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull presetTypeFeatures API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRThermostatClusterScheduleTypeStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull systemMode API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull numberOfSchedules API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull scheduleTypeFeatures API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRThermostatClusterSensorScheduleTransitionStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull dayOfWeek __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull transitionTime __attribute__((unavailable));
@property (copy, nonatomic) NSArray * _Nonnull enabledSensorHandles __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRThermostatClusterThermostatSensorStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSString * _Nonnull name __attribute__((unavailable));
@property (copy, nonatomic) NSData * _Nonnull sensorHandle __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull cluster __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable endpoint __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable node __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable fabricIndex __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRThermostatClusterThermostatSuggestionStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull uniqueID __attribute__((unavailable));
@property (copy, nonatomic) NSData * _Nonnull presetHandle __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull effectiveTime __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull expirationTime __attribute__((unavailable));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.4), macos(14.4), watchos(10.4), tvos(17.4))
@interface MTRThermostatClusterWeeklyScheduleTransitionStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull transitionTime API_AVAILABLE(ios(17.4), macos(14.4), tvos(17.4), watchos(10.4));
@property (copy, nonatomic) NSNumber * _Nullable heatSetpoint API_AVAILABLE(ios(17.4), macos(14.4), tvos(17.4), watchos(10.4));
@property (copy, nonatomic) NSNumber * _Nullable coolSetpoint API_AVAILABLE(ios(17.4), macos(14.4), tvos(17.4), watchos(10.4));
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 17.4), macos(13.0, 14.4), watchos(9.1, 10.4), tvos(16.1, 17.4))
@interface MTRThermostatClusterThermostatScheduleTransition : MTRThermostatClusterWeeklyScheduleTransitionStruct
@property (copy, nonatomic) NSNumber * _Nonnull transitionTime API_DEPRECATED("No longer supported.", ios(16.1, 17.4), macos(13.0, 14.4), tvos(16.1, 17.4), watchos(9.1, 10.4));
@property (copy, nonatomic) NSNumber * _Nullable heatSetpoint API_DEPRECATED("No longer supported.", ios(16.1, 17.4), macos(13.0, 14.4), tvos(16.1, 17.4), watchos(9.1, 10.4));
@property (copy, nonatomic) NSNumber * _Nullable coolSetpoint API_DEPRECATED("No longer supported.", ios(16.1, 17.4), macos(13.0, 14.4), tvos(16.1, 17.4), watchos(9.1, 10.4));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRThermostatClusterSystemModeChangeEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable previousSystemMode __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull currentSystemMode __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRThermostatClusterLocalTemperatureChangeEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable currentLocalTemperature __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRThermostatClusterOccupancyChangeEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable previousOccupancy __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull currentOccupancy __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRThermostatClusterSetpointChangeEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull systemMode __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable occupancy __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable previousSetpoint __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull currentSetpoint __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRThermostatClusterRunningStateChangeEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable previousRunningState __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull currentRunningState __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRThermostatClusterRunningModeChangeEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable previousRunningMode __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull currentRunningMode __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRThermostatClusterActiveScheduleChangeEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSData * _Nullable previousScheduleHandle __attribute__((unavailable));
@property (copy, nonatomic) NSData * _Nullable currentScheduleHandle __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRThermostatClusterActivePresetChangeEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSData * _Nullable previousPresetHandle __attribute__((unavailable));
@property (copy, nonatomic) NSData * _Nullable currentPresetHandle __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRDynamicLightingClusterEffectColorStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable level __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable x __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable y __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable hue __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable enhancedHue __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable saturation __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRDynamicLightingClusterEffectStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull effectID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull source __attribute__((unavailable));
@property (copy, nonatomic) NSString * _Nonnull label __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull maxSpeed __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull defaultSpeed __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull supportsColorPalette __attribute__((unavailable));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTROccupancySensingClusterHoldTimeLimitsStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull holdTimeMin API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull holdTimeMax API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull holdTimeDefault API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTROccupancySensingClusterPredictedOccupancyStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull startTimestamp __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull endTimestamp __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull occupancy __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull confidence __attribute__((unavailable));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTROccupancySensingClusterOccupancyChangedEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull occupancy API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRAmbientContextSensingClusterAmbientContextTypeStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSArray * _Nonnull ambientContextSensed __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable detectionConfidence __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRAmbientContextSensingClusterHoldTimeLimitsStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull holdTimeMin __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull holdTimeMax __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull holdTimeDefault __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRAmbientContextSensingClusterObjectCountConfigStruct : NSObject <NSCopying>
@property (copy, nonatomic) MTRDataTypeSemanticTagStruct * _Nonnull countingObject __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull objectCountThreshold __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRAmbientContextSensingClusterPredictedActivityStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull startTimestamp __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull endTimestamp __attribute__((unavailable));
@property (copy, nonatomic) NSArray * _Nullable ambientContextType __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable crowdDetected __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable crowdCount __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull confidence __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRAmbientContextSensingClusterAmbientContextDetectStartedEvent : NSObject <NSCopying>
@property (copy, nonatomic) MTRAmbientContextSensingClusterAmbientContextTypeStruct * _Nullable ambientContextDetected __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable objectCountThresholdReached __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable objectCount __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRAmbientContextSensingClusterAmbientContextDetectEndedEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable eventStartTimePos __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable eventStartTimeSys __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRAmbientSensingUnionClusterContributorStatusChangeStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable contributorNodeID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable contributorEndpointID __attribute__((unavailable));
@property (copy, nonatomic) NSString * _Nullable contributorName __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull previousContributorStatus __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull currentContributorStatus __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull fabricIndex __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRAmbientSensingUnionClusterUnionContributorStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable contributorNodeID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable contributorEndpointID __attribute__((unavailable));
@property (copy, nonatomic) NSString * _Nullable contributorName __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull contributorStatus __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull fabricIndex __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRAmbientSensingUnionClusterUnionContributorAddedEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSArray * _Nonnull addedContributor __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull fabricIndex __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRAmbientSensingUnionClusterUnionContributorRemovedEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSArray * _Nonnull removedContributor __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull fabricIndex __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRAmbientSensingUnionClusterUnionContributorStatusChangedEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSArray * _Nonnull contributorStatusChange __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull fabricIndex __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRProximityRangingClusterRDRStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull azimuth __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull elevation __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull azimuthAccuracy __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull elevationAccuracy __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull reference __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRProximityRangingClusterRangingMeasurementDataStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSData * _Nullable wiFiDevIK __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable bleDeviceID __attribute__((unavailable));
@property (copy, nonatomic) NSData * _Nullable bltDevIK __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable timeOfMeasurement __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable timeOfMeasurementOffset __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable distance __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable errorMargin __attribute__((unavailable));
@property (copy, nonatomic) MTRProximityRangingClusterRDRStruct * _Nullable rdr __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable detectedAttackLevel __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable rssi __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable txPower __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRProximityRangingClusterBLERangingDeviceRoleConfigStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull role __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull peerBLEDeviceID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull blerbcSecurityMode __attribute__((unavailable));
@property (copy, nonatomic) NSData * _Nullable sessionKey __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRProximityRangingClusterBLTChannelSoundingDeviceRoleConfigStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull role __attribute__((unavailable));
@property (copy, nonatomic) NSData * _Nonnull peerBLTDevIK __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable bltcsMode __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull bltcsSecurityLevel __attribute__((unavailable));
@property (copy, nonatomic) NSData * _Nonnull ltk __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRProximityRangingClusterRangingCapabilitiesStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull technology __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull frequencyBand __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull bandwidth __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull supportedRangingRoles __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull rdrCapability __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull periodicRangingSupport __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable maxConcurrentSessions __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRProximityRangingClusterRangingConstraintStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull technology __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull role __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable enabled __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable minRangingInterval __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable maxSessionDuration __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable maxRangingInstances __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRProximityRangingClusterRangingTriggerConditionStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull startTime __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull endTime __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable rangingInstanceInterval __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRProximityRangingClusterReportingConditionStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable minDistanceCondition __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable maxDistanceCondition __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable errorMarginCondition __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRProximityRangingClusterWiFiRangingDeviceRoleConfigStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull role __attribute__((unavailable));
@property (copy, nonatomic) NSData * _Nonnull peerWiFiDevIK __attribute__((unavailable));
@property (copy, nonatomic) NSData * _Nonnull pmk __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRProximityRangingClusterRangingResultEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull sessionID __attribute__((unavailable));
@property (copy, nonatomic) MTRProximityRangingClusterRangingMeasurementDataStruct * _Nonnull rangingResultData __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRProximityRangingClusterRangingSessionStatusEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull sessionID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull status __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRNetworkIdentityManagementClusterActiveNetworkIdentityStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull index __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull type __attribute__((unavailable));
@property (copy, nonatomic) NSData * _Nonnull identifier __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull createdTimestamp __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull current __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable remainingClients __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRNetworkIdentityManagementClusterClientStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull clientIndex __attribute__((unavailable));
@property (copy, nonatomic) NSData * _Nonnull clientIdentifier __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull clientIdentityType __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable networkIdentityIndex __attribute__((unavailable));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRThreadNetworkDirectoryClusterThreadNetworkStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSData * _Nonnull extendedPanID API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSString * _Nonnull networkName API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull channel API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull activeTimestamp API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRCommissioningProxyClusterScanResultStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSData * _Nullable address __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull transport __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull discriminator __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull vendorID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull productID __attribute__((unavailable));
@property (copy, nonatomic) NSData * _Nullable extendedData __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable wiFiBand __attribute__((unavailable));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRChannelClusterProgramCastStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSString * _Nonnull name API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSString * _Nonnull role API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRChannelClusterProgramCategoryStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSString * _Nonnull category API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSString * _Nullable subCategory API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRChannelClusterSeriesInfoStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSString * _Nonnull season API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSString * _Nonnull episode API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTRChannelClusterChannelInfoStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull majorNumber API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nonnull minorNumber API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSString * _Nullable name API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSString * _Nullable callSign API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSString * _Nullable affiliateCallSign API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSString * _Nullable identifier API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nullable type API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTRChannelClusterChannelInfo : MTRChannelClusterChannelInfoStruct
@property (copy, nonatomic) NSNumber * _Nonnull majorNumber API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nonnull minorNumber API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSString * _Nullable name API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSString * _Nullable callSign API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSString * _Nullable affiliateCallSign API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRChannelClusterProgramStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSString * _Nonnull identifier API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) MTRChannelClusterChannelInfoStruct * _Nonnull channel API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull startTime API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull endTime API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSString * _Nonnull title API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSString * _Nullable subtitle API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSString * _Nullable descriptionString API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSArray * _Nullable audioLanguages API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSArray * _Nullable ratings API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSString * _Nullable thumbnailUrl __attribute__((unavailable)) API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSString * _Nullable posterArtUrl __attribute__((unavailable)) API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSString * _Nullable dvbiUrl __attribute__((unavailable)) API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSString * _Nullable releaseDate API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSString * _Nullable parentalGuidanceText API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nullable recordingFlag API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) MTRChannelClusterSeriesInfoStruct * _Nullable seriesInfo API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSArray * _Nullable categoryList API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSArray * _Nullable castList API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSArray * _Nullable externalIDList __attribute__((unavailable)) API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRChannelClusterPageTokenStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable limit API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSString * _Nullable after API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSString * _Nullable before API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRChannelClusterChannelPagingStruct : NSObject <NSCopying>
@property (copy, nonatomic) MTRChannelClusterPageTokenStruct * _Nullable previousToken API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) MTRChannelClusterPageTokenStruct * _Nullable nextToken API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRChannelClusterAdditionalInfoStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSString * _Nonnull name __attribute__((unavailable));
@property (copy, nonatomic) NSString * _Nonnull value __attribute__((unavailable));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTRChannelClusterLineupInfoStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSString * _Nonnull operatorName API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSString * _Nullable lineupName API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSString * _Nullable postalCode API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nonnull lineupInfoType API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTRChannelClusterLineupInfo : MTRChannelClusterLineupInfoStruct
@property (copy, nonatomic) NSString * _Nonnull operatorName API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSString * _Nullable lineupName API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSString * _Nullable postalCode API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nonnull lineupInfoType API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTRTargetNavigatorClusterTargetInfoStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull identifier API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSString * _Nonnull name API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTRTargetNavigatorClusterTargetInfo : MTRTargetNavigatorClusterTargetInfoStruct
@property (copy, nonatomic) NSNumber * _Nonnull identifier API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSString * _Nonnull name API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRTargetNavigatorClusterTargetUpdatedEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSArray * _Nonnull targetList API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull currentTarget API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSData * _Nonnull data API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRMediaPlaybackClusterTrackAttributesStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSString * _Nonnull languageCode __attribute__((unavailable));
@property (copy, nonatomic) NSArray * _Nullable characteristics __attribute__((unavailable));
@property (copy, nonatomic) NSString * _Nullable displayName __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRMediaPlaybackClusterTrackStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSString * _Nonnull id __attribute__((unavailable));
@property (copy, nonatomic) MTRMediaPlaybackClusterTrackAttributesStruct * _Nullable trackAttributes __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRMediaPlaybackClusterContentInfoStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull contentType __attribute__((unavailable));
@property (copy, nonatomic) NSString * _Nullable title __attribute__((unavailable));
@property (copy, nonatomic) NSString * _Nullable show __attribute__((unavailable));
@property (copy, nonatomic) NSString * _Nullable season __attribute__((unavailable));
@property (copy, nonatomic) NSString * _Nullable episode __attribute__((unavailable));
@property (copy, nonatomic) NSString * _Nullable provider __attribute__((unavailable));
@property (copy, nonatomic) NSString * _Nullable artist __attribute__((unavailable));
@property (copy, nonatomic) NSString * _Nullable album __attribute__((unavailable));
@property (copy, nonatomic) NSString * _Nullable track __attribute__((unavailable));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTRMediaPlaybackClusterPlaybackPositionStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull updatedAt API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nullable position API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTRMediaPlaybackClusterPlaybackPosition : MTRMediaPlaybackClusterPlaybackPositionStruct
@property (copy, nonatomic) NSNumber * _Nonnull updatedAt API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nullable position API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRMediaPlaybackClusterStateChangedEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull currentState API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull startTime API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull duration API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) MTRMediaPlaybackClusterPlaybackPositionStruct * _Nonnull sampledPosition API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull playbackSpeed API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull seekRangeEnd API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull seekRangeStart API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSData * _Nullable data API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull audioAdvanceUnmuted API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTRMediaInputClusterInputInfoStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull index API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nonnull inputType API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSString * _Nonnull name API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSString * _Nonnull descriptionString API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTRMediaInputClusterInputInfo : MTRMediaInputClusterInputInfoStruct
@property (copy, nonatomic) NSNumber * _Nonnull index API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nonnull inputType API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSString * _Nonnull name API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSString * _Nonnull descriptionString API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTRContentLauncherClusterDimensionStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull width API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nonnull height API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nonnull metric API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTRContentLauncherClusterDimension : MTRContentLauncherClusterDimensionStruct
@property (copy, nonatomic) NSNumber * _Nonnull width API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nonnull height API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nonnull metric API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRContentLauncherClusterContentAppInfo : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull contentAppVendorID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull contentAppProductID __attribute__((unavailable));
@property (copy, nonatomic) NSString * _Nonnull data __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRContentLauncherClusterLaunchUrlInfo : NSObject <NSCopying>
@property (copy, nonatomic) NSString * _Nonnull url __attribute__((unavailable));
@property (copy, nonatomic) NSString * _Nullable data __attribute__((unavailable));
@property (copy, nonatomic) NSString * _Nullable contentType __attribute__((unavailable));
@property (copy, nonatomic) NSArray * _Nullable contentHeaders __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable offsetMillisecs __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable queueType __attribute__((unavailable));
@property (copy, nonatomic) NSString * _Nullable nextUrl __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRContentLauncherClusterReplicationInfo : NSObject <NSCopying>
@property (copy, nonatomic) MTRContentLauncherClusterLaunchUrlInfo * _Nullable launchUrlInfo __attribute__((unavailable));
@property (copy, nonatomic) MTRContentLauncherClusterContentAppInfo * _Nullable contentAppInfo __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRContentLauncherClusterTrackPreferenceStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSString * _Nonnull languageCode __attribute__((unavailable));
@property (copy, nonatomic) NSArray * _Nullable characteristics __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull audioOutputIndex __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRContentLauncherClusterPlaybackPreferencesStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull playbackPosition __attribute__((unavailable));
@property (copy, nonatomic) MTRContentLauncherClusterTrackPreferenceStruct * _Nonnull textTrack __attribute__((unavailable));
@property (copy, nonatomic) NSArray * _Nullable audioTracks __attribute__((unavailable));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTRContentLauncherClusterAdditionalInfoStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSString * _Nonnull name API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSString * _Nonnull value API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTRContentLauncherClusterAdditionalInfo : MTRContentLauncherClusterAdditionalInfoStruct
@property (copy, nonatomic) NSString * _Nonnull name API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSString * _Nonnull value API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTRContentLauncherClusterParameterStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull type API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSString * _Nonnull value API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSArray * _Nullable externalIDList API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTRContentLauncherClusterParameter : MTRContentLauncherClusterParameterStruct
@property (copy, nonatomic) NSNumber * _Nonnull type API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSString * _Nonnull value API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSArray * _Nullable externalIDList API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTRContentLauncherClusterContentSearchStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSArray * _Nonnull parameterList API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTRContentLauncherClusterContentSearch : MTRContentLauncherClusterContentSearchStruct
@property (copy, nonatomic) NSArray * _Nonnull parameterList API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTRContentLauncherClusterStyleInformationStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSString * _Nullable imageURL API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSString * _Nullable imageUrl API_DEPRECATED("No longer supported.", ios(16.4, 16.4), macos(13.3, 13.3), tvos(16.4, 16.4), watchos(9.4, 9.4));
@property (copy, nonatomic) NSString * _Nullable color API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) MTRContentLauncherClusterDimensionStruct * _Nullable size API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTRContentLauncherClusterStyleInformation : MTRContentLauncherClusterStyleInformationStruct
@property (copy, nonatomic) NSString * _Nullable color API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) MTRContentLauncherClusterDimensionStruct * _Nullable size API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTRContentLauncherClusterBrandingInformationStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSString * _Nonnull providerName API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) MTRContentLauncherClusterStyleInformationStruct * _Nullable background API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) MTRContentLauncherClusterStyleInformationStruct * _Nullable logo API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) MTRContentLauncherClusterStyleInformationStruct * _Nullable progressBar API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) MTRContentLauncherClusterStyleInformationStruct * _Nullable splash API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) MTRContentLauncherClusterStyleInformationStruct * _Nullable waterMark API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTRContentLauncherClusterBrandingInformation : MTRContentLauncherClusterBrandingInformationStruct
@property (copy, nonatomic) NSString * _Nonnull providerName API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) MTRContentLauncherClusterStyleInformationStruct * _Nullable background API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) MTRContentLauncherClusterStyleInformationStruct * _Nullable logo API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) MTRContentLauncherClusterStyleInformationStruct * _Nullable progressBar API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) MTRContentLauncherClusterStyleInformationStruct * _Nullable splash API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) MTRContentLauncherClusterStyleInformationStruct * _Nullable waterMark API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRContentLauncherClusterContentPresetStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull presetID __attribute__((unavailable));
@property (copy, nonatomic) NSString * _Nonnull presetName __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRContentLauncherClusterContentReplicationEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull status __attribute__((unavailable));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTRAudioOutputClusterOutputInfoStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull index API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nonnull outputType API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSString * _Nonnull name API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTRAudioOutputClusterOutputInfo : MTRAudioOutputClusterOutputInfoStruct
@property (copy, nonatomic) NSNumber * _Nonnull index API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nonnull outputType API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSString * _Nonnull name API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTRApplicationLauncherClusterApplicationStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull catalogVendorID API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nonnull catalogVendorId API_DEPRECATED("No longer supported.", ios(16.4, 16.4), macos(13.3, 13.3), tvos(16.4, 16.4), watchos(9.4, 9.4));
@property (copy, nonatomic) NSString * _Nonnull applicationID API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSString * _Nonnull applicationId API_DEPRECATED("No longer supported.", ios(16.4, 16.4), macos(13.3, 13.3), tvos(16.4, 16.4), watchos(9.4, 9.4));
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTRApplicationLauncherClusterApplication : MTRApplicationLauncherClusterApplicationStruct
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTRApplicationLauncherClusterApplicationEPStruct : NSObject <NSCopying>
@property (copy, nonatomic) MTRApplicationLauncherClusterApplicationStruct * _Nonnull application API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nullable endpoint API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTRApplicationLauncherClusterApplicationEP : MTRApplicationLauncherClusterApplicationEPStruct
@property (copy, nonatomic) MTRApplicationLauncherClusterApplicationStruct * _Nonnull application API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nullable endpoint API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTRApplicationBasicClusterApplicationStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull catalogVendorID API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nonnull catalogVendorId API_DEPRECATED("No longer supported.", ios(16.4, 16.4), macos(13.3, 13.3), tvos(16.4, 16.4), watchos(9.4, 9.4));
@property (copy, nonatomic) NSString * _Nonnull applicationID API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSString * _Nonnull applicationId API_DEPRECATED("No longer supported.", ios(16.4, 16.4), macos(13.3, 13.3), tvos(16.4, 16.4), watchos(9.4, 9.4));
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTRApplicationBasicClusterApplicationBasicApplication : MTRApplicationBasicClusterApplicationStruct
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRAccountLoginClusterLoggedOutEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable node API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull fabricIndex __attribute__((unavailable)) API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRContentControlClusterTimePeriodStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull startHour __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull startMinute __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull endHour __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull endMinute __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRContentControlClusterTimeWindowStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable timeWindowIndex __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull dayOfWeek __attribute__((unavailable));
@property (copy, nonatomic) NSArray * _Nonnull timePeriod __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRContentControlClusterAppInfoStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull catalogVendorID __attribute__((unavailable));
@property (copy, nonatomic) NSString * _Nonnull applicationID __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRContentControlClusterBlockChannelStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable blockChannelIndex __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull majorNumber __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull minorNumber __attribute__((unavailable));
@property (copy, nonatomic) NSString * _Nullable identifier __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRContentControlClusterRatingNameStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSString * _Nonnull ratingName __attribute__((unavailable));
@property (copy, nonatomic) NSString * _Nullable ratingNameDesc __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRContentControlClusterRemainingScreenTimeExpiredEvent : NSObject <NSCopying>
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRContentControlClusterEnteringBlockContentTimeWindowEvent : NSObject <NSCopying>
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRMediaFileManagementClusterFileDescriptionStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull fileID __attribute__((unavailable));
@property (copy, nonatomic) NSString * _Nonnull name __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull size __attribute__((unavailable));
@property (copy, nonatomic) NSString * _Nonnull mimeType __attribute__((unavailable));
@property (copy, nonatomic) NSString * _Nonnull imageURI __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRMediaFileManagementClusterSharedFilesAddedEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull requestID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull responseID __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRZoneManagementClusterTwoDCartesianVertexStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull x __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull y __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRZoneManagementClusterTwoDCartesianZoneStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSString * _Nonnull name __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull use __attribute__((unavailable));
@property (copy, nonatomic) NSArray * _Nonnull vertices __attribute__((unavailable));
@property (copy, nonatomic) NSString * _Nullable color __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRZoneManagementClusterZoneInformationStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull zoneID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull zoneType __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull zoneSource __attribute__((unavailable));
@property (copy, nonatomic) MTRZoneManagementClusterTwoDCartesianZoneStruct * _Nullable twoDCartesianZone __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable nodeID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable endpointID __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRZoneManagementClusterZoneTriggerControlStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull zoneID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull initialDuration __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull augmentationDuration __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull maxDuration __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull blindDuration __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable sensitivity __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRZoneManagementClusterZoneTriggeredEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull zone __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull reason __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable nodeID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable endpointID __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRZoneManagementClusterZoneStoppedEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull zone __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull reason __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable nodeID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable endpointID __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRCameraAVStreamManagementClusterVideoResolutionStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull width __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull height __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRCameraAVStreamManagementClusterVideoStreamStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull videoStreamID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull streamUsage __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull videoCodec __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull minFrameRate __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull maxFrameRate __attribute__((unavailable));
@property (copy, nonatomic) MTRCameraAVStreamManagementClusterVideoResolutionStruct * _Nonnull minResolution __attribute__((unavailable));
@property (copy, nonatomic) MTRCameraAVStreamManagementClusterVideoResolutionStruct * _Nonnull maxResolution __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull minBitRate __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull maxBitRate __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull keyFrameInterval __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable watermarkEnabled __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable osdEnabled __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull referenceCount __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRCameraAVStreamManagementClusterSnapshotStreamStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull snapshotStreamID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull imageCodec __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull frameRate __attribute__((unavailable));
@property (copy, nonatomic) MTRCameraAVStreamManagementClusterVideoResolutionStruct * _Nonnull minResolution __attribute__((unavailable));
@property (copy, nonatomic) MTRCameraAVStreamManagementClusterVideoResolutionStruct * _Nonnull maxResolution __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull quality __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull referenceCount __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull encodedPixels __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull hardwareEncoder __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable watermarkEnabled __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable osdEnabled __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRCameraAVStreamManagementClusterSnapshotCapabilitiesStruct : NSObject <NSCopying>
@property (copy, nonatomic) MTRCameraAVStreamManagementClusterVideoResolutionStruct * _Nonnull resolution __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull maxFrameRate __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull imageCodec __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull requiresEncodedPixels __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable requiresHardwareEncoder __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRCameraAVStreamManagementClusterRateDistortionTradeOffPointsStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull codec __attribute__((unavailable));
@property (copy, nonatomic) MTRCameraAVStreamManagementClusterVideoResolutionStruct * _Nonnull resolution __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull minBitRate __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRCameraAVStreamManagementClusterAudioCapabilitiesStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull maxNumberOfChannels __attribute__((unavailable));
@property (copy, nonatomic) NSArray * _Nonnull supportedCodecs __attribute__((unavailable));
@property (copy, nonatomic) NSArray * _Nonnull supportedSampleRates __attribute__((unavailable));
@property (copy, nonatomic) NSArray * _Nonnull supportedBitDepths __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRCameraAVStreamManagementClusterAudioStreamStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull audioStreamID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull streamUsage __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull audioCodec __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull channelCount __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull sampleRate __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull bitRate __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull bitDepth __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull referenceCount __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRCameraAVStreamManagementClusterVideoSensorParamsStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull sensorWidth __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull sensorHeight __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull maxFPS __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable maxHDRFPS __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRCameraAVSettingsUserLevelManagementClusterMPTZStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable pan __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable tilt __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable zoom __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRCameraAVSettingsUserLevelManagementClusterMPTZPresetStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull presetID __attribute__((unavailable));
@property (copy, nonatomic) NSString * _Nonnull name __attribute__((unavailable));
@property (copy, nonatomic) MTRCameraAVSettingsUserLevelManagementClusterMPTZStruct * _Nonnull settings __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRCameraAVSettingsUserLevelManagementClusterDPTZStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull videoStreamID __attribute__((unavailable));
@property (copy, nonatomic) MTRDataTypeViewportStruct * _Nonnull viewport __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRWebRTCTransportProviderClusterSFrameStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull cipherSuite __attribute__((unavailable));
@property (copy, nonatomic) NSData * _Nonnull baseKey __attribute__((unavailable));
@property (copy, nonatomic) NSData * _Nonnull kid __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRPushAVStreamTransportClusterTransportMotionTriggerTimeControlStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull initialDuration __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull augmentationDuration __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull maxDuration __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull blindDuration __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRPushAVStreamTransportClusterTransportZoneOptionsStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable zone __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable sensitivity __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRPushAVStreamTransportClusterAudioStreamStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSString * _Nonnull audioStreamName __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull audioStreamID __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRPushAVStreamTransportClusterVideoStreamStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSString * _Nonnull videoStreamName __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull videoStreamID __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRPushAVStreamTransportClusterTransportTriggerOptionsStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull triggerType __attribute__((unavailable));
@property (copy, nonatomic) NSArray * _Nullable motionZones __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable motionSensitivity __attribute__((unavailable));
@property (copy, nonatomic) MTRPushAVStreamTransportClusterTransportMotionTriggerTimeControlStruct * _Nullable motionTimeControl __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable maxPreRollLen __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRPushAVStreamTransportClusterCMAFContainerOptionsStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull cmafInterface __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull segmentDuration __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull chunkDuration __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable sessionGroup __attribute__((unavailable));
@property (copy, nonatomic) NSString * _Nullable trackName __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable metadataEnabled __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRPushAVStreamTransportClusterContainerOptionsStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull containerType __attribute__((unavailable));
@property (copy, nonatomic) MTRPushAVStreamTransportClusterCMAFContainerOptionsStruct * _Nullable cmafContainerOptions __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRPushAVStreamTransportClusterTransportOptionsStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull streamUsage __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable videoStreamID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable audioStreamID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull tlsEndpointID __attribute__((unavailable));
@property (copy, nonatomic) NSString * _Nonnull url __attribute__((unavailable));
@property (copy, nonatomic) MTRPushAVStreamTransportClusterTransportTriggerOptionsStruct * _Nonnull triggerOptions __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull ingestMethod __attribute__((unavailable));
@property (copy, nonatomic) MTRPushAVStreamTransportClusterContainerOptionsStruct * _Nonnull containerOptions __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable expiryTime __attribute__((unavailable));
@property (copy, nonatomic) NSArray * _Nullable videoStreams __attribute__((unavailable));
@property (copy, nonatomic) NSArray * _Nullable audioStreams __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRPushAVStreamTransportClusterTransportConfigurationStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull connectionID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull transportStatus __attribute__((unavailable));
@property (copy, nonatomic) MTRPushAVStreamTransportClusterTransportOptionsStruct * _Nullable transportOptions __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull fabricIndex __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRPushAVStreamTransportClusterSupportedFormatStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull containerFormat __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull ingestMethod __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRPushAVStreamTransportClusterPushTransportBeginEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull connectionID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull triggerType __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable activationReason __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable containerType __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable cmafSessionNumber __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRPushAVStreamTransportClusterPushTransportEndEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull connectionID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable containerType __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable cmafSessionNumber __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRChimeClusterChimeSoundStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull chimeID __attribute__((unavailable));
@property (copy, nonatomic) NSString * _Nonnull name __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRChimeClusterChimeStartedPlayingEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull chimeID __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRAVAnalysisClusterAnalysisStreamStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull analysisStreamID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable webRTCEndpointID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable pushAVEndpointID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull analysisStreamState __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRAVAnalysisClusterContextTriggerStruct : NSObject <NSCopying>
@property (copy, nonatomic) MTRDataTypeSemanticTagStruct * _Nonnull context __attribute__((unavailable));
@property (copy, nonatomic) NSArray * _Nullable zoneIDs __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRAVAnalysisClusterTrackedContext : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull identifiedContextID __attribute__((unavailable));
@property (copy, nonatomic) MTRDataTypeSemanticTagStruct * _Nonnull identifiedContext __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable previousZone __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable currentZone __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull startTime __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable endTime __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRAVAnalysisClusterAnalysisSessionStartEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull sessionID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable sourceNodeId __attribute__((unavailable));
@property (copy, nonatomic) NSArray * _Nullable triggeredZones __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRAVAnalysisClusterAnalysisSessionEndEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull sessionID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable sourceNodeId __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRAVAnalysisClusterPerceivedContextEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull sessionID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable sourceNodeId __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable sourceStartTimestamp __attribute__((unavailable));
@property (getter=getNewIdentifiedContexts, copy, nonatomic) NSArray * _Nullable newIdentifiedContexts __attribute__((unavailable));
@property (copy, nonatomic) NSArray * _Nullable currentIdentifiedContexts __attribute__((unavailable));
@property (copy, nonatomic) NSArray * _Nullable expiredContexts __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRCommodityTariffClusterPeakPeriodStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull severity __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull peakPeriod __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRCommodityTariffClusterAuxiliaryLoadSwitchSettingsStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull number __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull requiredState __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRCommodityTariffClusterTariffPriceStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull priceType __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable price __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable priceLevel __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRCommodityTariffClusterTariffComponentStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull tariffComponentID __attribute__((unavailable));
@property (copy, nonatomic) MTRCommodityTariffClusterTariffPriceStruct * _Nullable price __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable friendlyCredit __attribute__((unavailable));
@property (copy, nonatomic) MTRCommodityTariffClusterAuxiliaryLoadSwitchSettingsStruct * _Nullable auxiliaryLoad __attribute__((unavailable));
@property (copy, nonatomic) MTRCommodityTariffClusterPeakPeriodStruct * _Nullable peakPeriod __attribute__((unavailable));
@property (copy, nonatomic) MTRDataTypePowerThresholdStruct * _Nullable powerThreshold __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable threshold __attribute__((unavailable));
@property (copy, nonatomic) NSString * _Nullable label __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable predicted __attribute__((unavailable));
@property (copy, nonatomic) NSString * _Nullable externalID __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRCommodityTariffClusterCalendarPeriodStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable startDate __attribute__((unavailable));
@property (copy, nonatomic) NSArray * _Nonnull dayPatternIDs __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRCommodityTariffClusterDayEntryStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull dayEntryID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull startTime __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable duration __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable randomizationOffset __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable randomizationType __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRCommodityTariffClusterDayPatternStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull dayPatternID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull daysOfWeek __attribute__((unavailable));
@property (copy, nonatomic) NSArray * _Nonnull dayEntryIDs __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRCommodityTariffClusterDayStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull date __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull dayType __attribute__((unavailable));
@property (copy, nonatomic) NSArray * _Nonnull dayEntryIDs __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRCommodityTariffClusterTariffInformationStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSString * _Nullable tariffLabel __attribute__((unavailable));
@property (copy, nonatomic) NSString * _Nullable providerName __attribute__((unavailable));
@property (copy, nonatomic) MTRDataTypeCurrencyStruct * _Nullable currency __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable blockMode __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRCommodityTariffClusterTariffPeriodStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSString * _Nullable label __attribute__((unavailable));
@property (copy, nonatomic) NSArray * _Nonnull dayEntryIDs __attribute__((unavailable));
@property (copy, nonatomic) NSArray * _Nonnull tariffComponentIDs __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTREcosystemInformationClusterDeviceTypeStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull deviceType __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull revision __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTREcosystemInformationClusterEcosystemDeviceStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSString * _Nullable deviceName __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable deviceNameLastEdit __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull bridgedEndpoint __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull originalEndpoint __attribute__((unavailable));
@property (copy, nonatomic) NSArray * _Nonnull deviceTypes __attribute__((unavailable));
@property (copy, nonatomic) NSArray * _Nonnull uniqueLocationIDs __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull uniqueLocationIDsLastEdit __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull fabricIndex __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTREcosystemInformationClusterEcosystemLocationStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSString * _Nonnull uniqueLocationID __attribute__((unavailable));
@property (copy, nonatomic) MTRDataTypeLocationDescriptorStruct * _Nonnull locationDescriptor __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull locationDescriptorLastEdit __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull fabricIndex __attribute__((unavailable));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRCommissionerControlClusterCommissioningRequestResultEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull requestID API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull clientNodeID API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull statusCode API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull fabricIndex API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRJointFabricDatastoreClusterDatastoreStatusEntryStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull state __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull updateTimestamp __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull failureCode __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRJointFabricDatastoreClusterDatastoreNodeKeySetEntryStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull nodeID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull groupKeySetID __attribute__((unavailable));
@property (copy, nonatomic) MTRJointFabricDatastoreClusterDatastoreStatusEntryStruct * _Nonnull statusEntry __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRJointFabricDatastoreClusterDatastoreNodeInformationEntryStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull nodeID __attribute__((unavailable));
@property (copy, nonatomic) NSString * _Nonnull friendlyName __attribute__((unavailable));
@property (copy, nonatomic) MTRJointFabricDatastoreClusterDatastoreStatusEntryStruct * _Nonnull commissioningStatusEntry __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRJointFabricDatastoreClusterDatastoreEndpointGroupIDEntryStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull nodeID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull endpointID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull groupID __attribute__((unavailable));
@property (copy, nonatomic) MTRJointFabricDatastoreClusterDatastoreStatusEntryStruct * _Nonnull statusEntry __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRJointFabricDatastoreClusterDatastoreBindingTargetStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable node __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable group __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable endpoint __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable cluster __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRJointFabricDatastoreClusterDatastoreEndpointBindingEntryStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull nodeID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull endpointID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull listID __attribute__((unavailable));
@property (copy, nonatomic) MTRJointFabricDatastoreClusterDatastoreBindingTargetStruct * _Nonnull binding __attribute__((unavailable));
@property (copy, nonatomic) MTRJointFabricDatastoreClusterDatastoreStatusEntryStruct * _Nonnull statusEntry __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRJointFabricDatastoreClusterDatastoreAccessControlTargetStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable cluster __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable endpoint __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable deviceType __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRJointFabricDatastoreClusterDatastoreAccessControlEntryStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull privilege __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull authMode __attribute__((unavailable));
@property (copy, nonatomic) NSArray * _Nullable subjects __attribute__((unavailable));
@property (copy, nonatomic) NSArray * _Nullable targets __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRJointFabricDatastoreClusterDatastoreACLEntryStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull nodeID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull listID __attribute__((unavailable));
@property (copy, nonatomic) MTRJointFabricDatastoreClusterDatastoreAccessControlEntryStruct * _Nonnull aclEntry __attribute__((unavailable));
@property (copy, nonatomic) MTRJointFabricDatastoreClusterDatastoreStatusEntryStruct * _Nonnull statusEntry __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRJointFabricDatastoreClusterDatastoreAdministratorInformationEntryStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull nodeID __attribute__((unavailable));
@property (copy, nonatomic) NSString * _Nonnull friendlyName __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull vendorID __attribute__((unavailable));
@property (copy, nonatomic) NSData * _Nonnull icac __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRJointFabricDatastoreClusterDatastoreEndpointEntryStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull endpointID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull nodeID __attribute__((unavailable));
@property (copy, nonatomic) NSString * _Nonnull friendlyName __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRJointFabricDatastoreClusterDatastoreGroupInformationEntryStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull groupID __attribute__((unavailable));
@property (copy, nonatomic) NSString * _Nonnull friendlyName __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable groupKeySetID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable groupCAT __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable groupCATVersion __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull groupPermission __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRJointFabricDatastoreClusterDatastoreGroupKeySetStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull groupKeySetID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull groupKeySecurityPolicy __attribute__((unavailable));
@property (copy, nonatomic) NSData * _Nullable epochKey0 __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable epochStartTime0 __attribute__((unavailable));
@property (copy, nonatomic) NSData * _Nullable epochKey1 __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable epochStartTime1 __attribute__((unavailable));
@property (copy, nonatomic) NSData * _Nullable epochKey2 __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable epochStartTime2 __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRTLSCertificateManagementClusterTLSCertStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull caid __attribute__((unavailable));
@property (copy, nonatomic) NSData * _Nullable certificate __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull fabricIndex __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRTLSCertificateManagementClusterTLSClientCertificateDetailStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull ccdid __attribute__((unavailable));
@property (copy, nonatomic) NSData * _Nullable clientCertificate __attribute__((unavailable));
@property (copy, nonatomic) NSArray * _Nullable intermediateCertificates __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull fabricIndex __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRTLSClientManagementClusterTLSEndpointStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull endpointID __attribute__((unavailable));
@property (copy, nonatomic) NSData * _Nonnull hostname __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull port __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull caid __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable ccdid __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull referenceCount __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull fabricIndex __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRCommodityMeteringClusterMeteredQuantityStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSArray * _Nonnull tariffComponentIDs __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull quantity __attribute__((unavailable));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTRUnitTestingClusterSimpleStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull a API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nonnull b API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nonnull c API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSData * _Nonnull d API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSString * _Nonnull e API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nonnull f API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nonnull g API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nonnull h API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nullable i __attribute__((unavailable)) API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTRTestClusterClusterSimpleStruct : MTRUnitTestingClusterSimpleStruct
@property (copy, nonatomic) NSNumber * _Nonnull a API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nonnull b API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nonnull c API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSData * _Nonnull d API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSString * _Nonnull e API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nonnull f API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nonnull g API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nonnull h API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTRUnitTestingClusterTestFabricScoped : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull fabricSensitiveInt8u API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nullable optionalFabricSensitiveInt8u API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nullable nullableFabricSensitiveInt8u API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nullable nullableOptionalFabricSensitiveInt8u API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSString * _Nonnull fabricSensitiveCharString API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) MTRUnitTestingClusterSimpleStruct * _Nonnull fabricSensitiveStruct API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSArray * _Nonnull fabricSensitiveInt8uList API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nonnull fabricIndex API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTRTestClusterClusterTestFabricScoped : MTRUnitTestingClusterTestFabricScoped
@property (copy, nonatomic) NSNumber * _Nonnull fabricSensitiveInt8u API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nullable optionalFabricSensitiveInt8u API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nullable nullableFabricSensitiveInt8u API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nullable nullableOptionalFabricSensitiveInt8u API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSString * _Nonnull fabricSensitiveCharString API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) MTRTestClusterClusterSimpleStruct * _Nonnull fabricSensitiveStruct API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSArray * _Nonnull fabricSensitiveInt8uList API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nonnull fabricIndex API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTRUnitTestingClusterNullablesAndOptionalsStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable nullableInt API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nullable optionalInt API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nullable nullableOptionalInt API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSString * _Nullable nullableString API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSString * _Nullable optionalString API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSString * _Nullable nullableOptionalString API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) MTRUnitTestingClusterSimpleStruct * _Nullable nullableStruct API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) MTRUnitTestingClusterSimpleStruct * _Nullable optionalStruct API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) MTRUnitTestingClusterSimpleStruct * _Nullable nullableOptionalStruct API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSArray * _Nullable nullableList API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSArray * _Nullable optionalList API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSArray * _Nullable nullableOptionalList API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTRTestClusterClusterNullablesAndOptionalsStruct : MTRUnitTestingClusterNullablesAndOptionalsStruct
@property (copy, nonatomic) NSNumber * _Nullable nullableInt API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nullable optionalInt API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nullable nullableOptionalInt API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSString * _Nullable nullableString API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSString * _Nullable optionalString API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSString * _Nullable nullableOptionalString API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) MTRTestClusterClusterSimpleStruct * _Nullable nullableStruct API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) MTRTestClusterClusterSimpleStruct * _Nullable optionalStruct API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) MTRTestClusterClusterSimpleStruct * _Nullable nullableOptionalStruct API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSArray * _Nullable nullableList API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSArray * _Nullable optionalList API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSArray * _Nullable nullableOptionalList API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTRUnitTestingClusterNestedStruct : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull a API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nonnull b API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) MTRUnitTestingClusterSimpleStruct * _Nonnull c API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) MTRDataTypeTestGlobalStruct * _Nullable d __attribute__((unavailable)) API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTRTestClusterClusterNestedStruct : MTRUnitTestingClusterNestedStruct
@property (copy, nonatomic) NSNumber * _Nonnull a API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nonnull b API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) MTRTestClusterClusterSimpleStruct * _Nonnull c API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTRUnitTestingClusterNestedStructList : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull a API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nonnull b API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) MTRUnitTestingClusterSimpleStruct * _Nonnull c API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSArray * _Nonnull d API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSArray * _Nonnull e API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSArray * _Nonnull f API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSArray * _Nonnull g API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTRTestClusterClusterNestedStructList : MTRUnitTestingClusterNestedStructList
@property (copy, nonatomic) NSNumber * _Nonnull a API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nonnull b API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) MTRTestClusterClusterSimpleStruct * _Nonnull c API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSArray * _Nonnull d API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSArray * _Nonnull e API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSArray * _Nonnull f API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSArray * _Nonnull g API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTRUnitTestingClusterDoubleNestedStructList : NSObject <NSCopying>
@property (copy, nonatomic) NSArray * _Nonnull a API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTRTestClusterClusterDoubleNestedStructList : MTRUnitTestingClusterDoubleNestedStructList
@property (copy, nonatomic) NSArray * _Nonnull a API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTRUnitTestingClusterTestListStructOctet : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull member1 API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSData * _Nonnull member2 API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTRTestClusterClusterTestListStructOctet : MTRUnitTestingClusterTestListStructOctet
@property (copy, nonatomic) NSNumber * _Nonnull member1 API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSData * _Nonnull member2 API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTRUnitTestingClusterTestEventEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull arg1 API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nonnull arg2 API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nonnull arg3 API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) MTRUnitTestingClusterSimpleStruct * _Nonnull arg4 API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSArray * _Nonnull arg5 API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSArray * _Nonnull arg6 API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTRTestClusterClusterTestEventEvent : MTRUnitTestingClusterTestEventEvent
@property (copy, nonatomic) NSNumber * _Nonnull arg1 API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nonnull arg2 API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nonnull arg3 API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) MTRTestClusterClusterSimpleStruct * _Nonnull arg4 API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSArray * _Nonnull arg5 API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSArray * _Nonnull arg6 API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTRUnitTestingClusterTestFabricScopedEventEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull fabricIndex API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTRTestClusterClusterTestFabricScopedEventEvent : MTRUnitTestingClusterTestFabricScopedEventEvent
@property (copy, nonatomic) NSNumber * _Nonnull fabricIndex API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRUnitTestingClusterTestDifferentVendorMeiEventEvent : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull arg1 __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRSampleMEIClusterPingCountEventEvent : NSObject <NSCopying>
@property (getter=getCount, copy, nonatomic) NSNumber * _Nonnull count __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull fabricIndex __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
