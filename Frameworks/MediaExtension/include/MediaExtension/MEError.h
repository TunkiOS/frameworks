#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreMedia/CMBase.h>

#ifdef __cplusplus
extern "C" {
#endif

extern const NSErrorDomain MediaExtensionErrorDomain API_AVAILABLE(macos(14.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
enum MEError : NSInteger;
typedef enum MEError MEError;

enum __attribute__((ns_error_domain(MediaExtensionErrorDomain))) API_AVAILABLE(macos(14.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos) MEError : NSInteger {
    MEErrorUnsupportedFeature = -19320,
    MEErrorAllocationFailure = -19321,
    MEErrorInvalidParameter = -19322,
    MEErrorParsingFailure = -19323,
    MEErrorInternalFailure = -19324,
    MEErrorPropertyNotSupported = -19325,
    MEErrorNoSuchEdit = -19326,
    MEErrorNoSamples = -19327,
    MEErrorLocationNotAvailable = -19328,
    MEErrorEndOfStream = -19329,
    MEErrorPermissionDenied = -19330,
    MEErrorReferenceMissing = -19331
};

#ifdef __cplusplus
}
#endif
