#pragma once
#include <os/availability.h>
#import <CoreSpotlight/CSSearchableItemAttributeSet.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Documents.
API_AVAILABLE(ios(9.0), macos(10.11), visionos(1.0)) API_UNAVAILABLE(tvos, watchos)
@interface CSSearchableItemAttributeSet(CSDocuments)
/// What it is about.
@property (copy, nullable) NSString *subject;
/// The kind of subject.
@property (copy, nullable) NSString *theme;
/// A description to show with the result.
@property (copy, nullable) NSString *contentDescription;
/// What the document is known by.
@property (copy, nullable) NSString *identifier;
/// Who it is for.
@property (copy, nullable) NSArray<NSString *> *audiences;
/// How large the file is, in megabytes.
@property (strong, nullable) NSNumber *fileSize;
/// How many pages it has.
@property (strong, nullable) NSNumber *pageCount;
/// How wide a page is, in points.
@property (strong, nullable) NSNumber *pageWidth;
/// How high a page is, in points.
@property (strong, nullable) NSNumber *pageHeight;
/// How it is encrypted.
@property (strong, nullable) NSString *securityMethod;
/// The program that it was written with.
@property (copy, nullable) NSString *creator;
/// The programs that made the file.
@property (copy, nullable) NSArray<NSString *> *encodingApplications;
/// What kind of document it is.
@property (copy, nullable) NSString *kind;
/// The fonts in it.
@property (copy, nullable) NSArray<NSString *> *fontNames;
@end

#ifdef __cplusplus
}
#endif
