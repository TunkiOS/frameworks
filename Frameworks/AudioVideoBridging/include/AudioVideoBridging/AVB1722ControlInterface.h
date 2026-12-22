#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <IOKit/IOKitLib.h>

@class AVBInterface;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.8)) API_UNAVAILABLE(ios, tvos)
@interface AVB1722ControlInterface : NSObject
@property (readonly, copy) NSString * _Nonnull interfaceName;
@property (readonly, weak, nullable) AVBInterface *interface;
- (nonnull instancetype)init __attribute__((unavailable));
- (nullable instancetype)initWithInterfaceName:(nonnull NSString *)anInterfaceName API_AVAILABLE(macos(10.9)) API_UNAVAILABLE(ios, tvos);
- (nullable instancetype)initWithInterface:(nonnull AVBInterface *)anInterface API_AVAILABLE(macos(10.11)) API_UNAVAILABLE(ios, tvos);
@end

#ifdef __cplusplus
}
#endif
