#pragma once
#include <os/availability.h>
#ifdef __OBJC__

@class NEEvaluateConnectionRule;
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) NEOnDemandRuleAction : NSInteger;
typedef enum NEOnDemandRuleAction NEOnDemandRuleAction;

enum API_AVAILABLE(macos(10.11), ios(8.0), tvos(17.0)) API_UNAVAILABLE(watchos) NEOnDemandRuleAction : NSInteger {
    NEOnDemandRuleActionConnect = 1,
    NEOnDemandRuleActionDisconnect = 2,
    NEOnDemandRuleActionEvaluateConnection = 3,
    NEOnDemandRuleActionIgnore = 4
};
#else
typedef NSInteger NEOnDemandRuleAction;

enum API_AVAILABLE(macos(10.11), ios(8.0), tvos(17.0)) API_UNAVAILABLE(watchos) {
    NEOnDemandRuleActionConnect = 1,
    NEOnDemandRuleActionDisconnect = 2,
    NEOnDemandRuleActionEvaluateConnection = 3,
    NEOnDemandRuleActionIgnore = 4
};
#endif
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) NEOnDemandRuleInterfaceType : NSInteger;
typedef enum NEOnDemandRuleInterfaceType NEOnDemandRuleInterfaceType;

enum API_AVAILABLE(macos(10.11), ios(8.0), tvos(17.0)) API_UNAVAILABLE(watchos) NEOnDemandRuleInterfaceType : NSInteger {
    NEOnDemandRuleInterfaceTypeAny API_AVAILABLE(macos(10.11), ios(9.0), tvos(17.0)) API_UNAVAILABLE(watchos) = 0,
    NEOnDemandRuleInterfaceTypeEthernet API_AVAILABLE(macos(10.11), tvos(17.0)) API_UNAVAILABLE(ios, watchos) = 1,
    NEOnDemandRuleInterfaceTypeWiFi API_AVAILABLE(macos(10.11), ios(8.0), tvos(17.0)) API_UNAVAILABLE(watchos) = 2,
    NEOnDemandRuleInterfaceTypeCellular API_AVAILABLE(ios(8.0)) API_UNAVAILABLE(macos, watchos, tvos) = 3
};
#else
typedef NSInteger NEOnDemandRuleInterfaceType;

enum API_AVAILABLE(macos(10.11), ios(8.0), tvos(17.0)) API_UNAVAILABLE(watchos) {
    NEOnDemandRuleInterfaceTypeAny API_AVAILABLE(macos(10.11), ios(9.0), tvos(17.0)) API_UNAVAILABLE(watchos) = 0,
    NEOnDemandRuleInterfaceTypeEthernet API_AVAILABLE(macos(10.11), tvos(17.0)) API_UNAVAILABLE(ios, watchos) = 1,
    NEOnDemandRuleInterfaceTypeWiFi API_AVAILABLE(macos(10.11), ios(8.0), tvos(17.0)) API_UNAVAILABLE(watchos) = 2,
    NEOnDemandRuleInterfaceTypeCellular API_AVAILABLE(ios(8.0)) API_UNAVAILABLE(macos, watchos, tvos) = 3
};
#endif
#ifdef __OBJC__

API_AVAILABLE(macos(10.11), ios(8.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface NEOnDemandRule : NSObject <NSSecureCoding, NSCopying>
@property (readonly) NEOnDemandRuleAction action API_AVAILABLE(ios(8.0), macos(10.11), tvos(17.0)) API_UNAVAILABLE(watchos);
@property (copy, nullable) NSArray<NSString *> *DNSSearchDomainMatch API_AVAILABLE(ios(8.0), macos(10.11), tvos(17.0)) API_UNAVAILABLE(watchos);
@property (copy, nullable) NSArray<NSString *> *DNSServerAddressMatch API_AVAILABLE(ios(8.0), macos(10.11), tvos(17.0)) API_UNAVAILABLE(watchos);
@property NEOnDemandRuleInterfaceType interfaceTypeMatch API_AVAILABLE(ios(8.0), macos(10.11), tvos(17.0)) API_UNAVAILABLE(watchos);
@property (copy, nullable) NSArray<NSString *> *SSIDMatch API_AVAILABLE(ios(8.0), macos(10.11), tvos(17.0)) API_UNAVAILABLE(watchos);
@property (copy, nullable) NSURL *probeURL API_AVAILABLE(ios(8.0), macos(10.11), tvos(17.0)) API_UNAVAILABLE(watchos);
@end

API_AVAILABLE(macos(10.11), ios(8.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface NEOnDemandRuleConnect : NEOnDemandRule
@end

API_AVAILABLE(macos(10.11), ios(8.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface NEOnDemandRuleDisconnect : NEOnDemandRule
@end

API_AVAILABLE(macos(10.11), ios(8.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface NEOnDemandRuleIgnore : NEOnDemandRule
@end

API_AVAILABLE(macos(10.11), ios(8.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface NEOnDemandRuleEvaluateConnection : NEOnDemandRule
@property (copy, nullable) NSArray<NEEvaluateConnectionRule *> *connectionRules API_AVAILABLE(ios(8.0), macos(10.11), tvos(17.0)) API_UNAVAILABLE(watchos);
@end

enum __attribute__((enum_extensibility(open))) NEEvaluateConnectionRuleAction : NSInteger;
typedef enum NEEvaluateConnectionRuleAction NEEvaluateConnectionRuleAction;

enum API_AVAILABLE(macos(10.11), ios(8.0), tvos(17.0)) API_UNAVAILABLE(watchos) NEEvaluateConnectionRuleAction : NSInteger {
    NEEvaluateConnectionRuleActionConnectIfNeeded = 1,
    NEEvaluateConnectionRuleActionNeverConnect = 2
};
#else

enum API_AVAILABLE(macos(10.11), ios(8.0), tvos(17.0)) API_UNAVAILABLE(watchos) {
    NEEvaluateConnectionRuleActionConnectIfNeeded = 1,
    NEEvaluateConnectionRuleActionNeverConnect = 2
};
#endif
#ifdef __OBJC__

API_AVAILABLE(macos(10.11), ios(8.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface NEEvaluateConnectionRule : NSObject <NSSecureCoding, NSCopying>
- (nonnull instancetype)initWithMatchDomains:(nonnull NSArray<NSString *> *)domains andAction:(NEEvaluateConnectionRuleAction)action API_AVAILABLE(macos(10.11), ios(8.0), tvos(17.0)) API_UNAVAILABLE(watchos);
@property (readonly) NEEvaluateConnectionRuleAction action API_AVAILABLE(ios(8.0), macos(10.11), tvos(17.0)) API_UNAVAILABLE(watchos);
@property (readonly) NSArray<NSString *> *matchDomains API_AVAILABLE(ios(8.0), macos(10.11), tvos(17.0)) API_UNAVAILABLE(watchos);
@property (copy, nullable) NSArray<NSString *> *useDNSServers API_AVAILABLE(ios(8.0), macos(10.11), tvos(17.0)) API_UNAVAILABLE(watchos);
@property (copy, nullable) NSURL *probeURL API_AVAILABLE(ios(8.0), macos(10.11), tvos(17.0)) API_UNAVAILABLE(watchos);
@end

#endif

#ifdef __cplusplus
}
#endif
