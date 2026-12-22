#pragma once
#include <os/availability.h>
#import <AVFoundation/AVFoundation.h>
#import <Foundation/Foundation.h>
#import <Speech/SFSpeechRecognitionTaskHint.h>

@class SFSpeechRecognitionRequest;
@class SFSpeechRecognitionResult;
@class SFSpeechRecognitionTask;
@protocol SFSpeechRecognizerDelegate;
@protocol SFSpeechRecognitionTaskDelegate;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) SFSpeechRecognizerAuthorizationStatus : NSInteger;
typedef enum SFSpeechRecognizerAuthorizationStatus SFSpeechRecognizerAuthorizationStatus;

enum API_AVAILABLE(ios(10.0), macos(10.15)) API_UNAVAILABLE(tvos) SFSpeechRecognizerAuthorizationStatus : NSInteger {
    SFSpeechRecognizerAuthorizationStatusNotDetermined,
    SFSpeechRecognizerAuthorizationStatusDenied,
    SFSpeechRecognizerAuthorizationStatusRestricted,
    SFSpeechRecognizerAuthorizationStatusAuthorized
};

API_AVAILABLE(ios(10.0), macos(10.15)) API_UNAVAILABLE(tvos)
@interface SFSpeechRecognizer : NSObject
+ (nonnull NSSet<NSLocale *> *)supportedLocales;
+ (SFSpeechRecognizerAuthorizationStatus)authorizationStatus;
+ (void)requestAuthorization:(nonnull void (^)(SFSpeechRecognizerAuthorizationStatus))handler;
- (nullable instancetype)init;
- (nullable instancetype)initWithLocale:(nonnull NSLocale *)locale __attribute__((objc_designated_initializer));
@property (readonly, getter=isAvailable, nonatomic) BOOL available;
@property (readonly, copy, nonatomic) NSLocale * _Nonnull locale;
@property (nonatomic) BOOL supportsOnDeviceRecognition API_AVAILABLE(ios(13.0));
@property (nonatomic, weak) id<SFSpeechRecognizerDelegate> _Nullable delegate;
@property (nonatomic) SFSpeechRecognitionTaskHint defaultTaskHint;
- (nonnull SFSpeechRecognitionTask *)recognitionTaskWithRequest:(nonnull SFSpeechRecognitionRequest *)request resultHandler:(nonnull void (^)(SFSpeechRecognitionResult * _Nullable __strong, NSError * _Nullable))resultHandler;
- (nonnull SFSpeechRecognitionTask *)recognitionTaskWithRequest:(nonnull SFSpeechRecognitionRequest *)request delegate:(nonnull id<SFSpeechRecognitionTaskDelegate>)delegate;
@property (nonatomic, strong) NSOperationQueue * _Nonnull queue;
@end

API_AVAILABLE(ios(10.0), macos(10.15)) API_UNAVAILABLE(tvos)
@protocol SFSpeechRecognizerDelegate <NSObject>
@optional
- (void)speechRecognizer:(nonnull SFSpeechRecognizer *)speechRecognizer availabilityDidChange:(BOOL)available;
@end

#ifdef __cplusplus
}
#endif
