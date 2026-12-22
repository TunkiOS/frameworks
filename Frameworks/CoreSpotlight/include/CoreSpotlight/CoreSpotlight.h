#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The version of this framework as a number.
extern double CoreSpotlightVersionNumber;
/// The version of this framework as text.
extern const unsigned char CoreSpotlightVersionString[];

#define CoreSpotlightAPIVersion 40

#ifdef __cplusplus
}
#endif

#import <CoreSpotlight/CSBase.h>
#import <CoreSpotlight/CSImportExtension.h>
#import <CoreSpotlight/CSIndexExtensionRequestHandler.h>
#import <CoreSpotlight/CSPerson.h>
#import <CoreSpotlight/CSSearchQuery.h>
#import <CoreSpotlight/CSSearchableIndex.h>
#import <CoreSpotlight/CSSearchableIndexDescription.h>
#import <CoreSpotlight/CSSearchableItem.h>
#import <CoreSpotlight/CSSearchableItemAttributeSet.h>
#import <CoreSpotlight/CSSearchableItemAttributeSet_Categories.h>
#import <CoreSpotlight/CSSuggestion.h>
#import <CoreSpotlight/CSUserQuery.h>
