#pragma once
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@class CTCarrier, CTCall;
/// Receives changes to the data service.
@protocol CTTelephonyNetworkInfoDelegate <NSObject>
- (void)dataServiceIdentifierDidChange:(NSString *)identifier;
@end
/// Describes the currently available cellular networks.
@interface CTTelephonyNetworkInfo : NSObject
@property (readonly, nullable) CTCarrier *subscriberCellularProvider;
@property (readonly, nullable) NSDictionary<NSString *, CTCarrier *> *serviceSubscriberCellularProviders;
@property (readonly, nullable) NSString *currentRadioAccessTechnology;
@property (readonly, nullable) NSDictionary<NSString *, NSString *> *serviceCurrentRadioAccessTechnology;
@property (readonly, nullable) NSString *dataServiceIdentifier;
@property (nullable, weak) id<CTTelephonyNetworkInfoDelegate> delegate;
@property (nullable, copy) void (^subscriberCellularProviderDidUpdateNotifier)(CTCarrier *);
@property (nullable, copy) void (^serviceSubscriberCellularProvidersDidUpdateNotifier)(NSString *);
@end
/// A cellular network operator.
@interface CTCarrier : NSObject
@end
/// A cellular voice call.
@interface CTCall : NSObject
@end
/// Reports changes in active calls.
@interface CTCallCenter : NSObject
@property (readonly, nullable) NSSet<CTCall *> *currentCalls;
@property (nullable, copy) void (^callEventHandler)(CTCall *);
@end
FOUNDATION_EXPORT NSString * const CTRadioAccessTechnologyDidChangeNotification;
FOUNDATION_EXPORT NSString * const CTServiceRadioAccessTechnologyDidChangeNotification;
FOUNDATION_EXPORT NSString * const CTRadioAccessTechnologyGPRS;
FOUNDATION_EXPORT NSString * const CTRadioAccessTechnologyEdge;
FOUNDATION_EXPORT NSString * const CTRadioAccessTechnologyWCDMA;
FOUNDATION_EXPORT NSString * const CTRadioAccessTechnologyHSDPA;
FOUNDATION_EXPORT NSString * const CTRadioAccessTechnologyHSUPA;
FOUNDATION_EXPORT NSString * const CTRadioAccessTechnologyCDMA1x;
FOUNDATION_EXPORT NSString * const CTRadioAccessTechnologyCDMAEVDORev0;
FOUNDATION_EXPORT NSString * const CTRadioAccessTechnologyCDMAEVDORevA;
FOUNDATION_EXPORT NSString * const CTRadioAccessTechnologyCDMAEVDORevB;
FOUNDATION_EXPORT NSString * const CTRadioAccessTechnologyeHRPD;
FOUNDATION_EXPORT NSString * const CTRadioAccessTechnologyLTE;
FOUNDATION_EXPORT NSString * const CTRadioAccessTechnologyNRNSA;
FOUNDATION_EXPORT NSString * const CTRadioAccessTechnologyNR;

NS_ASSUME_NONNULL_END

#import "CTCall.h"
#import "CTCallCenter.h"
#import "CTCarrier.h"
#import "CTTelephonyNetworkInfo.h"
