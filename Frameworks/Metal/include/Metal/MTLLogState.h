#pragma once
#include <os/availability.h>
#import <Metal/MTLDefines.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MTLLogLevel : NSInteger;
typedef enum MTLLogLevel MTLLogLevel;

/// How important something is.
enum API_AVAILABLE(macos(15.0), ios(18.0)) MTLLogLevel : NSInteger {
    /// Undefined.
    MTLLogLevelUndefined,
    /// Debug.
    MTLLogLevelDebug,
    /// Info.
    MTLLogLevelInfo,
    /// Notice.
    MTLLogLevelNotice,
    /// It failed.
    MTLLogLevelError,
    /// Fault.
    MTLLogLevelFault
};

/// Takes what shaders write down.
API_AVAILABLE(ios(18.0), macos(15.0))
NS_SWIFT_SENDABLE
@protocol MTLLogState <NSObject>
/// Has a block called with what shaders write down.
- (void)addLogHandler:(nonnull void (^)(NSString * _Nullable __strong, NSString * _Nullable __strong, MTLLogLevel, NSString * _Nonnull))block;
@end

/// Describes how much shaders can write down.
__attribute__((visibility("default"))) API_AVAILABLE(macos(15.0), ios(18.0))
@interface MTLLogStateDescriptor : NSObject <NSCopying>
/// The level.
@property (assign, readwrite) MTLLogLevel level;
/// The buffer size.
@property (assign, readwrite) NSInteger bufferSize;
@end

/// The domain of errors: log state error.
API_AVAILABLE(macos(15.0), ios(18.0)) __attribute__((visibility("default"))) extern const NSErrorDomain _Nonnull MTLLogStateErrorDomain;
enum __attribute__((enum_extensibility(open))) MTLLogStateError : NSUInteger;
typedef enum MTLLogStateError MTLLogStateError;

/// What can go wrong with what shaders write down.
enum API_AVAILABLE(macos(15.0), ios(18.0)) MTLLogStateError : NSUInteger {
    /// Invalid size.
    MTLLogStateErrorInvalidSize = 1,
    /// It isn't valid.
    MTLLogStateErrorInvalid = 2
};

#ifdef __cplusplus
}
#endif
