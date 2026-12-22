#pragma once
#include <os/availability.h>
#import <Vision/VNRequest.h>
#import <Vision/VNObservation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) VNRequestTextRecognitionLevel : NSInteger;
typedef enum VNRequestTextRecognitionLevel VNRequestTextRecognitionLevel;

enum VNRequestTextRecognitionLevel : NSInteger {
    VNRequestTextRecognitionLevelAccurate = 0,
    VNRequestTextRecognitionLevelFast
};

API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0))
@interface VNRecognizeTextRequest : VNImageBasedRequest <VNRequestProgressProviding>
+ (nullable NSArray<NSString *> *)supportedRecognitionLanguagesForTextRecognitionLevel:(VNRequestTextRecognitionLevel)recognitionLevel revision:(NSUInteger)requestRevision error:(NSError * _Nullable * _Nullable)error API_DEPRECATED("No longer supported.", macos(10.15, 12.0), ios(13.0, 15.0), tvos(13.0, 15.0));
- (nullable NSArray<NSString *> *)supportedRecognitionLanguagesAndReturnError:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));
@property (readwrite, copy, nonatomic) NSArray<NSString *> * _Nonnull recognitionLanguages;
@property (readwrite, copy, nonatomic) NSArray<NSString *> * _Nonnull customWords;
@property (assign, readwrite, nonatomic) VNRequestTextRecognitionLevel recognitionLevel;
@property (assign, readwrite, nonatomic) BOOL usesLanguageCorrection;
@property (assign, readwrite, nonatomic) BOOL automaticallyDetectsLanguage API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0));
@property (assign, readwrite, nonatomic) float minimumTextHeight;
@property (readonly, copy, nullable) NSArray<VNRecognizedTextObservation *> *results;
@end

API_DEPRECATED("No longer supported.", macos(10.15, 15.0), ios(13.0, 18.0), tvos(13.0, 18.0)) static const NSUInteger VNRecognizeTextRequestRevision1 = 1;
API_DEPRECATED("No longer supported.", macos(11.0, 15.0), ios(14.0, 18.0), tvos(14.0, 18.0)) static const NSUInteger VNRecognizeTextRequestRevision2 = 2;
API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) static const NSUInteger VNRecognizeTextRequestRevision3 = 3;

#ifdef __cplusplus
}
#endif
