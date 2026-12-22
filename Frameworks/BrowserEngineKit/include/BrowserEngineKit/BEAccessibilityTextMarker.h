#pragma once
#include <os/availability.h>
#import <BrowserEngineKit/BEMacros.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.2), visionos(2.2))
@interface BEAccessibilityTextMarker : NSObject <NSCopying, NSSecureCoding>
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.2), visionos(2.2)) __attribute__((swift_name("BEAccessibilityTextMarker.Range")))
@interface BEAccessibilityTextMarkerRange : NSObject <NSCopying, NSSecureCoding>
@property (nonatomic, strong) BEAccessibilityTextMarker * _Nonnull startMarker;
@property (nonatomic, strong) BEAccessibilityTextMarker * _Nonnull endMarker;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.2), visionos(2.2))
@protocol BEAccessibilityTextMarkerSupport <NSObject>
- (CGRect)accessibilityBoundsForTextMarkerRange:(nonnull BEAccessibilityTextMarkerRange *)range;
- (nullable NSString *)accessibilityContentForTextMarkerRange:(nonnull BEAccessibilityTextMarkerRange *)range;
- (nullable BEAccessibilityTextMarkerRange *)accessibilityTextMarkerRangeForCurrentSelection;
- (nonnull BEAccessibilityTextMarkerRange *)accessibilityTextMarkerRange;
- (nullable BEAccessibilityTextMarker *)accessibilityNextTextMarker:(nonnull BEAccessibilityTextMarker *)marker;
- (nullable BEAccessibilityTextMarker *)accessibilityPreviousTextMarker:(nonnull BEAccessibilityTextMarker *)marker;
- (nullable BEAccessibilityTextMarker *)accessibilityLineEndMarkerForMarker:(nonnull BEAccessibilityTextMarker *)marker;
- (nullable BEAccessibilityTextMarker *)accessibilityLineStartMarkerForMarker:(nonnull BEAccessibilityTextMarker *)marker;
- (nullable BEAccessibilityTextMarker *)accessibilityMarkerForPoint:(CGPoint)point;
- (nullable BEAccessibilityTextMarker *)accessibilityTextMarkerForPosition:(NSInteger)position;
- (nullable BEAccessibilityTextMarkerRange *)accessibilityTextMarkerRangeForRange:(NSRange)range;
- (NSRange)accessibilityRangeForTextMarkerRange:(nonnull BEAccessibilityTextMarkerRange *)range;
@end

#ifdef __cplusplus
}
#endif
