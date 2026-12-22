#pragma once
#include <os/availability.h>
#import <NetworkExtension/NEProvider.h>
#import <NetworkExtension/NEFilterFlow.h>

@class NEFilterProviderConfiguration;
@class NEFilterReport;

#ifdef __cplusplus
extern "C" {
#endif

extern const NSString *NEFilterProviderRemediationMapRemediationURLs API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(macos, watchos, tvos);
extern const NSString *NEFilterProviderRemediationMapRemediationButtonTexts API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(macos, watchos, tvos);

#define NEFilterProviderRemediationURLFlowURLHostname @"NE_FLOW_HOSTNAME"
#define NEFilterProviderRemediationURLFlowURL @"NE_FLOW_URL"
#define NEFilterProviderRemediationURLOrganization @"NE_ORGANIZATION"
#define NEFilterProviderRemediationURLUsername @"NE_USERNAME"

API_AVAILABLE(macos(10.15), ios(9.0)) API_UNAVAILABLE(watchos, tvos)
@interface NEFilterProvider : NEProvider
- (void)startFilterWithCompletionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler API_AVAILABLE(macos(10.15), ios(9.0)) API_UNAVAILABLE(watchos, tvos);
- (void)stopFilterWithReason:(NEProviderStopReason)reason completionHandler:(nonnull void (^)(void))completionHandler API_AVAILABLE(macos(10.15), ios(9.0)) API_UNAVAILABLE(watchos, tvos);
@property (readonly) NEFilterProviderConfiguration * _Nonnull filterConfiguration API_AVAILABLE(ios(9.0), macos(10.15)) API_UNAVAILABLE(tvos, watchos);
- (void)handleReport:(nonnull NEFilterReport *)report API_AVAILABLE(macos(10.15), ios(11.0)) API_UNAVAILABLE(watchos, tvos);
@end

enum __attribute__((enum_extensibility(open))) NEFilterReportFrequency : NSInteger;
typedef enum NEFilterReportFrequency NEFilterReportFrequency;

enum __attribute__((swift_name("NEFilterReport.Frequency"))) API_AVAILABLE(macos(10.15.4)) API_UNAVAILABLE(ios, watchos, tvos) NEFilterReportFrequency : NSInteger {
    NEFilterReportFrequencyNone,
    NEFilterReportFrequencyLow,
    NEFilterReportFrequencyMedium,
    NEFilterReportFrequencyHigh
};

API_AVAILABLE(macos(10.15), ios(9.0)) API_UNAVAILABLE(watchos, tvos)
@interface NEFilterVerdict : NSObject <NSSecureCoding, NSCopying>
@property BOOL shouldReport API_AVAILABLE(ios(11.0), macos(10.15)) API_UNAVAILABLE(tvos, watchos);
@end

API_AVAILABLE(macos(10.15), ios(9.0)) API_UNAVAILABLE(watchos, tvos)
@interface NEFilterNewFlowVerdict : NEFilterVerdict <NSSecureCoding, NSCopying>
@property NEFilterReportFrequency statisticsReportFrequency API_AVAILABLE(macos(10.15.4)) API_UNAVAILABLE(ios, tvos, watchos);
+ (nonnull NEFilterNewFlowVerdict *)needRulesVerdict API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(macos, watchos, tvos);
+ (nonnull NEFilterNewFlowVerdict *)allowVerdict API_AVAILABLE(macos(10.15), ios(9.0)) API_UNAVAILABLE(watchos, tvos);
+ (nonnull NEFilterNewFlowVerdict *)dropVerdict API_AVAILABLE(macos(10.15), ios(9.0)) API_UNAVAILABLE(watchos, tvos);
+ (nonnull NEFilterNewFlowVerdict *)remediateVerdictWithRemediationURLMapKey:(nonnull NSString *)remediationURLMapKey remediationButtonTextMapKey:(nonnull NSString *)remediationButtonTextMapKey API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(macos, watchos, tvos);
+ (nonnull NEFilterNewFlowVerdict *)URLAppendStringVerdictWithMapKey:(nonnull NSString *)urlAppendMapKey API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(macos, watchos, tvos);
+ (nonnull NEFilterNewFlowVerdict *)filterDataVerdictWithFilterInbound:(BOOL)filterInbound peekInboundBytes:(NSUInteger)peekInboundBytes filterOutbound:(BOOL)filterOutbound peekOutboundBytes:(NSUInteger)peekOutboundBytes API_AVAILABLE(macos(10.15), ios(9.0)) API_UNAVAILABLE(watchos, tvos);
+ (nonnull NEFilterNewFlowVerdict *)pauseVerdict API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, watchos, tvos);
@end

API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface NEFilterControlVerdict : NEFilterNewFlowVerdict <NSSecureCoding, NSCopying>
+ (nonnull NEFilterControlVerdict *)allowVerdictWithUpdateRules:(BOOL)updateRules API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(macos, watchos, tvos);
+ (nonnull NEFilterControlVerdict *)dropVerdictWithUpdateRules:(BOOL)updateRules API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(macos, watchos, tvos);
+ (nonnull NEFilterControlVerdict *)updateRules API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(macos, watchos, tvos);
@end

enum __attribute__((enum_extensibility(open))) NEFilterAction : NSInteger;
typedef enum NEFilterAction NEFilterAction;

enum API_AVAILABLE(macos(10.15), ios(11.0)) API_UNAVAILABLE(watchos, tvos) NEFilterAction : NSInteger {
    NEFilterActionInvalid API_AVAILABLE(macos(10.15), ios(11.0)) = 0,
    NEFilterActionAllow API_AVAILABLE(macos(10.15), ios(11.0)) = 1,
    NEFilterActionDrop API_AVAILABLE(macos(10.15), ios(11.0)) = 2,
    NEFilterActionRemediate API_AVAILABLE(ios(11.0)) = 3,
    NEFilterActionFilterData API_AVAILABLE(macos(10.15), ios(11.0)) = 4
};
enum __attribute__((enum_extensibility(open))) NEFilterReportEvent : NSInteger;
typedef enum NEFilterReportEvent NEFilterReportEvent;

enum __attribute__((swift_name("NEFilterReport.Event"))) API_AVAILABLE(macos(10.15), ios(13.0)) API_UNAVAILABLE(watchos, tvos) NEFilterReportEvent : NSInteger {
    NEFilterReportEventNewFlow = 1,
    NEFilterReportEventDataDecision = 2,
    NEFilterReportEventFlowClosed = 3,
    NEFilterReportEventStatistics API_AVAILABLE(macos(10.15.4)) API_UNAVAILABLE(ios, watchos, tvos) = 4
};

API_AVAILABLE(macos(10.15), ios(11.0)) API_UNAVAILABLE(watchos, tvos)
@interface NEFilterReport : NSObject <NSSecureCoding, NSCopying>
@property (readonly, nullable) NEFilterFlow *flow API_AVAILABLE(ios(11.0), macos(10.15)) API_UNAVAILABLE(tvos, watchos);
@property (readonly) NEFilterAction action API_AVAILABLE(ios(11.0), macos(10.15)) API_UNAVAILABLE(tvos, watchos);
@property (readonly) NEFilterReportEvent event API_AVAILABLE(ios(13.0), macos(10.15)) API_UNAVAILABLE(tvos, watchos);
@property (readonly) NSUInteger bytesInboundCount API_AVAILABLE(ios(13.0), macos(10.15)) API_UNAVAILABLE(tvos, watchos);
@property (readonly) NSUInteger bytesOutboundCount API_AVAILABLE(ios(13.0), macos(10.15)) API_UNAVAILABLE(tvos, watchos);
@end

#ifdef __cplusplus
}
#endif
