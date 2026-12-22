#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class EAAccessoryInternal;
@protocol EAAccessoryDelegate;

#ifdef __cplusplus
extern "C" {
#endif

enum {
    EAConnectionIDNone = 0
};

API_AVAILABLE(macos(10.13))
@interface EAAccessory : NSObject {
@private
    EAAccessoryInternal *_internal;
}
@property (readonly, getter=isConnected, nonatomic) BOOL connected API_AVAILABLE(macos(10.13), tvos(10.0));
@property (readonly, nonatomic) NSUInteger connectionID API_AVAILABLE(macos(10.13), tvos(10.0));
@property (readonly, nonatomic) NSString *manufacturer API_AVAILABLE(macos(10.13), tvos(10.0));
@property (readonly, nonatomic) NSString *name API_AVAILABLE(macos(10.13), tvos(10.0));
@property (readonly, nonatomic) NSString *modelNumber API_AVAILABLE(macos(10.13), tvos(10.0));
@property (readonly, nonatomic) NSString *serialNumber API_AVAILABLE(macos(10.13), tvos(10.0));
@property (readonly, nonatomic) NSString *firmwareRevision API_AVAILABLE(macos(10.13), tvos(10.0));
@property (readonly, nonatomic) NSString *hardwareRevision API_AVAILABLE(macos(10.13), tvos(10.0));
@property (readonly, nonatomic) NSString * _Nonnull dockType API_DEPRECATED("No longer supported.", ios(9.3, 13.0), macos(10.13, 10.14), tvos(9.2, 13.0));
@property (readonly, nonatomic) NSArray<NSString *> *protocolStrings API_AVAILABLE(macos(10.13), tvos(10.0));
@property (assign, nonatomic, nullable) id<EAAccessoryDelegate> delegate API_AVAILABLE(macos(10.13), tvos(10.0));
@end

@protocol EAAccessoryDelegate <NSObject>
@optional
- (void)accessoryDidDisconnect:(nonnull EAAccessory *)accessory API_AVAILABLE(macos(10.13), tvos(10.0));
@end

#ifdef __cplusplus
}
#endif
