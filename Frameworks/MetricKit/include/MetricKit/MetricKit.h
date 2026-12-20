#pragma once
#import <Foundation/Foundation.h>

#import <os/log.h>

NS_ASSUME_NONNULL_BEGIN

/// Identifier of a launch measurement task.
typedef const NSString *const MXLaunchTaskID NS_TYPED_EXTENSIBLE_ENUM;
@class MXMetricPayload, MXDiagnosticPayload;
/// Receives metric and diagnostic payloads.
@protocol MXMetricManagerSubscriber <NSObject>
@optional
- (void)didReceiveMetricPayloads:(NSArray<MXMetricPayload *> *)payloads;
- (void)didReceiveDiagnosticPayloads:(NSArray<MXDiagnosticPayload *> *)payloads;
@end
/// Aggregated metric data.
@interface MXMetricPayload : NSObject
@end
/// Aggregated diagnostic data.
@interface MXDiagnosticPayload : NSObject
@end
/// Base class for a diagnostic report.
@interface MXDiagnostic : NSObject
@end
@interface MXCrashDiagnostic : MXDiagnostic
@end
@interface MXHangDiagnostic : MXDiagnostic
@end
@interface MXCPUExceptionDiagnostic : MXDiagnostic
@end
@interface MXDiskWriteExceptionDiagnostic : MXDiagnostic
@end
/// Unit for average pixel luminance.
@interface MXUnitAveragePixelLuminance : NSDimension
@end
/// Collects metric and diagnostic reports for an app.
@interface MXMetricManager : NSObject
@property (class, readonly) MXMetricManager *sharedManager;
@property (readonly) NSArray<MXMetricPayload *> *pastPayloads;
@property (readonly) NSArray<MXDiagnosticPayload *> *pastDiagnosticPayloads;
+ (nullable os_log_t)makeLogHandleWithCategory:(NSString *)category NS_SWIFT_NAME(makeLogHandle(category:));
- (void)addSubscriber:(id<MXMetricManagerSubscriber>)subscriber;
- (void)removeSubscriber:(id<MXMetricManagerSubscriber>)subscriber;
+ (BOOL)extendLaunchMeasurementForTaskID:(MXLaunchTaskID)taskID error:(NSError * _Nullable * _Nullable)error;
+ (BOOL)finishExtendedLaunchMeasurementForTaskID:(MXLaunchTaskID)taskID error:(NSError * _Nullable * _Nullable)error;
@end

NS_ASSUME_NONNULL_END

#import "MXCPUExceptionDiagnostic.h"
#import "MXCrashDiagnostic.h"
#import "MXDiagnostic.h"
#import "MXDiagnosticPayload.h"
#import "MXDiskWriteExceptionDiagnostic.h"
#import "MXHangDiagnostic.h"
#import "MXMetricManager.h"
#import "MXMetricPayload.h"
#import "MXUnit.h"
