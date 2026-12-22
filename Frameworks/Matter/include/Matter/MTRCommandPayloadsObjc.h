#pragma once
#include <os/availability.h>
#import <Matter/MTRDefines.h>
#import <Matter/MTRStructsObjc.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRIdentifyClusterIdentifyParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull identifyTime API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRIdentifyClusterTriggerEffectParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull effectIdentifier API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull effectVariant API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRGroupsClusterAddGroupParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull groupID API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSString * _Nonnull groupName API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

@interface MTRGroupsClusterAddGroupParams(Deprecated)
@property (copy, nonatomic) NSNumber * _Nonnull groupId API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRGroupsClusterAddGroupResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull status API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull groupID API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0));
@end

@interface MTRGroupsClusterAddGroupResponseParams(Deprecated)
@property (copy, nonatomic) NSNumber * _Nonnull groupId API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRGroupsClusterViewGroupParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull groupID API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

@interface MTRGroupsClusterViewGroupParams(Deprecated)
@property (copy, nonatomic) NSNumber * _Nonnull groupId API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRGroupsClusterViewGroupResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull status API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull groupID API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSString * _Nonnull groupName API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0));
@end

@interface MTRGroupsClusterViewGroupResponseParams(Deprecated)
@property (copy, nonatomic) NSNumber * _Nonnull groupId API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRGroupsClusterGetGroupMembershipParams : NSObject <NSCopying>
@property (copy, nonatomic) NSArray * _Nonnull groupList API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRGroupsClusterGetGroupMembershipResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable capacity API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSArray * _Nonnull groupList API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRGroupsClusterRemoveGroupParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull groupID API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

@interface MTRGroupsClusterRemoveGroupParams(Deprecated)
@property (copy, nonatomic) NSNumber * _Nonnull groupId API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRGroupsClusterRemoveGroupResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull status API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull groupID API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0));
@end

@interface MTRGroupsClusterRemoveGroupResponseParams(Deprecated)
@property (copy, nonatomic) NSNumber * _Nonnull groupId API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRGroupsClusterRemoveAllGroupsParams : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRGroupsClusterAddGroupIfIdentifyingParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull groupID API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSString * _Nonnull groupName API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

@interface MTRGroupsClusterAddGroupIfIdentifyingParams(Deprecated)
@property (copy, nonatomic) NSNumber * _Nonnull groupId API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTROnOffClusterOffParams : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTROnOffClusterOnParams : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTROnOffClusterToggleParams : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTROnOffClusterOffWithEffectParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull effectIdentifier API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nonnull effectVariant API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

@interface MTROnOffClusterOffWithEffectParams(Deprecated)
@property (copy, nonatomic) NSNumber * _Nonnull effectId API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTROnOffClusterOnWithRecallGlobalSceneParams : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTROnOffClusterOnWithTimedOffParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull onOffControl API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull onTime API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull offWaitTime API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRLevelControlClusterMoveToLevelParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull level API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable transitionTime API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull optionsMask API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull optionsOverride API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRLevelControlClusterMoveParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull moveMode API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable rate API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull optionsMask API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull optionsOverride API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRLevelControlClusterStepParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull stepMode API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull stepSize API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable transitionTime API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull optionsMask API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull optionsOverride API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRLevelControlClusterStopParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull optionsMask API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull optionsOverride API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRLevelControlClusterMoveToLevelWithOnOffParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull level API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable transitionTime API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull optionsMask API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull optionsOverride API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRLevelControlClusterMoveWithOnOffParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull moveMode API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable rate API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull optionsMask API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull optionsOverride API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRLevelControlClusterStepWithOnOffParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull stepMode API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull stepSize API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable transitionTime API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull optionsMask API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull optionsOverride API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRLevelControlClusterStopWithOnOffParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull optionsMask API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull optionsOverride API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRLevelControlClusterMoveToClosestFrequencyParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull frequency API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRAccessControlClusterReviewFabricRestrictionsParams : NSObject <NSCopying>
@property (copy, nonatomic) NSArray * _Nonnull arl API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRAccessControlClusterReviewFabricRestrictionsResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull token API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRActionsClusterInstantActionParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull actionID API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable invokeID API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRActionsClusterInstantActionWithTransitionParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull actionID API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable invokeID API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull transitionTime API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRActionsClusterStartActionParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull actionID API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable invokeID API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRActionsClusterStartActionWithDurationParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull actionID API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable invokeID API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull duration API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRActionsClusterStopActionParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull actionID API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable invokeID API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRActionsClusterPauseActionParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull actionID API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable invokeID API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRActionsClusterPauseActionWithDurationParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull actionID API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable invokeID API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull duration API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRActionsClusterResumeActionParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull actionID API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable invokeID API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRActionsClusterEnableActionParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull actionID API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable invokeID API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRActionsClusterEnableActionWithDurationParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull actionID API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable invokeID API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull duration API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRActionsClusterDisableActionParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull actionID API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable invokeID API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRActionsClusterDisableActionWithDurationParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull actionID API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable invokeID API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull duration API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTRBasicClusterMfgSpecificPingParams : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTROTASoftwareUpdateProviderClusterQueryImageParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull vendorID API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nonnull productID API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nonnull softwareVersion API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSArray * _Nonnull protocolsSupported API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nullable hardwareVersion API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSString * _Nullable location API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nullable requestorCanConsent API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSData * _Nullable metadataForProvider API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTROtaSoftwareUpdateProviderClusterQueryImageParams : MTROTASoftwareUpdateProviderClusterQueryImageParams
@property (copy, nonatomic) NSNumber * _Nonnull softwareVersion API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSArray * _Nonnull protocolsSupported API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nullable hardwareVersion API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSString * _Nullable location API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nullable requestorCanConsent API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSData * _Nullable metadataForProvider API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

@interface MTROTASoftwareUpdateProviderClusterQueryImageParams(Deprecated)
@property (copy, nonatomic) NSNumber * _Nonnull vendorId API_DEPRECATED("No longer supported.", ios(16.4, 16.4), macos(13.3, 13.3), tvos(16.4, 16.4), watchos(9.4, 9.4));
@property (copy, nonatomic) NSNumber * _Nonnull productId API_DEPRECATED("No longer supported.", ios(16.4, 16.4), macos(13.3, 13.3), tvos(16.4, 16.4), watchos(9.4, 9.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTROTASoftwareUpdateProviderClusterQueryImageResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull status API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nullable delayedActionTime API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSString * _Nullable imageURI API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nullable softwareVersion API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSString * _Nullable softwareVersionString API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSData * _Nullable updateToken API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nullable userConsentNeeded API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSData * _Nullable metadataForRequestor API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0));
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTROtaSoftwareUpdateProviderClusterQueryImageResponseParams : MTROTASoftwareUpdateProviderClusterQueryImageResponseParams
@property (copy, nonatomic) NSNumber * _Nonnull status API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nullable delayedActionTime API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSString * _Nullable imageURI API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nullable softwareVersion API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSString * _Nullable softwareVersionString API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSData * _Nullable updateToken API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nullable userConsentNeeded API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSData * _Nullable metadataForRequestor API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTROTASoftwareUpdateProviderClusterApplyUpdateRequestParams : NSObject <NSCopying>
@property (copy, nonatomic) NSData * _Nonnull updateToken API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (getter=getNewVersion, copy, nonatomic) NSNumber * _Nonnull newVersion API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTROtaSoftwareUpdateProviderClusterApplyUpdateRequestParams : MTROTASoftwareUpdateProviderClusterApplyUpdateRequestParams
@property (copy, nonatomic) NSData * _Nonnull updateToken API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (getter=getNewVersion, copy, nonatomic) NSNumber * _Nonnull newVersion API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTROTASoftwareUpdateProviderClusterApplyUpdateResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull action API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nonnull delayedActionTime API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0));
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTROtaSoftwareUpdateProviderClusterApplyUpdateResponseParams : MTROTASoftwareUpdateProviderClusterApplyUpdateResponseParams
@property (copy, nonatomic) NSNumber * _Nonnull action API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nonnull delayedActionTime API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTROTASoftwareUpdateProviderClusterNotifyUpdateAppliedParams : NSObject <NSCopying>
@property (copy, nonatomic) NSData * _Nonnull updateToken API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nonnull softwareVersion API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTROtaSoftwareUpdateProviderClusterNotifyUpdateAppliedParams : MTROTASoftwareUpdateProviderClusterNotifyUpdateAppliedParams
@property (copy, nonatomic) NSData * _Nonnull updateToken API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nonnull softwareVersion API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTROTASoftwareUpdateRequestorClusterAnnounceOTAProviderParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull providerNodeID API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nonnull vendorID API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nonnull announcementReason API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSData * _Nullable metadataForNode API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nonnull endpoint API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTROtaSoftwareUpdateRequestorClusterAnnounceOtaProviderParams : MTROTASoftwareUpdateRequestorClusterAnnounceOTAProviderParams
@property (copy, nonatomic) NSNumber * _Nonnull announcementReason API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSData * _Nullable metadataForNode API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nonnull endpoint API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

@interface MTROTASoftwareUpdateRequestorClusterAnnounceOTAProviderParams(Deprecated)
@property (copy, nonatomic) NSNumber * _Nonnull providerNodeId API_DEPRECATED("No longer supported.", ios(16.4, 16.4), macos(13.3, 13.3), tvos(16.4, 16.4), watchos(9.4, 9.4));
@property (copy, nonatomic) NSNumber * _Nonnull vendorId API_DEPRECATED("No longer supported.", ios(16.4, 16.4), macos(13.3, 13.3), tvos(16.4, 16.4), watchos(9.4, 9.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRGeneralCommissioningClusterArmFailSafeParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull expiryLengthSeconds API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull breadcrumb API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRGeneralCommissioningClusterArmFailSafeResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull errorCode API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSString * _Nonnull debugText API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRGeneralCommissioningClusterSetRegulatoryConfigParams : NSObject <NSCopying>
@property (getter=getNewRegulatoryConfig, copy, nonatomic) NSNumber * _Nonnull newRegulatoryConfig API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSString * _Nonnull countryCode API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull breadcrumb API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRGeneralCommissioningClusterSetRegulatoryConfigResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull errorCode API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSString * _Nonnull debugText API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRGeneralCommissioningClusterCommissioningCompleteParams : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRGeneralCommissioningClusterCommissioningCompleteResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull errorCode API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSString * _Nonnull debugText API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRGeneralCommissioningClusterSetTCAcknowledgementsParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull tcVersion __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull tcUserResponse __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRGeneralCommissioningClusterSetTCAcknowledgementsResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull errorCode __attribute__((unavailable));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) __attribute__((unavailable));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRNetworkCommissioningClusterScanNetworksParams : NSObject <NSCopying>
@property (copy, nonatomic) NSData * _Nullable ssid API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable breadcrumb API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRNetworkCommissioningClusterScanNetworksResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull networkingStatus API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSString * _Nullable debugText API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSArray * _Nullable wiFiScanResults API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSArray * _Nullable threadScanResults API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRNetworkCommissioningClusterAddOrUpdateWiFiNetworkParams : NSObject <NSCopying>
@property (copy, nonatomic) NSData * _Nonnull ssid API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSData * _Nonnull credentials API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable breadcrumb API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSData * _Nullable networkIdentity __attribute__((unavailable)) API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSData * _Nullable clientIdentifier __attribute__((unavailable)) API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSData * _Nullable possessionNonce __attribute__((unavailable)) API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRNetworkCommissioningClusterAddOrUpdateThreadNetworkParams : NSObject <NSCopying>
@property (copy, nonatomic) NSData * _Nonnull operationalDataset API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable breadcrumb API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRNetworkCommissioningClusterRemoveNetworkParams : NSObject <NSCopying>
@property (copy, nonatomic) NSData * _Nonnull networkID API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable breadcrumb API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRNetworkCommissioningClusterNetworkConfigResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull networkingStatus API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSString * _Nullable debugText API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable networkIndex API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSData * _Nullable clientIdentity __attribute__((unavailable)) API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSData * _Nullable possessionSignature __attribute__((unavailable)) API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRNetworkCommissioningClusterConnectNetworkParams : NSObject <NSCopying>
@property (copy, nonatomic) NSData * _Nonnull networkID API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable breadcrumb API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRNetworkCommissioningClusterConnectNetworkResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull networkingStatus API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSString * _Nullable debugText API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable errorValue API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRNetworkCommissioningClusterReorderNetworkParams : NSObject <NSCopying>
@property (copy, nonatomic) NSData * _Nonnull networkID API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull networkIndex API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable breadcrumb API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRNetworkCommissioningClusterQueryIdentityParams : NSObject <NSCopying>
@property (copy, nonatomic) NSData * _Nonnull keyIdentifier __attribute__((unavailable));
@property (copy, nonatomic) NSData * _Nullable possessionNonce __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRNetworkCommissioningClusterQueryIdentityResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSData * _Nonnull identity __attribute__((unavailable));
@property (copy, nonatomic) NSData * _Nullable possessionSignature __attribute__((unavailable));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) __attribute__((unavailable));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRDiagnosticLogsClusterRetrieveLogsRequestParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull intent API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull requestedProtocol API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSString * _Nullable transferFileDesignator API_AVAILABLE(ios(16.5), macos(13.4), tvos(16.5), watchos(9.5));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRDiagnosticLogsClusterRetrieveLogsResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull status API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSData * _Nonnull logContent API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nullable utcTimeStamp API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nullable timeSinceBoot API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0));
@end

@interface MTRDiagnosticLogsClusterRetrieveLogsResponseParams(Deprecated)
@property (copy, nonatomic) NSData * _Nonnull content API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nullable timeStamp API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRGeneralDiagnosticsClusterTestEventTriggerParams : NSObject <NSCopying>
@property (copy, nonatomic) NSData * _Nonnull enableKey API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull eventTrigger API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRGeneralDiagnosticsClusterTimeSnapshotParams : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRGeneralDiagnosticsClusterTimeSnapshotResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull systemTimeMs API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nullable posixTimeMs API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRGeneralDiagnosticsClusterPayloadTestRequestParams : NSObject <NSCopying>
@property (copy, nonatomic) NSData * _Nonnull enableKey API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull value API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (getter=getCount, copy, nonatomic) NSNumber * _Nonnull count API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRGeneralDiagnosticsClusterPayloadTestResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSData * _Nonnull payload API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRSoftwareDiagnosticsClusterResetWatermarksParams : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRThreadNetworkDiagnosticsClusterResetCountsParams : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRWiFiNetworkDiagnosticsClusterResetCountsParams : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTREthernetNetworkDiagnosticsClusterResetCountsParams : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.2), macos(14.2), watchos(10.2), tvos(17.2))
@interface MTRTimeSynchronizationClusterSetUTCTimeParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull utcTime API_AVAILABLE(ios(17.2), macos(14.2), tvos(17.2), watchos(10.2));
@property (copy, nonatomic) NSNumber * _Nonnull granularity API_AVAILABLE(ios(17.2), macos(14.2), tvos(17.2), watchos(10.2));
@property (copy, nonatomic) NSNumber * _Nullable timeSource API_AVAILABLE(ios(17.2), macos(14.2), tvos(17.2), watchos(10.2));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRTimeSynchronizationClusterSetUtcTimeParams : MTRTimeSynchronizationClusterSetUTCTimeParams
@property (copy, nonatomic) NSNumber * _Nonnull utcTime API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull granularity API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable timeSource API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRTimeSynchronizationClusterSetTrustedTimeSourceParams : NSObject <NSCopying>
@property (copy, nonatomic) MTRTimeSynchronizationClusterFabricScopedTrustedTimeSourceStruct * _Nullable trustedTimeSource API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRTimeSynchronizationClusterSetTimeZoneParams : NSObject <NSCopying>
@property (copy, nonatomic) NSArray * _Nonnull timeZone API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRTimeSynchronizationClusterSetTimeZoneResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull dstOffsetRequired API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRTimeSynchronizationClusterSetDSTOffsetParams : NSObject <NSCopying>
@property (copy, nonatomic) NSArray * _Nonnull dstOffset API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRTimeSynchronizationClusterSetDefaultNTPParams : NSObject <NSCopying>
@property (copy, nonatomic) NSString * _Nullable defaultNTP API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRBridgedDeviceBasicInformationClusterKeepActiveParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull stayActiveDuration API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull timeoutMs API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRAdministratorCommissioningClusterOpenCommissioningWindowParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull commissioningTimeout API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSData * _Nonnull pakePasscodeVerifier API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nonnull discriminator API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull iterations API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSData * _Nonnull salt API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

@interface MTRAdministratorCommissioningClusterOpenCommissioningWindowParams(Deprecated)
@property (copy, nonatomic) NSData * _Nonnull pakeVerifier API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRAdministratorCommissioningClusterOpenBasicCommissioningWindowParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull commissioningTimeout API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRAdministratorCommissioningClusterRevokeCommissioningParams : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTROperationalCredentialsClusterAttestationRequestParams : NSObject <NSCopying>
@property (copy, nonatomic) NSData * _Nonnull attestationNonce API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTROperationalCredentialsClusterAttestationResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSData * _Nonnull attestationElements API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSData * _Nonnull attestationSignature API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0));
@end

@interface MTROperationalCredentialsClusterAttestationResponseParams(Deprecated)
@property (copy, nonatomic) NSData * _Nonnull signature API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTROperationalCredentialsClusterCertificateChainRequestParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull certificateType API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable cryptoProfile __attribute__((unavailable)) API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable segmentID __attribute__((unavailable)) API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable maxSegmentSize __attribute__((unavailable)) API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTROperationalCredentialsClusterCertificateChainResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSData * _Nonnull certificate API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable totalDocumentSize __attribute__((unavailable)) API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable nextSegmentID __attribute__((unavailable)) API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTROperationalCredentialsClusterCSRRequestParams : NSObject <NSCopying>
@property (copy, nonatomic) NSData * _Nonnull csrNonce API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable isForUpdateNOC API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTROperationalCredentialsClusterCSRResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSData * _Nonnull nocsrElements API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSData * _Nonnull attestationSignature API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTROperationalCredentialsClusterAddNOCParams : NSObject <NSCopying>
@property (copy, nonatomic) NSData * _Nonnull nocValue API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSData * _Nullable icacValue API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSData * _Nonnull ipkValue API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull caseAdminSubject API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull adminVendorId API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTROperationalCredentialsClusterUpdateNOCParams : NSObject <NSCopying>
@property (copy, nonatomic) NSData * _Nonnull nocValue API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSData * _Nullable icacValue API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTROperationalCredentialsClusterNOCResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull statusCode API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable fabricIndex API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSString * _Nullable debugText API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTROperationalCredentialsClusterUpdateFabricLabelParams : NSObject <NSCopying>
@property (copy, nonatomic) NSString * _Nonnull label API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTROperationalCredentialsClusterRemoveFabricParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull fabricIndex API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTROperationalCredentialsClusterAddTrustedRootCertificateParams : NSObject <NSCopying>
@property (copy, nonatomic) NSData * _Nonnull rootCACertificate API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

@interface MTROperationalCredentialsClusterAddTrustedRootCertificateParams(Deprecated)
@property (copy, nonatomic) NSData * _Nonnull rootCertificate API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTROperationalCredentialsClusterSetVIDVerificationStatementParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable vendorID __attribute__((unavailable));
@property (copy, nonatomic) NSData * _Nullable vidVerificationStatement __attribute__((unavailable));
@property (copy, nonatomic) NSData * _Nullable vvsc __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTROperationalCredentialsClusterSignVIDVerificationRequestParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull fabricIndex __attribute__((unavailable));
@property (copy, nonatomic) NSData * _Nonnull clientChallenge __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTROperationalCredentialsClusterSignVIDVerificationResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull fabricIndex __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull fabricBindingVersion __attribute__((unavailable));
@property (copy, nonatomic) NSData * _Nonnull signature __attribute__((unavailable));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) __attribute__((unavailable));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRGroupKeyManagementClusterKeySetWriteParams : NSObject <NSCopying>
@property (copy, nonatomic) MTRGroupKeyManagementClusterGroupKeySetStruct * _Nonnull groupKeySet API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRGroupKeyManagementClusterKeySetReadParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull groupKeySetID API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRGroupKeyManagementClusterKeySetReadResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) MTRGroupKeyManagementClusterGroupKeySetStruct * _Nonnull groupKeySet API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRGroupKeyManagementClusterKeySetRemoveParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull groupKeySetID API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRGroupKeyManagementClusterKeySetReadAllIndicesParams : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRGroupKeyManagementClusterKeySetReadAllIndicesResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSArray * _Nonnull groupKeySetIDs API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRICDManagementClusterRegisterClientParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull checkInNodeID API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull monitoredSubject API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSData * _Nonnull key API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSData * _Nullable verificationKey API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull clientType API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRICDManagementClusterRegisterClientResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull icdCounter API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRICDManagementClusterUnregisterClientParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull checkInNodeID API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSData * _Nullable verificationKey API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRICDManagementClusterStayActiveRequestParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull stayActiveDuration API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRICDManagementClusterStayActiveResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull promisedActiveDuration API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTROvenCavityOperationalStateClusterStopParams : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTROvenCavityOperationalStateClusterStartParams : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTROvenCavityOperationalStateClusterOperationalCommandResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) MTROvenCavityOperationalStateClusterErrorStateStruct * _Nonnull commandResponseState API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTROvenModeClusterChangeToModeParams : NSObject <NSCopying>
@property (getter=getNewMode, copy, nonatomic) NSNumber * _Nonnull newMode API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTROvenModeClusterChangeToModeResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull status API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSString * _Nullable statusText API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTROvenModeClusterChangeToModeByCoreTagParams : NSObject <NSCopying>
@property (getter=getNewModeTag, copy, nonatomic) NSNumber * _Nonnull newModeTag __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRModeSelectClusterChangeToModeParams : NSObject <NSCopying>
@property (getter=getNewMode, copy, nonatomic) NSNumber * _Nonnull newMode API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRLaundryWasherModeClusterChangeToModeParams : NSObject <NSCopying>
@property (getter=getNewMode, copy, nonatomic) NSNumber * _Nonnull newMode API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRLaundryWasherModeClusterChangeToModeResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull status API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSString * _Nullable statusText API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRLaundryWasherModeClusterChangeToModeByCoreTagParams : NSObject <NSCopying>
@property (getter=getNewModeTag, copy, nonatomic) NSNumber * _Nonnull newModeTag __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRRefrigeratorAndTemperatureControlledCabinetModeClusterChangeToModeParams : NSObject <NSCopying>
@property (getter=getNewMode, copy, nonatomic) NSNumber * _Nonnull newMode API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRRefrigeratorAndTemperatureControlledCabinetModeClusterChangeToModeResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull status API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSString * _Nullable statusText API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRRefrigeratorAndTemperatureControlledCabinetModeClusterChangeToModeByCoreTagParams : NSObject <NSCopying>
@property (getter=getNewModeTag, copy, nonatomic) NSNumber * _Nonnull newModeTag __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.4), macos(14.4), watchos(10.4), tvos(17.4))
@interface MTRRVCRunModeClusterChangeToModeParams : NSObject <NSCopying>
@property (getter=getNewMode, copy, nonatomic) NSNumber * _Nonnull newMode API_AVAILABLE(ios(17.4), macos(14.4), tvos(17.4), watchos(10.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.4), macos(14.4), watchos(10.4), tvos(17.4))
@interface MTRRVCRunModeClusterChangeToModeResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull status API_AVAILABLE(ios(17.4), macos(14.4), tvos(17.4), watchos(10.4));
@property (copy, nonatomic) NSString * _Nullable statusText API_AVAILABLE(ios(17.4), macos(14.4), tvos(17.4), watchos(10.4));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(17.4), macos(14.4), watchos(10.4), tvos(17.4));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRRVCRunModeClusterChangeToModeByCoreTagParams : NSObject <NSCopying>
@property (getter=getNewModeTag, copy, nonatomic) NSNumber * _Nonnull newModeTag __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.4), macos(14.4), watchos(10.4), tvos(17.4))
@interface MTRRVCCleanModeClusterChangeToModeParams : NSObject <NSCopying>
@property (getter=getNewMode, copy, nonatomic) NSNumber * _Nonnull newMode API_AVAILABLE(ios(17.4), macos(14.4), tvos(17.4), watchos(10.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.4), macos(14.4), watchos(10.4), tvos(17.4))
@interface MTRRVCCleanModeClusterChangeToModeResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull status API_AVAILABLE(ios(17.4), macos(14.4), tvos(17.4), watchos(10.4));
@property (copy, nonatomic) NSString * _Nullable statusText API_AVAILABLE(ios(17.4), macos(14.4), tvos(17.4), watchos(10.4));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(17.4), macos(14.4), watchos(10.4), tvos(17.4));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRRVCCleanModeClusterChangeToModeByCoreTagParams : NSObject <NSCopying>
@property (getter=getNewModeTag, copy, nonatomic) NSNumber * _Nonnull newModeTag __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRTemperatureControlClusterSetTemperatureParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable targetTemperature API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nullable targetTemperatureLevel API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRDishwasherModeClusterChangeToModeParams : NSObject <NSCopying>
@property (getter=getNewMode, copy, nonatomic) NSNumber * _Nonnull newMode API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRDishwasherModeClusterChangeToModeResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull status API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSString * _Nullable statusText API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRDishwasherModeClusterChangeToModeByCoreTagParams : NSObject <NSCopying>
@property (getter=getNewModeTag, copy, nonatomic) NSNumber * _Nonnull newModeTag __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.6), macos(14.6), watchos(10.6), tvos(17.6))
@interface MTRSmokeCOAlarmClusterSelfTestRequestParams : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRDishwasherAlarmClusterResetParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull alarms API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRDishwasherAlarmClusterModifyEnabledAlarmsParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull mask API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRMicrowaveOvenControlClusterSetCookingParametersParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable cookMode API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nullable cookTime API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nullable powerSetting API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nullable wattSettingIndex __attribute__((unavailable)) API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nullable startAfterSetting API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRMicrowaveOvenControlClusterAddMoreTimeParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull timeToAdd API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.4), macos(14.4), watchos(10.4), tvos(17.4))
@interface MTROperationalStateClusterPauseParams : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.4), macos(14.4), watchos(10.4), tvos(17.4))
@interface MTROperationalStateClusterStopParams : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.4), macos(14.4), watchos(10.4), tvos(17.4))
@interface MTROperationalStateClusterStartParams : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.4), macos(14.4), watchos(10.4), tvos(17.4))
@interface MTROperationalStateClusterResumeParams : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.4), macos(14.4), watchos(10.4), tvos(17.4))
@interface MTROperationalStateClusterOperationalCommandResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) MTROperationalStateClusterErrorStateStruct * _Nonnull commandResponseState API_AVAILABLE(ios(17.4), macos(14.4), tvos(17.4), watchos(10.4));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(17.4), macos(14.4), watchos(10.4), tvos(17.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.4), macos(14.4), watchos(10.4), tvos(17.4))
@interface MTRRVCOperationalStateClusterPauseParams : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.4), macos(14.4), watchos(10.4), tvos(17.4))
@interface MTRRVCOperationalStateClusterResumeParams : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.4), macos(14.4), watchos(10.4), tvos(17.4))
@interface MTRRVCOperationalStateClusterOperationalCommandResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) MTRRVCOperationalStateClusterErrorStateStruct * _Nonnull commandResponseState API_AVAILABLE(ios(17.4), macos(14.4), tvos(17.4), watchos(10.4));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(17.4), macos(14.4), watchos(10.4), tvos(17.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRRVCOperationalStateClusterGoHomeParams : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRScenesManagementClusterAddSceneParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull groupID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull sceneID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull transitionTime __attribute__((unavailable));
@property (copy, nonatomic) NSString * _Nonnull sceneName __attribute__((unavailable));
@property (copy, nonatomic) NSArray * _Nonnull extensionFieldSetStructs __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRScenesManagementClusterAddSceneResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull status __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull groupID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull sceneID __attribute__((unavailable));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRScenesManagementClusterViewSceneParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull groupID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull sceneID __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRScenesManagementClusterViewSceneResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull status __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull groupID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull sceneID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable transitionTime __attribute__((unavailable));
@property (copy, nonatomic) NSString * _Nullable sceneName __attribute__((unavailable));
@property (copy, nonatomic) NSArray * _Nullable extensionFieldSetStructs __attribute__((unavailable));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRScenesManagementClusterRemoveSceneParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull groupID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull sceneID __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRScenesManagementClusterRemoveSceneResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull status __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull groupID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull sceneID __attribute__((unavailable));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRScenesManagementClusterRemoveAllScenesParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull groupID __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRScenesManagementClusterRemoveAllScenesResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull status __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull groupID __attribute__((unavailable));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRScenesManagementClusterStoreSceneParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull groupID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull sceneID __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRScenesManagementClusterStoreSceneResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull status __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull groupID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull sceneID __attribute__((unavailable));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRScenesManagementClusterRecallSceneParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull groupID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull sceneID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable transitionTime __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRScenesManagementClusterGetSceneMembershipParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull groupID __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRScenesManagementClusterGetSceneMembershipResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull status __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable capacity __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull groupID __attribute__((unavailable));
@property (copy, nonatomic) NSArray * _Nullable sceneList __attribute__((unavailable));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRScenesManagementClusterCopySceneParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull mode __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull groupIdentifierFrom __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull sceneIdentifierFrom __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull groupIdentifierTo __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull sceneIdentifierTo __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRScenesManagementClusterCopySceneResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull status __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull groupIdentifierFrom __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull sceneIdentifierFrom __attribute__((unavailable));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRThermostatModeClusterChangeToModeParams : NSObject <NSCopying>
@property (getter=getNewMode, copy, nonatomic) NSNumber * _Nonnull newMode __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRThermostatModeClusterChangeToModeResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull status __attribute__((unavailable));
@property (copy, nonatomic) NSString * _Nullable statusText __attribute__((unavailable));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRThermostatModeClusterChangeToModeByCoreTagParams : NSObject <NSCopying>
@property (getter=getNewModeTag, copy, nonatomic) NSNumber * _Nonnull newModeTag __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRGroupcastClusterJoinGroupParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull groupID __attribute__((unavailable));
@property (copy, nonatomic) NSArray * _Nonnull endpoints __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull keySetID __attribute__((unavailable));
@property (copy, nonatomic) NSData * _Nullable key __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable useAuxiliaryACL __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable replaceEndpoints __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable mcastAddrPolicy __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRGroupcastClusterLeaveGroupParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull groupID __attribute__((unavailable));
@property (copy, nonatomic) NSArray * _Nullable endpoints __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRGroupcastClusterLeaveGroupResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull groupID __attribute__((unavailable));
@property (copy, nonatomic) NSArray * _Nonnull endpoints __attribute__((unavailable));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRGroupcastClusterUpdateGroupKeyParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull groupID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull keySetID __attribute__((unavailable));
@property (copy, nonatomic) NSData * _Nullable key __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRGroupcastClusterConfigureAuxiliaryACLParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull groupID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull useAuxiliaryACL __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRGroupcastClusterGroupcastTestingParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull testOperation __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable durationSeconds __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.6), macos(14.6), watchos(10.6), tvos(17.6))
@interface MTRHEPAFilterMonitoringClusterResetConditionParams : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.6), macos(14.6), watchos(10.6), tvos(17.6))
@interface MTRActivatedCarbonFilterMonitoringClusterResetConditionParams : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRWaterTankLevelMonitoringClusterResetConditionParams : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.6), macos(14.6), watchos(10.6), tvos(17.6))
@interface MTRBooleanStateConfigurationClusterSuppressAlarmParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull alarmsToSuppress API_AVAILABLE(ios(17.6), macos(14.6), tvos(17.6), watchos(10.6));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.6), macos(14.6), watchos(10.6), tvos(17.6))
@interface MTRBooleanStateConfigurationClusterEnableDisableAlarmParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull alarmsToEnableDisable API_AVAILABLE(ios(17.6), macos(14.6), tvos(17.6), watchos(10.6));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.6), macos(14.6), watchos(10.6), tvos(17.6))
@interface MTRValveConfigurationAndControlClusterOpenParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable openDuration API_AVAILABLE(ios(17.6), macos(14.6), tvos(17.6), watchos(10.6));
@property (copy, nonatomic) NSNumber * _Nullable targetLevel API_AVAILABLE(ios(17.6), macos(14.6), tvos(17.6), watchos(10.6));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.6), macos(14.6), watchos(10.6), tvos(17.6))
@interface MTRValveConfigurationAndControlClusterCloseParams : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRWaterHeaterManagementClusterBoostParams : NSObject <NSCopying>
@property (copy, nonatomic) MTRWaterHeaterManagementClusterWaterHeaterBoostInfoStruct * _Nonnull boostInfo API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRWaterHeaterManagementClusterCancelBoostParams : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRCommodityPriceClusterGetDetailedPriceRequestParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull details __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRCommodityPriceClusterGetDetailedPriceResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) MTRCommodityPriceClusterCommodityPriceStruct * _Nullable currentPrice __attribute__((unavailable));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRCommodityPriceClusterGetDetailedForecastRequestParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull details __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRCommodityPriceClusterGetDetailedForecastResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSArray * _Nonnull priceForecast __attribute__((unavailable));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) __attribute__((unavailable));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRMessagesClusterPresentMessagesRequestParams : NSObject <NSCopying>
@property (copy, nonatomic) NSData * _Nonnull messageID API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull priority API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull messageControl API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nullable startTime API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nullable duration API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSString * _Nonnull messageText API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSArray * _Nullable responses API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSString * _Nullable languageCode __attribute__((unavailable)) API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSString * _Nullable messageURI __attribute__((unavailable)) API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRMessagesClusterCancelMessagesRequestParams : NSObject <NSCopying>
@property (copy, nonatomic) NSArray * _Nonnull messageIDs API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRDeviceEnergyManagementClusterPowerAdjustRequestParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull power API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull duration API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull cause API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRDeviceEnergyManagementClusterCancelPowerAdjustRequestParams : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRDeviceEnergyManagementClusterStartTimeAdjustRequestParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull requestedStartTime API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull cause API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRDeviceEnergyManagementClusterPauseRequestParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull duration API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull cause API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRDeviceEnergyManagementClusterResumeRequestParams : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRDeviceEnergyManagementClusterModifyForecastRequestParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull forecastID API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSArray * _Nonnull slotAdjustments API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull cause API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRDeviceEnergyManagementClusterRequestConstraintBasedForecastParams : NSObject <NSCopying>
@property (copy, nonatomic) NSArray * _Nonnull constraints API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull cause API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRDeviceEnergyManagementClusterCancelRequestParams : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRDeviceEnergyManagementClusterPowerRangeAdjustRequestParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable minPower __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable maxPower __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull duration __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull cause __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRDeviceEnergyManagementClusterCancelPowerRangeAdjustRequestParams : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTREnergyEVSEClusterGetTargetsResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSArray * _Nonnull chargingTargetSchedules API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTREnergyEVSEClusterDisableParams : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTREnergyEVSEClusterEnableChargingParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable chargingEnabledUntil API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull minimumChargeCurrent API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull maximumChargeCurrent API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTREnergyEVSEClusterEnableDischargingParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable dischargingEnabledUntil __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull maximumDischargeCurrent __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTREnergyEVSEClusterStartDiagnosticsParams : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTREnergyEVSEClusterSetTargetsParams : NSObject <NSCopying>
@property (copy, nonatomic) NSArray * _Nonnull chargingTargetSchedules API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTREnergyEVSEClusterGetTargetsParams : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTREnergyEVSEClusterClearTargetsParams : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTREnergyEVSEModeClusterChangeToModeParams : NSObject <NSCopying>
@property (getter=getNewMode, copy, nonatomic) NSNumber * _Nonnull newMode API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTREnergyEVSEModeClusterChangeToModeResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull status API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSString * _Nullable statusText API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTREnergyEVSEModeClusterChangeToModeByCoreTagParams : NSObject <NSCopying>
@property (getter=getNewModeTag, copy, nonatomic) NSNumber * _Nonnull newModeTag __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRWaterHeaterModeClusterChangeToModeParams : NSObject <NSCopying>
@property (getter=getNewMode, copy, nonatomic) NSNumber * _Nonnull newMode API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRWaterHeaterModeClusterChangeToModeResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull status API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSString * _Nullable statusText API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRWaterHeaterModeClusterChangeToModeByCoreTagParams : NSObject <NSCopying>
@property (getter=getNewModeTag, copy, nonatomic) NSNumber * _Nonnull newModeTag __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRDeviceEnergyManagementModeClusterChangeToModeParams : NSObject <NSCopying>
@property (getter=getNewMode, copy, nonatomic) NSNumber * _Nonnull newMode API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRDeviceEnergyManagementModeClusterChangeToModeResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull status API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSString * _Nullable statusText API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRDeviceEnergyManagementModeClusterChangeToModeByCoreTagParams : NSObject <NSCopying>
@property (getter=getNewModeTag, copy, nonatomic) NSNumber * _Nonnull newModeTag __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRElectricalAlarmClusterResetParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull alarms __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRElectricalAlarmClusterModifyEnabledAlarmsParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull mask __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRElectricalAlarmClusterSetElectricalAlarmThresholdsParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable overVoltageThreshold __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable underVoltageThreshold __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable overFrequencyThreshold __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable underFrequencyThreshold __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable overPowerThreshold __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable underPowerThreshold __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable overCurrentThreshold __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable underCurrentThreshold __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable powerImportThreshold __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable powerExportThreshold __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRElectricalProtectionAlarmClusterModifyEnabledAlarmsParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull mask __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRDoorLockClusterLockDoorParams : NSObject <NSCopying>
@property (copy, nonatomic) NSData * _Nullable pinCode API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRDoorLockClusterUnlockDoorParams : NSObject <NSCopying>
@property (copy, nonatomic) NSData * _Nullable pinCode API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRDoorLockClusterUnlockWithTimeoutParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull timeout API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSData * _Nullable pinCode API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRDoorLockClusterSetWeekDayScheduleParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull weekDayIndex API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull userIndex API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull daysMask API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull startHour API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull startMinute API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull endHour API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull endMinute API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRDoorLockClusterGetWeekDayScheduleParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull weekDayIndex API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull userIndex API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRDoorLockClusterGetWeekDayScheduleResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull weekDayIndex API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull userIndex API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull status API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable daysMask API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable startHour API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable startMinute API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable endHour API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable endMinute API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRDoorLockClusterClearWeekDayScheduleParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull weekDayIndex API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull userIndex API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRDoorLockClusterSetYearDayScheduleParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull yearDayIndex API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull userIndex API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull localStartTime API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull localEndTime API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRDoorLockClusterGetYearDayScheduleParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull yearDayIndex API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull userIndex API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRDoorLockClusterGetYearDayScheduleResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull yearDayIndex API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull userIndex API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull status API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable localStartTime API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable localEndTime API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRDoorLockClusterClearYearDayScheduleParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull yearDayIndex API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull userIndex API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRDoorLockClusterSetHolidayScheduleParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull holidayIndex API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull localStartTime API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull localEndTime API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull operatingMode API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRDoorLockClusterGetHolidayScheduleParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull holidayIndex API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRDoorLockClusterGetHolidayScheduleResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull holidayIndex API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull status API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable localStartTime API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable localEndTime API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable operatingMode API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRDoorLockClusterClearHolidayScheduleParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull holidayIndex API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRDoorLockClusterSetUserParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull operationType API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull userIndex API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSString * _Nullable userName API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable userUniqueID API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nullable userStatus API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable userType API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable credentialRule API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

@interface MTRDoorLockClusterSetUserParams(Deprecated)
@property (copy, nonatomic) NSNumber * _Nullable userUniqueId API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRDoorLockClusterGetUserParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull userIndex API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRDoorLockClusterGetUserResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull userIndex API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSString * _Nullable userName API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable userUniqueID API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nullable userStatus API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable userType API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable credentialRule API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSArray * _Nullable credentials API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable creatorFabricIndex API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable lastModifiedFabricIndex API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable nextUserIndex API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0));
@end

@interface MTRDoorLockClusterGetUserResponseParams(Deprecated)
@property (copy, nonatomic) NSNumber * _Nullable userUniqueId API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRDoorLockClusterClearUserParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull userIndex API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRDoorLockClusterSetCredentialParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull operationType API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) MTRDoorLockClusterCredentialStruct * _Nonnull credential API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSData * _Nonnull credentialData API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable userIndex API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable userStatus API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable userType API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRDoorLockClusterSetCredentialResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull status API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable userIndex API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable nextCredentialIndex API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRDoorLockClusterGetCredentialStatusParams : NSObject <NSCopying>
@property (copy, nonatomic) MTRDoorLockClusterCredentialStruct * _Nonnull credential API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRDoorLockClusterGetCredentialStatusResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull credentialExists API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable userIndex API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable creatorFabricIndex API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable lastModifiedFabricIndex API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable nextCredentialIndex API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSData * _Nullable credentialData API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRDoorLockClusterClearCredentialParams : NSObject <NSCopying>
@property (copy, nonatomic) MTRDoorLockClusterCredentialStruct * _Nullable credential API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRDoorLockClusterUnboltDoorParams : NSObject <NSCopying>
@property (copy, nonatomic) NSData * _Nullable pinCode API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRDoorLockClusterSetAliroReaderConfigParams : NSObject <NSCopying>
@property (copy, nonatomic) NSData * _Nonnull signingKey API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSData * _Nonnull verificationKey API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSData * _Nonnull groupIdentifier API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSData * _Nullable groupResolvingKey API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRDoorLockClusterClearAliroReaderConfigParams : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRDoorLockClusterAppleSetAliroCredentialParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull operationType __attribute__((unavailable));
@property (copy, nonatomic) MTRDoorLockClusterAppleAliroCredentialStruct * _Nonnull credential __attribute__((unavailable));
@property (copy, nonatomic) NSData * _Nonnull credentialData __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull userIndex __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRDoorLockClusterAppleGetAliroCredentialStatusParams : NSObject <NSCopying>
@property (copy, nonatomic) MTRDoorLockClusterAppleAliroCredentialStruct * _Nonnull credential __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRDoorLockClusterAppleClearAliroCredentialParams : NSObject <NSCopying>
@property (copy, nonatomic) MTRDoorLockClusterAppleAliroCredentialStruct * _Nullable credential __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRDoorLockClusterAppleSetAliroReaderConfigParams : NSObject <NSCopying>
@property (copy, nonatomic) NSData * _Nonnull signingKey __attribute__((unavailable));
@property (copy, nonatomic) NSData * _Nonnull verificationKey __attribute__((unavailable));
@property (copy, nonatomic) NSData * _Nonnull groupIdentifier __attribute__((unavailable));
@property (copy, nonatomic) NSData * _Nullable groupResolvingKey __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRDoorLockClusterAppleClearAliroReaderConfigParams : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRWindowCoveringClusterUpOrOpenParams : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRWindowCoveringClusterDownOrCloseParams : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRWindowCoveringClusterStopMotionParams : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRWindowCoveringClusterGoToLiftValueParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull liftValue API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRWindowCoveringClusterGoToLiftPercentageParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull liftPercent100thsValue API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRWindowCoveringClusterGoToTiltValueParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull tiltValue API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRWindowCoveringClusterGoToTiltPercentageParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull tiltPercent100thsValue API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRClosureControlClusterStopParams : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRClosureControlClusterMoveToParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable position __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable latch __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable speed __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRClosureControlClusterCalibrateParams : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRClosureControlClusterGroupedMoveToParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable position __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable latch __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable speed __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRClosureDimensionClusterSetTargetParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable position __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable latch __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable speed __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRClosureDimensionClusterStepParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull direction __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull numberOfSteps __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable speed __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRClosureDimensionClusterGroupedSetTargetParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable position __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable latch __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable speed __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRClosureDimensionClusterGroupedStepParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull direction __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull numberOfSteps __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable speed __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRServiceAreaClusterSelectAreasParams : NSObject <NSCopying>
@property (getter=getNewAreas, copy, nonatomic) NSArray * _Nonnull newAreas API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRServiceAreaClusterSelectAreasResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull status API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSString * _Nonnull statusText API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRServiceAreaClusterSkipAreaParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull skippedArea API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRServiceAreaClusterSkipAreaResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull status API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSString * _Nonnull statusText API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRThermostatClusterSetpointRaiseLowerParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull mode API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull amount API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRThermostatClusterGetWeeklyScheduleResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull numberOfTransitionsForSequence API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull dayOfWeekForSequence API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull modeForSequence API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSArray * _Nonnull transitions API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRThermostatClusterSetWeeklyScheduleParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull numberOfTransitionsForSequence API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull dayOfWeekForSequence API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull modeForSequence API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSArray * _Nonnull transitions API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRThermostatClusterGetWeeklyScheduleParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull daysToReturn API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull modeToReturn API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRThermostatClusterAddThermostatSuggestionResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull uniqueID __attribute__((unavailable));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) __attribute__((unavailable));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRThermostatClusterClearWeeklyScheduleParams : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRThermostatClusterSetActiveScheduleRequestParams : NSObject <NSCopying>
@property (copy, nonatomic) NSData * _Nonnull scheduleHandle API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRThermostatClusterSetActivePresetRequestParams : NSObject <NSCopying>
@property (copy, nonatomic) NSData * _Nullable presetHandle API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRThermostatClusterAddThermostatSuggestionParams : NSObject <NSCopying>
@property (copy, nonatomic) NSData * _Nonnull presetHandle __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable effectiveTime __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull expirationInMinutes __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRThermostatClusterRemoveThermostatSuggestionParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull uniqueID __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRThermostatClusterAtomicResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull statusCode API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSArray * _Nonnull attributeStatus API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nullable timeout API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRThermostatClusterAtomicRequestParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull requestType API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSArray * _Nonnull attributeRequests API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nullable timeout API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.6), macos(14.6), watchos(10.6), tvos(17.6))
@interface MTRFanControlClusterStepParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull direction API_AVAILABLE(ios(17.6), macos(14.6), tvos(17.6), watchos(10.6));
@property (copy, nonatomic) NSNumber * _Nullable wrap API_AVAILABLE(ios(17.6), macos(14.6), tvos(17.6), watchos(10.6));
@property (copy, nonatomic) NSNumber * _Nullable lowestOff API_AVAILABLE(ios(17.6), macos(14.6), tvos(17.6), watchos(10.6));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRHumidistatClusterSetSettingsParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable userSetpoint __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable mode __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable mistType __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable continuous __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable sleep __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable optimal __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRColorControlClusterMoveToHueParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull hue API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull direction API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull transitionTime API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull optionsMask API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull optionsOverride API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRColorControlClusterMoveHueParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull moveMode API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull rate API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull optionsMask API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull optionsOverride API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRColorControlClusterStepHueParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull stepMode API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull stepSize API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull transitionTime API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull optionsMask API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull optionsOverride API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRColorControlClusterMoveToSaturationParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull saturation API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull transitionTime API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull optionsMask API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull optionsOverride API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRColorControlClusterMoveSaturationParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull moveMode API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull rate API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull optionsMask API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull optionsOverride API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRColorControlClusterStepSaturationParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull stepMode API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull stepSize API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull transitionTime API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull optionsMask API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull optionsOverride API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRColorControlClusterMoveToHueAndSaturationParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull hue API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull saturation API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull transitionTime API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull optionsMask API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull optionsOverride API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRColorControlClusterMoveToColorParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull colorX API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull colorY API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull transitionTime API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull optionsMask API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull optionsOverride API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRColorControlClusterMoveColorParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull rateX API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull rateY API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull optionsMask API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull optionsOverride API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRColorControlClusterStepColorParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull stepX API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull stepY API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull transitionTime API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull optionsMask API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull optionsOverride API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRColorControlClusterMoveToColorTemperatureParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull colorTemperatureMireds API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nonnull transitionTime API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull optionsMask API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull optionsOverride API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

@interface MTRColorControlClusterMoveToColorTemperatureParams(Deprecated)
@property (copy, nonatomic) NSNumber * _Nonnull colorTemperature API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRColorControlClusterEnhancedMoveToHueParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull enhancedHue API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull direction API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull transitionTime API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull optionsMask API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull optionsOverride API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRColorControlClusterEnhancedMoveHueParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull moveMode API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull rate API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull optionsMask API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull optionsOverride API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRColorControlClusterEnhancedStepHueParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull stepMode API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull stepSize API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull transitionTime API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull optionsMask API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull optionsOverride API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRColorControlClusterEnhancedMoveToHueAndSaturationParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull enhancedHue API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull saturation API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull transitionTime API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull optionsMask API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull optionsOverride API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRColorControlClusterColorLoopSetParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull updateFlags API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull action API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull direction API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull time API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull startHue API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull optionsMask API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull optionsOverride API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRColorControlClusterStopMoveStepParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull optionsMask API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull optionsOverride API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRColorControlClusterMoveColorTemperatureParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull moveMode API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull rate API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull colorTemperatureMinimumMireds API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull colorTemperatureMaximumMireds API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull optionsMask API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull optionsOverride API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRColorControlClusterStepColorTemperatureParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull stepMode API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull stepSize API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull transitionTime API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull colorTemperatureMinimumMireds API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull colorTemperatureMaximumMireds API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull optionsMask API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull optionsOverride API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRDynamicLightingClusterStartEffectParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull effectID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull speed __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable colorMode __attribute__((unavailable));
@property (copy, nonatomic) NSArray * _Nullable colorPalette __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRDynamicLightingClusterStopEffectParams : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRProximityRangingClusterStartRangingRequestParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull technology __attribute__((unavailable));
@property (copy, nonatomic) MTRProximityRangingClusterWiFiRangingDeviceRoleConfigStruct * _Nullable wiFiRangingDeviceRoleConfig __attribute__((unavailable));
@property (copy, nonatomic) MTRProximityRangingClusterBLERangingDeviceRoleConfigStruct * _Nullable bleRangingDeviceRoleConfig __attribute__((unavailable));
@property (copy, nonatomic) MTRProximityRangingClusterBLTChannelSoundingDeviceRoleConfigStruct * _Nullable bltChannelSoundingDeviceRoleConfig __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable frequencyBand __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable bandwidth __attribute__((unavailable));
@property (copy, nonatomic) MTRProximityRangingClusterRangingTriggerConditionStruct * _Nonnull trigger __attribute__((unavailable));
@property (copy, nonatomic) MTRProximityRangingClusterReportingConditionStruct * _Nullable reportingCondition __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRProximityRangingClusterStartRangingResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull sessionID __attribute__((unavailable));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRProximityRangingClusterStopRangingRequestParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull sessionID __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRNetworkIdentityManagementClusterAddClientParams : NSObject <NSCopying>
@property (copy, nonatomic) NSData * _Nonnull clientIdentity __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRNetworkIdentityManagementClusterAddClientResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull clientIndex __attribute__((unavailable));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRNetworkIdentityManagementClusterRemoveClientParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable clientIndex __attribute__((unavailable));
@property (copy, nonatomic) NSData * _Nullable clientIdentifier __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRNetworkIdentityManagementClusterQueryIdentityParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable networkIdentityIndex __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable networkIdentityType __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable clientIndex __attribute__((unavailable));
@property (copy, nonatomic) NSData * _Nullable identifier __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRNetworkIdentityManagementClusterQueryIdentityResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSData * _Nonnull identity __attribute__((unavailable));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRNetworkIdentityManagementClusterImportAdminSecretParams : NSObject <NSCopying>
@property (copy, nonatomic) NSData * _Nonnull networkAdministratorSharedSecret __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRNetworkIdentityManagementClusterExportAdminSecretParams : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRNetworkIdentityManagementClusterExportAdminSecretResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSData * _Nonnull networkAdministratorSharedSecret __attribute__((unavailable));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) __attribute__((unavailable));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRWiFiNetworkManagementClusterNetworkPassphraseRequestParams : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRWiFiNetworkManagementClusterNetworkPassphraseResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSData * _Nonnull passphrase API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRThreadBorderRouterManagementClusterGetActiveDatasetRequestParams : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRThreadBorderRouterManagementClusterGetPendingDatasetRequestParams : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRThreadBorderRouterManagementClusterDatasetResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSData * _Nonnull dataset API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRThreadBorderRouterManagementClusterSetActiveDatasetRequestParams : NSObject <NSCopying>
@property (copy, nonatomic) NSData * _Nonnull activeDataset API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nullable breadcrumb API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRThreadBorderRouterManagementClusterSetPendingDatasetRequestParams : NSObject <NSCopying>
@property (copy, nonatomic) NSData * _Nonnull pendingDataset API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRThreadNetworkDirectoryClusterAddNetworkParams : NSObject <NSCopying>
@property (copy, nonatomic) NSData * _Nonnull operationalDataset API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRThreadNetworkDirectoryClusterRemoveNetworkParams : NSObject <NSCopying>
@property (copy, nonatomic) NSData * _Nonnull extendedPanID API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRThreadNetworkDirectoryClusterGetOperationalDatasetParams : NSObject <NSCopying>
@property (copy, nonatomic) NSData * _Nonnull extendedPanID API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRThreadNetworkDirectoryClusterOperationalDatasetResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSData * _Nonnull operationalDataset API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRCommissioningProxyClusterProxyConnectRequestParams : NSObject <NSCopying>
@property (copy, nonatomic) NSData * _Nullable address __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull transport __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull discriminator __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull vendorID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull productID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull timeout __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable wiFiBand __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRCommissioningProxyClusterProxyConnectResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull sessionID __attribute__((unavailable));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRCommissioningProxyClusterProxyDisconnectRequestParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable sessionID __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRCommissioningProxyClusterProxyScanRequestParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull transport __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable wiFiBands __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRCommissioningProxyClusterProxyScanResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull numberOfResults __attribute__((unavailable));
@property (copy, nonatomic) NSArray * _Nonnull proxyScanResult __attribute__((unavailable));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRCommissioningProxyClusterProxyBackGroundScanStartRequestParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull transport __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull timeout __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable wiFiBands __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRCommissioningProxyClusterProxyBackGroundScanStopRequestParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull transport __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable wiFiBands __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRCommissioningProxyClusterProxyMessageRequestParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull sessionID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull responseTimeout __attribute__((unavailable));
@property (copy, nonatomic) NSData * _Nullable message __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRCommissioningProxyClusterProxyMessageResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull sessionID __attribute__((unavailable));
@property (copy, nonatomic) NSData * _Nullable message __attribute__((unavailable));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) __attribute__((unavailable));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRChannelClusterChangeChannelParams : NSObject <NSCopying>
@property (copy, nonatomic) NSString * _Nonnull match API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRChannelClusterChangeChannelResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull status API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSString * _Nullable data API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRChannelClusterChangeChannelByNumberParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull majorNumber API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull minorNumber API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRChannelClusterSkipChannelParams : NSObject <NSCopying>
@property (getter=getCount, copy, nonatomic) NSNumber * _Nonnull count API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRChannelClusterGetProgramGuideParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable startTime API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nullable endTime API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSArray * _Nullable channelList API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) MTRChannelClusterPageTokenStruct * _Nullable pageToken API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nullable recordingFlag API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSArray * _Nullable externalIDList __attribute__((unavailable)) API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSData * _Nullable data API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRChannelClusterProgramGuideResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) MTRChannelClusterChannelPagingStruct * _Nonnull paging API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSArray * _Nonnull programList API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRChannelClusterRecordProgramParams : NSObject <NSCopying>
@property (copy, nonatomic) NSString * _Nonnull programIdentifier API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull shouldRecordSeries API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSArray * _Nonnull externalIDList __attribute__((unavailable)) API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSData * _Nonnull data API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRChannelClusterCancelRecordProgramParams : NSObject <NSCopying>
@property (copy, nonatomic) NSString * _Nonnull programIdentifier API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull shouldRecordSeries API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSArray * _Nonnull externalIDList __attribute__((unavailable)) API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSData * _Nonnull data API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRTargetNavigatorClusterNavigateTargetParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull target API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSString * _Nullable data API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRTargetNavigatorClusterNavigateTargetResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull status API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSString * _Nullable data API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRMediaPlaybackClusterPlayParams : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRMediaPlaybackClusterPauseParams : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTRMediaPlaybackClusterStopParams : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTRMediaPlaybackClusterStopPlaybackParams : MTRMediaPlaybackClusterStopParams
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRMediaPlaybackClusterStartOverParams : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRMediaPlaybackClusterPreviousParams : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRMediaPlaybackClusterNextParams : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRMediaPlaybackClusterRewindParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable audioAdvanceUnmuted API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRMediaPlaybackClusterFastForwardParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable audioAdvanceUnmuted API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRMediaPlaybackClusterSkipForwardParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull deltaPositionMilliseconds API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRMediaPlaybackClusterSkipBackwardParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull deltaPositionMilliseconds API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRMediaPlaybackClusterPlaybackResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull status API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSString * _Nullable data API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRMediaPlaybackClusterSeekParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull position API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRMediaPlaybackClusterActivateAudioTrackParams : NSObject <NSCopying>
@property (copy, nonatomic) NSString * _Nonnull trackID API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull audioOutputIndex API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRMediaPlaybackClusterActivateTextTrackParams : NSObject <NSCopying>
@property (copy, nonatomic) NSString * _Nonnull trackID API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRMediaPlaybackClusterDeactivateTextTrackParams : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRMediaInputClusterSelectInputParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull index API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRMediaInputClusterShowInputStatusParams : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRMediaInputClusterHideInputStatusParams : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRMediaInputClusterRenameInputParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull index API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSString * _Nonnull name API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRLowPowerClusterSleepParams : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRKeypadInputClusterSendKeyParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull keyCode API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRKeypadInputClusterSendKeyResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull status API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRContentLauncherClusterLaunchContentParams : NSObject <NSCopying>
@property (copy, nonatomic) MTRContentLauncherClusterContentSearchStruct * _Nonnull search API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nonnull autoPlay API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSString * _Nullable data API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) MTRContentLauncherClusterPlaybackPreferencesStruct * _Nullable playbackPreferences __attribute__((unavailable)) API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable useCurrentContext API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nullable contentAppVendorID __attribute__((unavailable)) API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable contentAppProductID __attribute__((unavailable)) API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRContentLauncherClusterLaunchURLParams : NSObject <NSCopying>
@property (copy, nonatomic) NSString * _Nonnull contentURL API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSString * _Nullable displayString API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) MTRContentLauncherClusterBrandingInformationStruct * _Nullable brandingInformation API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) MTRContentLauncherClusterPlaybackPreferencesStruct * _Nullable playbackPreferences __attribute__((unavailable)) API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSString * _Nullable contentType __attribute__((unavailable)) API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSArray * _Nullable contentHeaders __attribute__((unavailable)) API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable offsetMillisecs __attribute__((unavailable)) API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable queueType __attribute__((unavailable)) API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSString * _Nullable nextUrl __attribute__((unavailable)) API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTRContentLauncherClusterLauncherResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull status API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSString * _Nullable data API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0));
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTRContentLauncherClusterLaunchResponseParams : MTRContentLauncherClusterLauncherResponseParams
@property (copy, nonatomic) NSNumber * _Nonnull status API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSString * _Nullable data API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRContentLauncherClusterContentReplicationRequestParams : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRContentLauncherClusterContentReplicationResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull status __attribute__((unavailable));
@property (copy, nonatomic) MTRContentLauncherClusterReplicationInfo * _Nullable replicationInfo __attribute__((unavailable));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRContentLauncherClusterPlayPresetParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull presetID __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRAudioOutputClusterSelectOutputParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull index API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRAudioOutputClusterRenameOutputParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull index API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSString * _Nonnull name API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRApplicationLauncherClusterLaunchAppParams : NSObject <NSCopying>
@property (copy, nonatomic) MTRApplicationLauncherClusterApplicationStruct * _Nullable application API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSData * _Nullable data API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRApplicationLauncherClusterStopAppParams : NSObject <NSCopying>
@property (copy, nonatomic) MTRApplicationLauncherClusterApplicationStruct * _Nullable application API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRApplicationLauncherClusterHideAppParams : NSObject <NSCopying>
@property (copy, nonatomic) MTRApplicationLauncherClusterApplicationStruct * _Nullable application API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRApplicationLauncherClusterLauncherResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull status API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSData * _Nullable data API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRAccountLoginClusterGetSetupPINParams : NSObject <NSCopying>
@property (copy, nonatomic) NSString * _Nonnull tempAccountIdentifier API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRAccountLoginClusterGetSetupPINResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSString * _Nonnull setupPIN API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRAccountLoginClusterLoginParams : NSObject <NSCopying>
@property (copy, nonatomic) NSString * _Nonnull tempAccountIdentifier API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSString * _Nonnull setupPIN API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic) NSNumber * _Nullable node API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRAccountLoginClusterLogoutParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable node API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRAccountLoginClusterGetDeviceAuthURIParams : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRAccountLoginClusterGetDeviceAuthURIResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSString * _Nonnull userCode __attribute__((unavailable));
@property (copy, nonatomic) NSString * _Nonnull verificationURI __attribute__((unavailable));
@property (copy, nonatomic) NSString * _Nullable verificationURIComplete __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull expiresIn __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull interval __attribute__((unavailable));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRContentControlClusterUpdatePINParams : NSObject <NSCopying>
@property (copy, nonatomic) NSString * _Nonnull oldPIN __attribute__((unavailable));
@property (getter=getNewPIN, copy, nonatomic) NSString * _Nonnull newPIN __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRContentControlClusterResetPINParams : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRContentControlClusterResetPINResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSString * _Nonnull pinCode __attribute__((unavailable));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRContentControlClusterEnableParams : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRContentControlClusterDisableParams : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRContentControlClusterAddBonusTimeParams : NSObject <NSCopying>
@property (copy, nonatomic) NSString * _Nullable pinCode __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull bonusTime __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRContentControlClusterSetScreenDailyTimeParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull screenTime __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRContentControlClusterBlockUnratedContentParams : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRContentControlClusterUnblockUnratedContentParams : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRContentControlClusterSetOnDemandRatingThresholdParams : NSObject <NSCopying>
@property (copy, nonatomic) NSString * _Nonnull rating __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRContentControlClusterSetScheduledContentRatingThresholdParams : NSObject <NSCopying>
@property (copy, nonatomic) NSString * _Nonnull rating __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRContentControlClusterAddBlockChannelsParams : NSObject <NSCopying>
@property (copy, nonatomic) NSArray * _Nonnull channels __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRContentControlClusterRemoveBlockChannelsParams : NSObject <NSCopying>
@property (copy, nonatomic) NSArray * _Nonnull channelIndexes __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRContentControlClusterAddBlockApplicationsParams : NSObject <NSCopying>
@property (copy, nonatomic) NSArray * _Nonnull applications __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRContentControlClusterRemoveBlockApplicationsParams : NSObject <NSCopying>
@property (copy, nonatomic) NSArray * _Nonnull applications __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRContentControlClusterSetBlockContentTimeWindowParams : NSObject <NSCopying>
@property (copy, nonatomic) MTRContentControlClusterTimeWindowStruct * _Nonnull timeWindow __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRContentControlClusterRemoveBlockContentTimeWindowParams : NSObject <NSCopying>
@property (copy, nonatomic) NSArray * _Nonnull timeWindowIndexes __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRContentAppObserverClusterContentAppMessageParams : NSObject <NSCopying>
@property (copy, nonatomic) NSString * _Nullable data API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSString * _Nonnull encodingHint API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRContentAppObserverClusterContentAppMessageResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull status API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSString * _Nullable data API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSString * _Nullable encodingHint API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRMediaFileManagementClusterAddFileParams : NSObject <NSCopying>
@property (copy, nonatomic) NSString * _Nonnull name __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull size __attribute__((unavailable));
@property (copy, nonatomic) NSString * _Nonnull mimeType __attribute__((unavailable));
@property (copy, nonatomic) NSString * _Nonnull imageURI __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRMediaFileManagementClusterAddFileResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull status __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable fileID __attribute__((unavailable));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRMediaFileManagementClusterDeleteFileParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull fileID __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRMediaFileManagementClusterRequestSharedFilesParams : NSObject <NSCopying>
@property (copy, nonatomic) NSString * _Nonnull clientName __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull requestID __attribute__((unavailable));
@property (copy, nonatomic) NSArray * _Nullable supportedMimeTypes __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRMediaFileManagementClusterGetSharedFileParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull responseID __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRMediaFileManagementClusterGetSharedFileResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull status __attribute__((unavailable));
@property (copy, nonatomic) MTRMediaFileManagementClusterFileDescriptionStruct * _Nullable fileDescription __attribute__((unavailable));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRMediaFileManagementClusterOfferFileParams : NSObject <NSCopying>
@property (copy, nonatomic) NSString * _Nonnull clientName __attribute__((unavailable));
@property (copy, nonatomic) NSString * _Nonnull name __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull size __attribute__((unavailable));
@property (copy, nonatomic) NSString * _Nonnull mimeType __attribute__((unavailable));
@property (copy, nonatomic) NSString * _Nonnull imageURI __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRAudioControlClusterMuteParams : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRAudioControlClusterUnmuteParams : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRAudioControlClusterToggleMutedParams : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRAudioControlClusterSetVolumeParams : NSObject <NSCopying>
@property (getter=getNewVolume, copy, nonatomic) NSNumber * _Nonnull newVolume __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable unmutePolicy __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRAudioControlClusterIncreaseVolumeParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable stepSize __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable unmutePolicy __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable unmuteVolume __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRAudioControlClusterDecreaseVolumeParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable stepSize __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable unmutePolicy __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRZoneManagementClusterCreateTwoDCartesianZoneParams : NSObject <NSCopying>
@property (copy, nonatomic) MTRZoneManagementClusterTwoDCartesianZoneStruct * _Nonnull zone __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable nodeID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable endpointID __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRZoneManagementClusterCreateTwoDCartesianZoneResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull zoneID __attribute__((unavailable));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRZoneManagementClusterUpdateTwoDCartesianZoneParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull zoneID __attribute__((unavailable));
@property (copy, nonatomic) MTRZoneManagementClusterTwoDCartesianZoneStruct * _Nonnull zone __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable nodeID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable endpointID __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRZoneManagementClusterRemoveZoneParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull zoneID __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRZoneManagementClusterCreateOrUpdateTriggerParams : NSObject <NSCopying>
@property (copy, nonatomic) MTRZoneManagementClusterZoneTriggerControlStruct * _Nonnull trigger __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRZoneManagementClusterRemoveTriggerParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull zoneID __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRCameraAVStreamManagementClusterAudioStreamAllocateParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull streamUsage __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull audioCodec __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull channelCount __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull sampleRate __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull bitRate __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull bitDepth __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRCameraAVStreamManagementClusterAudioStreamAllocateResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull audioStreamID __attribute__((unavailable));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRCameraAVStreamManagementClusterAudioStreamDeallocateParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull audioStreamID __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRCameraAVStreamManagementClusterVideoStreamAllocateParams : NSObject <NSCopying>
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
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRCameraAVStreamManagementClusterVideoStreamAllocateResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull videoStreamID __attribute__((unavailable));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRCameraAVStreamManagementClusterVideoStreamModifyParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull videoStreamID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable watermarkEnabled __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable osdEnabled __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRCameraAVStreamManagementClusterVideoStreamDeallocateParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull videoStreamID __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRCameraAVStreamManagementClusterSnapshotStreamAllocateParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull imageCodec __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull maxFrameRate __attribute__((unavailable));
@property (copy, nonatomic) MTRCameraAVStreamManagementClusterVideoResolutionStruct * _Nonnull minResolution __attribute__((unavailable));
@property (copy, nonatomic) MTRCameraAVStreamManagementClusterVideoResolutionStruct * _Nonnull maxResolution __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull quality __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable watermarkEnabled __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable osdEnabled __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRCameraAVStreamManagementClusterSnapshotStreamAllocateResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull snapshotStreamID __attribute__((unavailable));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRCameraAVStreamManagementClusterSnapshotStreamModifyParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull snapshotStreamID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable watermarkEnabled __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable osdEnabled __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRCameraAVStreamManagementClusterSnapshotStreamDeallocateParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull snapshotStreamID __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRCameraAVStreamManagementClusterSetStreamPrioritiesParams : NSObject <NSCopying>
@property (copy, nonatomic) NSArray * _Nonnull streamPriorities __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRCameraAVStreamManagementClusterCaptureSnapshotParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable snapshotStreamID __attribute__((unavailable));
@property (copy, nonatomic) MTRCameraAVStreamManagementClusterVideoResolutionStruct * _Nonnull requestedResolution __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRCameraAVStreamManagementClusterCaptureSnapshotResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSData * _Nonnull data __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull imageCodec __attribute__((unavailable));
@property (copy, nonatomic) MTRCameraAVStreamManagementClusterVideoResolutionStruct * _Nonnull resolution __attribute__((unavailable));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRCameraAVSettingsUserLevelManagementClusterMPTZSetPositionParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable pan __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable tilt __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable zoom __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRCameraAVSettingsUserLevelManagementClusterMPTZRelativeMoveParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable panDelta __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable tiltDelta __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable zoomDelta __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRCameraAVSettingsUserLevelManagementClusterMPTZMoveToPresetParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull presetID __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRCameraAVSettingsUserLevelManagementClusterMPTZSavePresetParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable presetID __attribute__((unavailable));
@property (copy, nonatomic) NSString * _Nonnull name __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRCameraAVSettingsUserLevelManagementClusterMPTZRemovePresetParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull presetID __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRCameraAVSettingsUserLevelManagementClusterDPTZSetViewportParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull videoStreamID __attribute__((unavailable));
@property (copy, nonatomic) MTRDataTypeViewportStruct * _Nonnull viewport __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRCameraAVSettingsUserLevelManagementClusterDPTZRelativeMoveParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull videoStreamID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable deltaX __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable deltaY __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable zoomDelta __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRWebRTCTransportProviderClusterSolicitOfferParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull streamUsage __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull originatingEndpointID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable videoStreamID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable audioStreamID __attribute__((unavailable));
@property (copy, nonatomic) NSArray * _Nullable iceServers __attribute__((unavailable));
@property (copy, nonatomic) NSString * _Nullable iceTransportPolicy __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable metadataEnabled __attribute__((unavailable));
@property (copy, nonatomic) MTRWebRTCTransportProviderClusterSFrameStruct * _Nullable sFrameConfig __attribute__((unavailable));
@property (copy, nonatomic) NSArray * _Nullable videoStreams __attribute__((unavailable));
@property (copy, nonatomic) NSArray * _Nullable audioStreams __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRWebRTCTransportProviderClusterSolicitOfferResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull webRTCSessionID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull deferredOffer __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable videoStreamID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable audioStreamID __attribute__((unavailable));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRWebRTCTransportProviderClusterProvideOfferParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable webRTCSessionID __attribute__((unavailable));
@property (copy, nonatomic) NSString * _Nonnull sdp __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull streamUsage __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull originatingEndpointID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable videoStreamID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable audioStreamID __attribute__((unavailable));
@property (copy, nonatomic) NSArray * _Nullable iceServers __attribute__((unavailable));
@property (copy, nonatomic) NSString * _Nullable iceTransportPolicy __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable metadataEnabled __attribute__((unavailable));
@property (copy, nonatomic) MTRWebRTCTransportProviderClusterSFrameStruct * _Nullable sFrameConfig __attribute__((unavailable));
@property (copy, nonatomic) NSArray * _Nullable videoStreams __attribute__((unavailable));
@property (copy, nonatomic) NSArray * _Nullable audioStreams __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRWebRTCTransportProviderClusterProvideOfferResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull webRTCSessionID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable videoStreamID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable audioStreamID __attribute__((unavailable));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRWebRTCTransportProviderClusterProvideAnswerParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull webRTCSessionID __attribute__((unavailable));
@property (copy, nonatomic) NSString * _Nonnull sdp __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRWebRTCTransportProviderClusterProvideICECandidatesParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull webRTCSessionID __attribute__((unavailable));
@property (copy, nonatomic) NSArray * _Nonnull iceCandidates __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRWebRTCTransportProviderClusterEndSessionParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull webRTCSessionID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull reason __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRWebRTCTransportRequestorClusterOfferParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull webRTCSessionID __attribute__((unavailable));
@property (copy, nonatomic) NSString * _Nonnull sdp __attribute__((unavailable));
@property (copy, nonatomic) NSArray * _Nullable iceServers __attribute__((unavailable));
@property (copy, nonatomic) NSString * _Nullable iceTransportPolicy __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRWebRTCTransportRequestorClusterAnswerParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull webRTCSessionID __attribute__((unavailable));
@property (copy, nonatomic) NSString * _Nonnull sdp __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRWebRTCTransportRequestorClusterICECandidatesParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull webRTCSessionID __attribute__((unavailable));
@property (copy, nonatomic) NSArray * _Nonnull iceCandidates __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRWebRTCTransportRequestorClusterEndParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull webRTCSessionID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull reason __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRPushAVStreamTransportClusterAllocatePushTransportParams : NSObject <NSCopying>
@property (copy, nonatomic) MTRPushAVStreamTransportClusterTransportOptionsStruct * _Nonnull transportOptions __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRPushAVStreamTransportClusterAllocatePushTransportResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) MTRPushAVStreamTransportClusterTransportConfigurationStruct * _Nonnull transportConfiguration __attribute__((unavailable));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRPushAVStreamTransportClusterDeallocatePushTransportParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull connectionID __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRPushAVStreamTransportClusterModifyPushTransportParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull connectionID __attribute__((unavailable));
@property (copy, nonatomic) MTRPushAVStreamTransportClusterTransportOptionsStruct * _Nonnull transportOptions __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRPushAVStreamTransportClusterSetTransportStatusParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable connectionID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull transportStatus __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRPushAVStreamTransportClusterManuallyTriggerTransportParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull connectionID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull activationReason __attribute__((unavailable));
@property (copy, nonatomic) MTRPushAVStreamTransportClusterTransportMotionTriggerTimeControlStruct * _Nullable timeControl __attribute__((unavailable));
@property (copy, nonatomic) NSData * _Nullable userDefined __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRPushAVStreamTransportClusterFindTransportParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable connectionID __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRPushAVStreamTransportClusterFindTransportResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSArray * _Nonnull transportConfigurations __attribute__((unavailable));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRPushAVStreamTransportClusterUpdateMotionZoneOptionsParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull connectionID __attribute__((unavailable));
@property (copy, nonatomic) NSArray * _Nullable motionZones __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable motionSensitivity __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRChimeClusterPlayChimeSoundParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable chimeID __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRAVAnalysisClusterEnableContextTriggersParams : NSObject <NSCopying>
@property (copy, nonatomic) NSArray * _Nullable contextTriggers __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRAVAnalysisClusterDisableContextTriggersParams : NSObject <NSCopying>
@property (copy, nonatomic) NSArray * _Nullable contextTriggers __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRAVAnalysisClusterEstablishAnalysisStreamParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull nodeID __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRAVAnalysisClusterEstablishAnalysisStreamResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull analysisStreamID __attribute__((unavailable));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRAVAnalysisClusterActivateAnalysisStreamParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull analysisStreamID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable webRTCEndpointID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable pushAVEndpointID __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRAVAnalysisClusterDeactivateAnalysisStreamParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull analysisStreamID __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRAVAnalysisClusterRemoveAnalysisStreamParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull analysisStreamID __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRCommodityTariffClusterGetTariffComponentParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull tariffComponentID __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRCommodityTariffClusterGetTariffComponentResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSString * _Nullable label __attribute__((unavailable));
@property (copy, nonatomic) NSArray * _Nonnull dayEntryIDs __attribute__((unavailable));
@property (copy, nonatomic) MTRCommodityTariffClusterTariffComponentStruct * _Nonnull tariffComponent __attribute__((unavailable));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRCommodityTariffClusterGetDayEntryParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull dayEntryID __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRCommodityTariffClusterGetDayEntryResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) MTRCommodityTariffClusterDayEntryStruct * _Nonnull dayEntry __attribute__((unavailable));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) __attribute__((unavailable));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRCommissionerControlClusterRequestCommissioningApprovalParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull requestID API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull vendorID API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull productID API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSString * _Nullable label API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRCommissionerControlClusterCommissionNodeParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull requestID API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull responseTimeoutSeconds API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRCommissionerControlClusterReverseOpenCommissioningWindowParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull commissioningTimeout API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSData * _Nonnull pakePasscodeVerifier API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull discriminator API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSNumber * _Nonnull iterations API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic) NSData * _Nonnull salt API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRJointFabricDatastoreClusterAddKeySetParams : NSObject <NSCopying>
@property (copy, nonatomic) MTRJointFabricDatastoreClusterDatastoreGroupKeySetStruct * _Nonnull groupKeySet __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRJointFabricDatastoreClusterUpdateKeySetParams : NSObject <NSCopying>
@property (copy, nonatomic) MTRJointFabricDatastoreClusterDatastoreGroupKeySetStruct * _Nonnull groupKeySet __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRJointFabricDatastoreClusterRemoveKeySetParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull groupKeySetID __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRJointFabricDatastoreClusterAddGroupParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull groupID __attribute__((unavailable));
@property (copy, nonatomic) NSString * _Nonnull friendlyName __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable groupKeySetID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable groupCAT __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable groupCATVersion __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull groupPermission __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRJointFabricDatastoreClusterUpdateGroupParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull groupID __attribute__((unavailable));
@property (copy, nonatomic) NSString * _Nullable friendlyName __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable groupKeySetID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable groupCAT __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable groupCATVersion __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable groupPermission __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRJointFabricDatastoreClusterRemoveGroupParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull groupID __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRJointFabricDatastoreClusterAddAdminParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull nodeID __attribute__((unavailable));
@property (copy, nonatomic) NSString * _Nonnull friendlyName __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull vendorID __attribute__((unavailable));
@property (copy, nonatomic) NSData * _Nonnull icac __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRJointFabricDatastoreClusterUpdateAdminParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull nodeID __attribute__((unavailable));
@property (copy, nonatomic) NSString * _Nullable friendlyName __attribute__((unavailable));
@property (copy, nonatomic) NSData * _Nullable icac __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRJointFabricDatastoreClusterRemoveAdminParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull nodeID __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRJointFabricDatastoreClusterAddPendingNodeParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull nodeID __attribute__((unavailable));
@property (copy, nonatomic) NSString * _Nonnull friendlyName __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRJointFabricDatastoreClusterRefreshNodeParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull nodeID __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRJointFabricDatastoreClusterUpdateNodeParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull nodeID __attribute__((unavailable));
@property (copy, nonatomic) NSString * _Nonnull friendlyName __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRJointFabricDatastoreClusterRemoveNodeParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull nodeID __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRJointFabricDatastoreClusterUpdateEndpointForNodeParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull endpointID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull nodeID __attribute__((unavailable));
@property (copy, nonatomic) NSString * _Nonnull friendlyName __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRJointFabricDatastoreClusterAddGroupIDToEndpointForNodeParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull nodeID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull endpointID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull groupID __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRJointFabricDatastoreClusterRemoveGroupIDFromEndpointForNodeParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull nodeID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull endpointID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull groupID __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRJointFabricDatastoreClusterAddBindingToEndpointForNodeParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull nodeID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull endpointID __attribute__((unavailable));
@property (copy, nonatomic) MTRJointFabricDatastoreClusterDatastoreBindingTargetStruct * _Nonnull binding __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRJointFabricDatastoreClusterRemoveBindingFromEndpointForNodeParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull listID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull endpointID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull nodeID __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRJointFabricDatastoreClusterAddACLToNodeParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull nodeID __attribute__((unavailable));
@property (copy, nonatomic) MTRJointFabricDatastoreClusterDatastoreAccessControlEntryStruct * _Nonnull aclEntry __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRJointFabricDatastoreClusterRemoveACLFromNodeParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull listID __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull nodeID __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRJointFabricAdministratorClusterICACCSRRequestParams : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRJointFabricAdministratorClusterICACCSRResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull statusCode __attribute__((unavailable));
@property (copy, nonatomic) NSData * _Nullable icaccsr __attribute__((unavailable));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRJointFabricAdministratorClusterAddICACParams : NSObject <NSCopying>
@property (copy, nonatomic) NSData * _Nonnull icacValue __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRJointFabricAdministratorClusterICACResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull statusCode __attribute__((unavailable));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRJointFabricAdministratorClusterOpenJointCommissioningWindowParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull commissioningTimeout __attribute__((unavailable));
@property (copy, nonatomic) NSData * _Nonnull pakePasscodeVerifier __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull discriminator __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull iterations __attribute__((unavailable));
@property (copy, nonatomic) NSData * _Nonnull salt __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRJointFabricAdministratorClusterTransferAnchorRequestParams : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRJointFabricAdministratorClusterTransferAnchorResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull statusCode __attribute__((unavailable));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRJointFabricAdministratorClusterTransferAnchorCompleteParams : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRJointFabricAdministratorClusterAnnounceJointFabricAdministratorParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull endpointID __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRTLSCertificateManagementClusterProvisionRootCertificateParams : NSObject <NSCopying>
@property (copy, nonatomic) NSData * _Nonnull certificate __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable caid __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRTLSCertificateManagementClusterProvisionRootCertificateResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull caid __attribute__((unavailable));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRTLSCertificateManagementClusterFindRootCertificateParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable caid __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRTLSCertificateManagementClusterFindRootCertificateResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSArray * _Nonnull certificateDetails __attribute__((unavailable));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRTLSCertificateManagementClusterLookupRootCertificateParams : NSObject <NSCopying>
@property (copy, nonatomic) NSData * _Nonnull fingerprint __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRTLSCertificateManagementClusterLookupRootCertificateResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull caid __attribute__((unavailable));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRTLSCertificateManagementClusterRemoveRootCertificateParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull caid __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRTLSCertificateManagementClusterClientCSRParams : NSObject <NSCopying>
@property (copy, nonatomic) NSData * _Nonnull nonce __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable ccdid __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRTLSCertificateManagementClusterClientCSRResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull ccdid __attribute__((unavailable));
@property (copy, nonatomic) NSData * _Nonnull csr __attribute__((unavailable));
@property (copy, nonatomic) NSData * _Nonnull nonceSignature __attribute__((unavailable));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRTLSCertificateManagementClusterProvisionClientCertificateParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull ccdid __attribute__((unavailable));
@property (copy, nonatomic) NSData * _Nonnull clientCertificate __attribute__((unavailable));
@property (copy, nonatomic) NSArray * _Nonnull intermediateCertificates __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRTLSCertificateManagementClusterFindClientCertificateParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable ccdid __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRTLSCertificateManagementClusterFindClientCertificateResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSArray * _Nonnull certificateDetails __attribute__((unavailable));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRTLSCertificateManagementClusterLookupClientCertificateParams : NSObject <NSCopying>
@property (copy, nonatomic) NSData * _Nonnull fingerprint __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRTLSCertificateManagementClusterLookupClientCertificateResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull ccdid __attribute__((unavailable));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRTLSCertificateManagementClusterRemoveClientCertificateParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull ccdid __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRTLSClientManagementClusterProvisionEndpointParams : NSObject <NSCopying>
@property (copy, nonatomic) NSData * _Nonnull hostname __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull port __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull caid __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable ccdid __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nullable endpointID __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRTLSClientManagementClusterProvisionEndpointResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull endpointID __attribute__((unavailable));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRTLSClientManagementClusterFindEndpointParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull endpointID __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRTLSClientManagementClusterFindEndpointResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) MTRTLSClientManagementClusterTLSEndpointStruct * _Nonnull endpoint __attribute__((unavailable));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRTLSClientManagementClusterRemoveEndpointParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull endpointID __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTRUnitTestingClusterTestParams : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTRTestClusterClusterTestParams : MTRUnitTestingClusterTestParams
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTRUnitTestingClusterTestSpecificResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull returnValue API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0));
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTRTestClusterClusterTestSpecificResponseParams : MTRUnitTestingClusterTestSpecificResponseParams
@property (copy, nonatomic) NSNumber * _Nonnull returnValue API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTRUnitTestingClusterTestNotHandledParams : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTRTestClusterClusterTestNotHandledParams : MTRUnitTestingClusterTestNotHandledParams
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTRUnitTestingClusterTestAddArgumentsResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull returnValue API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0));
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTRTestClusterClusterTestAddArgumentsResponseParams : MTRUnitTestingClusterTestAddArgumentsResponseParams
@property (copy, nonatomic) NSNumber * _Nonnull returnValue API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTRUnitTestingClusterTestSpecificParams : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTRTestClusterClusterTestSpecificParams : MTRUnitTestingClusterTestSpecificParams
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTRUnitTestingClusterTestSimpleArgumentResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull returnValue API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0));
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTRTestClusterClusterTestSimpleArgumentResponseParams : MTRUnitTestingClusterTestSimpleArgumentResponseParams
@property (copy, nonatomic) NSNumber * _Nonnull returnValue API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTRUnitTestingClusterTestUnknownCommandParams : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTRTestClusterClusterTestUnknownCommandParams : MTRUnitTestingClusterTestUnknownCommandParams
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTRUnitTestingClusterTestStructArrayArgumentResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSArray * _Nonnull arg1 API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSArray * _Nonnull arg2 API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSArray * _Nonnull arg3 API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSArray * _Nonnull arg4 API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nonnull arg5 API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nonnull arg6 API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0));
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTRTestClusterClusterTestStructArrayArgumentResponseParams : MTRUnitTestingClusterTestStructArrayArgumentResponseParams
@property (copy, nonatomic) NSArray * _Nonnull arg1 API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSArray * _Nonnull arg2 API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSArray * _Nonnull arg3 API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSArray * _Nonnull arg4 API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nonnull arg5 API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nonnull arg6 API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTRUnitTestingClusterTestAddArgumentsParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull arg1 API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nonnull arg2 API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTRTestClusterClusterTestAddArgumentsParams : MTRUnitTestingClusterTestAddArgumentsParams
@property (copy, nonatomic) NSNumber * _Nonnull arg1 API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nonnull arg2 API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTRUnitTestingClusterTestListInt8UReverseResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSArray * _Nonnull arg1 API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0));
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTRTestClusterClusterTestListInt8UReverseResponseParams : MTRUnitTestingClusterTestListInt8UReverseResponseParams
@property (copy, nonatomic) NSArray * _Nonnull arg1 API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTRUnitTestingClusterTestSimpleArgumentRequestParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull arg1 API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTRTestClusterClusterTestSimpleArgumentRequestParams : MTRUnitTestingClusterTestSimpleArgumentRequestParams
@property (copy, nonatomic) NSNumber * _Nonnull arg1 API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTRUnitTestingClusterTestEnumsResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull arg1 API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nonnull arg2 API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0));
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTRTestClusterClusterTestEnumsResponseParams : MTRUnitTestingClusterTestEnumsResponseParams
@property (copy, nonatomic) NSNumber * _Nonnull arg1 API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nonnull arg2 API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTRUnitTestingClusterTestStructArrayArgumentRequestParams : NSObject <NSCopying>
@property (copy, nonatomic) NSArray * _Nonnull arg1 API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSArray * _Nonnull arg2 API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSArray * _Nonnull arg3 API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSArray * _Nonnull arg4 API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nonnull arg5 API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nonnull arg6 API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTRTestClusterClusterTestStructArrayArgumentRequestParams : MTRUnitTestingClusterTestStructArrayArgumentRequestParams
@property (copy, nonatomic) NSArray * _Nonnull arg1 API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSArray * _Nonnull arg2 API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSArray * _Nonnull arg3 API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSArray * _Nonnull arg4 API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nonnull arg5 API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nonnull arg6 API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTRUnitTestingClusterTestNullableOptionalResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull wasPresent API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nullable wasNull API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nullable value API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nullable originalValue API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0));
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTRTestClusterClusterTestNullableOptionalResponseParams : MTRUnitTestingClusterTestNullableOptionalResponseParams
@property (copy, nonatomic) NSNumber * _Nonnull wasPresent API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nullable wasNull API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nullable value API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nullable originalValue API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTRUnitTestingClusterTestStructArgumentRequestParams : NSObject <NSCopying>
@property (copy, nonatomic) MTRUnitTestingClusterSimpleStruct * _Nonnull arg1 API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTRTestClusterClusterTestStructArgumentRequestParams : MTRUnitTestingClusterTestStructArgumentRequestParams
@property (copy, nonatomic) MTRUnitTestingClusterSimpleStruct * _Nonnull arg1 API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTRUnitTestingClusterTestComplexNullableOptionalResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull nullableIntWasNull API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nullable nullableIntValue API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nonnull optionalIntWasPresent API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nullable optionalIntValue API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nonnull nullableOptionalIntWasPresent API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nullable nullableOptionalIntWasNull API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nullable nullableOptionalIntValue API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nonnull nullableStringWasNull API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSString * _Nullable nullableStringValue API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nonnull optionalStringWasPresent API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSString * _Nullable optionalStringValue API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nonnull nullableOptionalStringWasPresent API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nullable nullableOptionalStringWasNull API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSString * _Nullable nullableOptionalStringValue API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nonnull nullableStructWasNull API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) MTRUnitTestingClusterSimpleStruct * _Nullable nullableStructValue API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nonnull optionalStructWasPresent API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) MTRUnitTestingClusterSimpleStruct * _Nullable optionalStructValue API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nonnull nullableOptionalStructWasPresent API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nullable nullableOptionalStructWasNull API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) MTRUnitTestingClusterSimpleStruct * _Nullable nullableOptionalStructValue API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nonnull nullableListWasNull API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSArray * _Nullable nullableListValue API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nonnull optionalListWasPresent API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSArray * _Nullable optionalListValue API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nonnull nullableOptionalListWasPresent API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nullable nullableOptionalListWasNull API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSArray * _Nullable nullableOptionalListValue API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0));
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTRTestClusterClusterTestComplexNullableOptionalResponseParams : MTRUnitTestingClusterTestComplexNullableOptionalResponseParams
@property (copy, nonatomic) NSNumber * _Nonnull nullableIntWasNull API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nullable nullableIntValue API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nonnull optionalIntWasPresent API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nullable optionalIntValue API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nonnull nullableOptionalIntWasPresent API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nullable nullableOptionalIntWasNull API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nullable nullableOptionalIntValue API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nonnull nullableStringWasNull API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSString * _Nullable nullableStringValue API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nonnull optionalStringWasPresent API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSString * _Nullable optionalStringValue API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nonnull nullableOptionalStringWasPresent API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nullable nullableOptionalStringWasNull API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSString * _Nullable nullableOptionalStringValue API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nonnull nullableStructWasNull API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) MTRUnitTestingClusterSimpleStruct * _Nullable nullableStructValue API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nonnull optionalStructWasPresent API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) MTRUnitTestingClusterSimpleStruct * _Nullable optionalStructValue API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nonnull nullableOptionalStructWasPresent API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nullable nullableOptionalStructWasNull API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) MTRUnitTestingClusterSimpleStruct * _Nullable nullableOptionalStructValue API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nonnull nullableListWasNull API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSArray * _Nullable nullableListValue API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nonnull optionalListWasPresent API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSArray * _Nullable optionalListValue API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nonnull nullableOptionalListWasPresent API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nullable nullableOptionalListWasNull API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSArray * _Nullable nullableOptionalListValue API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTRUnitTestingClusterTestNestedStructArgumentRequestParams : NSObject <NSCopying>
@property (copy, nonatomic) MTRUnitTestingClusterNestedStruct * _Nonnull arg1 API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTRTestClusterClusterTestNestedStructArgumentRequestParams : MTRUnitTestingClusterTestNestedStructArgumentRequestParams
@property (copy, nonatomic) MTRUnitTestingClusterNestedStruct * _Nonnull arg1 API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTRUnitTestingClusterBooleanResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull value API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0));
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTRTestClusterClusterBooleanResponseParams : MTRUnitTestingClusterBooleanResponseParams
@property (copy, nonatomic) NSNumber * _Nonnull value API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTRUnitTestingClusterTestListStructArgumentRequestParams : NSObject <NSCopying>
@property (copy, nonatomic) NSArray * _Nonnull arg1 API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTRTestClusterClusterTestListStructArgumentRequestParams : MTRUnitTestingClusterTestListStructArgumentRequestParams
@property (copy, nonatomic) NSArray * _Nonnull arg1 API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTRUnitTestingClusterSimpleStructResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) MTRUnitTestingClusterSimpleStruct * _Nonnull arg1 API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0));
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTRTestClusterClusterSimpleStructResponseParams : MTRUnitTestingClusterSimpleStructResponseParams
@property (copy, nonatomic) MTRUnitTestingClusterSimpleStruct * _Nonnull arg1 API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTRUnitTestingClusterTestListInt8UArgumentRequestParams : NSObject <NSCopying>
@property (copy, nonatomic) NSArray * _Nonnull arg1 API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTRTestClusterClusterTestListInt8UArgumentRequestParams : MTRUnitTestingClusterTestListInt8UArgumentRequestParams
@property (copy, nonatomic) NSArray * _Nonnull arg1 API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTRUnitTestingClusterTestEmitTestEventResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull value API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0));
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTRTestClusterClusterTestEmitTestEventResponseParams : MTRUnitTestingClusterTestEmitTestEventResponseParams
@property (copy, nonatomic) NSNumber * _Nonnull value API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTRUnitTestingClusterTestNestedStructListArgumentRequestParams : NSObject <NSCopying>
@property (copy, nonatomic) MTRUnitTestingClusterNestedStructList * _Nonnull arg1 API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTRTestClusterClusterTestNestedStructListArgumentRequestParams : MTRUnitTestingClusterTestNestedStructListArgumentRequestParams
@property (copy, nonatomic) MTRUnitTestingClusterNestedStructList * _Nonnull arg1 API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTRUnitTestingClusterTestEmitTestFabricScopedEventResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull value API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0));
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTRTestClusterClusterTestEmitTestFabricScopedEventResponseParams : MTRUnitTestingClusterTestEmitTestFabricScopedEventResponseParams
@property (copy, nonatomic) NSNumber * _Nonnull value API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTRUnitTestingClusterTestListNestedStructListArgumentRequestParams : NSObject <NSCopying>
@property (copy, nonatomic) NSArray * _Nonnull arg1 API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTRTestClusterClusterTestListNestedStructListArgumentRequestParams : MTRUnitTestingClusterTestListNestedStructListArgumentRequestParams
@property (copy, nonatomic) NSArray * _Nonnull arg1 API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRUnitTestingClusterTestBatchHelperResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSData * _Nonnull buffer __attribute__((unavailable));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) __attribute__((unavailable));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTRUnitTestingClusterTestListInt8UReverseRequestParams : NSObject <NSCopying>
@property (copy, nonatomic) NSArray * _Nonnull arg1 API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTRTestClusterClusterTestListInt8UReverseRequestParams : MTRUnitTestingClusterTestListInt8UReverseRequestParams
@property (copy, nonatomic) NSArray * _Nonnull arg1 API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRUnitTestingClusterStringEchoResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSData * _Nonnull payload __attribute__((unavailable));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) __attribute__((unavailable));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTRUnitTestingClusterTestEnumsRequestParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull arg1 API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nonnull arg2 API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTRTestClusterClusterTestEnumsRequestParams : MTRUnitTestingClusterTestEnumsRequestParams
@property (copy, nonatomic) NSNumber * _Nonnull arg1 API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nonnull arg2 API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRUnitTestingClusterGlobalEchoResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) MTRDataTypeTestGlobalStruct * _Nonnull field1 __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull field2 __attribute__((unavailable));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) __attribute__((unavailable));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTRUnitTestingClusterTestNullableOptionalRequestParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable arg1 API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTRTestClusterClusterTestNullableOptionalRequestParams : MTRUnitTestingClusterTestNullableOptionalRequestParams
@property (copy, nonatomic) NSNumber * _Nullable arg1 API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTRUnitTestingClusterTestComplexNullableOptionalRequestParams : NSObject <NSCopying>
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
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTRTestClusterClusterTestComplexNullableOptionalRequestParams : MTRUnitTestingClusterTestComplexNullableOptionalRequestParams
@property (copy, nonatomic) NSNumber * _Nullable nullableInt API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nullable optionalInt API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nullable nullableOptionalInt API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSString * _Nullable nullableString API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSString * _Nullable optionalString API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSString * _Nullable nullableOptionalString API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) MTRUnitTestingClusterSimpleStruct * _Nullable nullableStruct API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) MTRUnitTestingClusterSimpleStruct * _Nullable optionalStruct API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) MTRUnitTestingClusterSimpleStruct * _Nullable nullableOptionalStruct API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSArray * _Nullable nullableList API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSArray * _Nullable optionalList API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSArray * _Nullable nullableOptionalList API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTRUnitTestingClusterSimpleStructEchoRequestParams : NSObject <NSCopying>
@property (copy, nonatomic) MTRUnitTestingClusterSimpleStruct * _Nonnull arg1 API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTRTestClusterClusterSimpleStructEchoRequestParams : MTRUnitTestingClusterSimpleStructEchoRequestParams
@property (copy, nonatomic) MTRUnitTestingClusterSimpleStruct * _Nonnull arg1 API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTRUnitTestingClusterTimedInvokeRequestParams : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTRTestClusterClusterTimedInvokeRequestParams : MTRUnitTestingClusterTimedInvokeRequestParams
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTRUnitTestingClusterTestSimpleOptionalArgumentRequestParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nullable arg1 API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTRTestClusterClusterTestSimpleOptionalArgumentRequestParams : MTRUnitTestingClusterTestSimpleOptionalArgumentRequestParams
@property (copy, nonatomic) NSNumber * _Nullable arg1 API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTRUnitTestingClusterTestEmitTestEventRequestParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull arg1 API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nonnull arg2 API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nonnull arg3 API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTRTestClusterClusterTestEmitTestEventRequestParams : MTRUnitTestingClusterTestEmitTestEventRequestParams
@property (copy, nonatomic) NSNumber * _Nonnull arg1 API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nonnull arg2 API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nonnull arg3 API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTRUnitTestingClusterTestEmitTestFabricScopedEventRequestParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull arg1 API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTRTestClusterClusterTestEmitTestFabricScopedEventRequestParams : MTRUnitTestingClusterTestEmitTestFabricScopedEventRequestParams
@property (copy, nonatomic) NSNumber * _Nonnull arg1 API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRUnitTestingClusterTestBatchHelperRequestParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull sleepBeforeResponseTimeMs __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull sizeOfResponseBuffer __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull fillCharacter __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRUnitTestingClusterTestSecondBatchHelperRequestParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull sleepBeforeResponseTimeMs __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull sizeOfResponseBuffer __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull fillCharacter __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRUnitTestingClusterStringEchoRequestParams : NSObject <NSCopying>
@property (copy, nonatomic) NSData * _Nonnull payload __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRUnitTestingClusterGlobalEchoRequestParams : NSObject <NSCopying>
@property (copy, nonatomic) MTRDataTypeTestGlobalStruct * _Nonnull field1 __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull field2 __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRUnitTestingClusterTestCheckCommandFlagsParams : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRUnitTestingClusterTestDifferentVendorMeiRequestParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull arg1 __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRUnitTestingClusterTestDifferentVendorMeiResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull arg1 __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull eventNumber __attribute__((unavailable));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRSampleMEIClusterPingParams : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRSampleMEIClusterAddArgumentsResponseParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull returnValue __attribute__((unavailable));
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) __attribute__((unavailable));
@end

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRSampleMEIClusterAddArgumentsParams : NSObject <NSCopying>
@property (copy, nonatomic) NSNumber * _Nonnull arg1 __attribute__((unavailable));
@property (copy, nonatomic) NSNumber * _Nonnull arg2 __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSNumber *timedInvokeTimeoutMs;
@property (copy, nonatomic, nullable) NSNumber *serverSideProcessingTimeout;
@end

#ifdef __cplusplus
}
#endif
