#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class VNFaceObservation;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0))
@protocol VNFaceObservationAccepting <NSObject>
@property (readwrite, copy, nonatomic, nullable) NSArray<VNFaceObservation *> *inputFaceObservations;
@end

#ifdef __cplusplus
}
#endif
