#pragma once
#include <os/availability.h>
#import <AutomaticAssessmentConfiguration/AEVisibility.h>
#import <Foundation/Foundation.h>

@class AEAssessmentConfiguration;
@protocol AEAssessmentSessionDelegate;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(13.4), macos(10.15.4), macCatalyst(14.0)) API_UNAVAILABLE(visionos)
@interface AEAssessmentSession : NSObject
@property (readonly, assign, class) BOOL supportsMultipleParticipants API_AVAILABLE(ios(17.5), macCatalyst(17.5), macos(14.5));
@property (readonly, assign, class) BOOL supportsConfigurationUpdates API_AVAILABLE(ios(17.5), macCatalyst(17.5), macos(14.5));
@property (nonatomic, weak, nullable) id<AEAssessmentSessionDelegate> delegate;
@property (readonly, copy, nonatomic) AEAssessmentConfiguration * _Nonnull configuration API_AVAILABLE(ios(15.0), macCatalyst(15.0), macos(12.0));
@property (readonly, getter=isActive, assign, nonatomic) BOOL active;
- (nonnull instancetype)initWithConfiguration:(nonnull AEAssessmentConfiguration *)configuration;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (void)begin;
- (void)end;
- (void)updateToConfiguration:(nonnull AEAssessmentConfiguration *)configuration API_AVAILABLE(ios(17.5), macCatalyst(15.0), macos(12.0));
@end

#ifdef __cplusplus
}
#endif
