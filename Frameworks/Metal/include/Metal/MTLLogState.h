#pragma once
#include <os/availability.h>
#import <Metal/MTLDefines.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MTLLogLevel : NSInteger;
typedef enum MTLLogLevel MTLLogLevel;

enum API_AVAILABLE(macos(15.0), ios(18.0)) MTLLogLevel : NSInteger {
    MTLLogLevelUndefined,
    MTLLogLevelDebug,
    MTLLogLevelInfo,
    MTLLogLevelNotice,
    MTLLogLevelError,
    MTLLogLevelFault
};

API_AVAILABLE(ios(18.0), macos(15.0))
@protocol MTLLogState <NSObject>
- (void)addLogHandler:(nonnull void (^)(NSString * _Nullable __strong, NSString * _Nullable __strong, MTLLogLevel, NSString * _Nonnull))block;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(15.0), ios(18.0))
@interface MTLLogStateDescriptor : NSObject <NSCopying>
@property (assign, readwrite) MTLLogLevel level;
@property (assign, readwrite) NSInteger bufferSize;
@end

API_AVAILABLE(macos(15.0), ios(18.0)) __attribute__((visibility("default"))) extern const NSErrorDomain _Nonnull MTLLogStateErrorDomain;
enum __attribute__((enum_extensibility(open))) MTLLogStateError : NSUInteger;
typedef enum MTLLogStateError MTLLogStateError;

enum API_AVAILABLE(macos(15.0), ios(18.0)) MTLLogStateError : NSUInteger {
    MTLLogStateErrorInvalidSize = 1,
    MTLLogStateErrorInvalid = 2
};

#ifdef __cplusplus
}
#endif
