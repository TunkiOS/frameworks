#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class EAAccessory;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.13))
@interface EASession : NSObject {
@private
    EAAccessory *_accessory;
    uint32_t _sessionID;
    NSString *_protocolString;
    NSInputStream *_inputStream;
    NSOutputStream *_outputStream;
    BOOL _openCompleted;
}
- (nullable instancetype)initWithAccessory:(nonnull EAAccessory *)accessory forProtocol:(nonnull NSString *)protocolString API_AVAILABLE(macos(10.13), tvos(10.0));
@property (readonly, nonatomic, nullable) EAAccessory *accessory API_AVAILABLE(macos(10.13), tvos(10.0));
@property (readonly, nonatomic, nullable) NSString *protocolString API_AVAILABLE(macos(10.13), tvos(10.0));
@property (readonly, nonatomic, nullable) NSInputStream *inputStream API_AVAILABLE(macos(10.13), tvos(10.0));
@property (readonly, nonatomic, nullable) NSOutputStream *outputStream API_AVAILABLE(macos(10.13), tvos(10.0));
@end

#ifdef __cplusplus
}
#endif
