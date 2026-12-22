#pragma once
#include <os/availability.h>
#import <CoreSpotlight/CSSearchableItemAttributeSet.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(9.0), macos(10.11), visionos(1.0)) API_UNAVAILABLE(tvos, watchos)
@interface CSSearchableItemAttributeSet(CSDocuments)
@property (copy, nullable) NSString *subject;
@property (copy, nullable) NSString *theme;
@property (copy, nullable) NSString *contentDescription;
@property (copy, nullable) NSString *identifier;
@property (copy, nullable) NSArray<NSString *> *audiences;
@property (strong, nullable) NSNumber *fileSize;
@property (strong, nullable) NSNumber *pageCount;
@property (strong, nullable) NSNumber *pageWidth;
@property (strong, nullable) NSNumber *pageHeight;
@property (strong, nullable) NSString *securityMethod;
@property (copy, nullable) NSString *creator;
@property (copy, nullable) NSArray<NSString *> *encodingApplications;
@property (copy, nullable) NSString *kind;
@property (copy, nullable) NSArray<NSString *> *fontNames;
@end

#ifdef __cplusplus
}
#endif
