#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Network/Network.h>
#import <os/availability.h>
#import <NetworkExtension/NEHotspotNetwork.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) NEHotspotHelperCommandType : NSInteger;
typedef enum NEHotspotHelperCommandType NEHotspotHelperCommandType;

enum API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(macos, watchos, tvos) NEHotspotHelperCommandType : NSInteger {
    kNEHotspotHelperCommandTypeNone = 0,
    kNEHotspotHelperCommandTypeFilterScanList = 1,
    kNEHotspotHelperCommandTypeEvaluate = 2,
    kNEHotspotHelperCommandTypeAuthenticate = 3,
    kNEHotspotHelperCommandTypePresentUI = 4,
    kNEHotspotHelperCommandTypeMaintain = 5,
    kNEHotspotHelperCommandTypeLogoff = 6
};
enum __attribute__((enum_extensibility(open))) NEHotspotHelperResult : NSInteger;
typedef enum NEHotspotHelperResult NEHotspotHelperResult;

enum API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(macos, watchos, tvos) NEHotspotHelperResult : NSInteger {
    kNEHotspotHelperResultSuccess = 0,
    kNEHotspotHelperResultFailure = 1,
    kNEHotspotHelperResultUIRequired = 2,
    kNEHotspotHelperResultCommandNotRecognized = 3,
    kNEHotspotHelperResultAuthenticationRequired = 4,
    kNEHotspotHelperResultUnsupportedNetwork = 5,
    kNEHotspotHelperResultTemporaryFailure = 6
};
enum __attribute__((enum_extensibility(open))) NEHotspotHelperConfidence : NSInteger;
typedef enum NEHotspotHelperConfidence NEHotspotHelperConfidence;

enum API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(macos, watchos, tvos) NEHotspotHelperConfidence : NSInteger {
    kNEHotspotHelperConfidenceNone = 0,
    kNEHotspotHelperConfidenceLow = 1,
    kNEHotspotHelperConfidenceHigh = 2
};

API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(macos, tvos, watchos)
@interface NEHotspotNetwork(HotspotHelper)
@property (readonly) double signalStrength API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(macos, tvos, watchos);
@property (readonly, getter=isSecure) BOOL secure API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(macos, tvos, watchos);
@property (readonly, getter=didAutoJoin) BOOL autoJoined API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(macos, tvos, watchos);
@property (readonly, getter=didJustJoin) BOOL justJoined API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(macos, tvos, watchos);
@property (readonly, getter=isChosenHelper) BOOL chosenHelper API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(macos, tvos, watchos);
- (void)setConfidence:(NEHotspotHelperConfidence)confidence API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(macos, watchos, tvos);
- (void)setPassword:(nonnull NSString *)password API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(macos, watchos, tvos);
@end

@class NEHotspotHelperResponse;
@class NWTCPConnection;
@class NWUDPSession;
@class NWEndpoint;

API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface NEHotspotHelperCommand : NSObject
@property (readonly) NEHotspotHelperCommandType commandType API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(macos, tvos, watchos);
@property (readonly, nullable) NEHotspotNetwork *network API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(macos, tvos, watchos);
@property (readonly, nullable) NSArray<NEHotspotNetwork *> *networkList API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(macos, tvos, watchos);
- (nonnull NEHotspotHelperResponse *)createResponse:(NEHotspotHelperResult)result API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(macos, watchos, tvos);
@property (readonly) nw_interface_t _Nonnull interface API_AVAILABLE(ios(18.0), visionos(2.0)) API_UNAVAILABLE(macos, tvos, watchos);
- (nonnull NWTCPConnection *)createTCPConnection:(nonnull NWEndpoint *)endpoint API_DEPRECATED("No longer supported.", ios(9.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(macos, watchos, tvos);
- (nonnull NWUDPSession *)createUDPSession:(nonnull NWEndpoint *)endpoint API_DEPRECATED("No longer supported.", ios(9.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(macos, watchos, tvos);
@end

API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface NEHotspotHelperResponse : NSObject
- (void)setNetwork:(nonnull NEHotspotNetwork *)network API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(macos, watchos, tvos);
- (void)setNetworkList:(nonnull NSArray<NEHotspotNetwork *> *)networkList API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(macos, watchos, tvos);
- (void)deliver API_DEPRECATED("No longer supported.", ios(9.0, 26.0)) API_UNAVAILABLE(macos, watchos, tvos);
@end

typedef void (^NEHotspotHelperHandler)(NEHotspotHelperCommand * _Nonnull) API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(macos, watchos, tvos);
extern const NSString *kNEHotspotHelperOptionDisplayName API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(macos, watchos, tvos);

API_DEPRECATED("No longer supported.", ios(9.0, 26.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface NEHotspotHelper : NSObject
+ (BOOL)registerWithOptions:(nullable NSDictionary<NSString *,NSObject *> *)options queue:(nonnull dispatch_queue_t)queue handler:(nonnull NEHotspotHelperHandler)handler API_DEPRECATED("No longer supported.", ios(9.0, 26.0)) API_UNAVAILABLE(macos, watchos, tvos);
+ (BOOL)logoff:(nonnull NEHotspotNetwork *)network API_DEPRECATED("No longer supported.", ios(9.0, 26.0)) API_UNAVAILABLE(macos, watchos, tvos);
+ (NSArray * _Nullable)supportedNetworkInterfaces API_DEPRECATED("No longer supported.", ios(9.0, 26.0)) API_UNAVAILABLE(macos, watchos, tvos);
@end

@interface NSMutableURLRequest(NEHotspotHelper)
- (void)bindToHotspotHelperCommand:(nonnull NEHotspotHelperCommand *)command API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(macos, watchos, tvos);
@end

#ifdef __cplusplus
}
#endif
