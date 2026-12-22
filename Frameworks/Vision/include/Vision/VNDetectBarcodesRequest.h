#pragma once
#include <os/availability.h>
#import <Vision/VNRequest.h>
#import <Vision/VNObservation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0))
@interface VNDetectBarcodesRequest : VNImageBasedRequest
@property (readonly, copy, nonatomic, class) NSArray<VNBarcodeSymbology> * _Nonnull supportedSymbologies API_DEPRECATED("No longer supported.", ios(11.0, 15.0), macos(10.13, 12.0), tvos(11.0, 15.0));
- (nullable NSArray<VNBarcodeSymbology> *)supportedSymbologiesAndReturnError:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));
@property (readwrite, copy, nonatomic) NSArray<VNBarcodeSymbology> * _Nonnull symbologies;
@property (readwrite, nonatomic) BOOL coalesceCompositeSymbologies API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0));
@property (readonly, copy, nullable) NSArray<VNBarcodeObservation *> *results;
@end

API_DEPRECATED("No longer supported.", macos(10.14, 14.0), ios(12.0, 17.0), tvos(12.0, 17.0)) static const NSUInteger VNDetectBarcodesRequestRevision1 = 1;
API_DEPRECATED("No longer supported.", macos(12.0, 15.0), ios(15.0, 18.0), tvos(15.0, 18.0)) static const NSUInteger VNDetectBarcodesRequestRevision2 = 2;
API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) static const NSUInteger VNDetectBarcodesRequestRevision3 = 3;
API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(27.0)) static const NSUInteger VNDetectBarcodesRequestRevision4 = 4;

#ifdef __cplusplus
}
#endif
