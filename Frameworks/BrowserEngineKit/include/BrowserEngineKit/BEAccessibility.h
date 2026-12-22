#pragma once
#include <os/availability.h>
#import <BrowserEngineKit/BEMacros.h>
#import <CoreVideo/CoreVideo.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) BEAccessibilityPressedState : NSInteger;
typedef enum BEAccessibilityPressedState BEAccessibilityPressedState;

enum API_AVAILABLE(ios(18.0), visionos(2.0)) API_UNAVAILABLE(watchos) BEAccessibilityPressedState : NSInteger {
    BEAccessibilityPressedStateUndefined = 0,
    BEAccessibilityPressedStateFalse,
    BEAccessibilityPressedStateTrue,
    BEAccessibilityPressedStateMixed
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) BEAccessibilityContainerType : NSUInteger;
typedef enum BEAccessibilityContainerType BEAccessibilityContainerType;

enum API_AVAILABLE(ios(18.0), visionos(2.0)) API_UNAVAILABLE(watchos) BEAccessibilityContainerType : NSUInteger {
    BEAccessibilityContainerTypeNone = 0,
    BEAccessibilityContainerTypeLandmark = 1 << 0,
    BEAccessibilityContainerTypeTable = 1 << 1,
    BEAccessibilityContainerTypeList = 1 << 2,
    BEAccessibilityContainerTypeFieldset = 1 << 3,
    BEAccessibilityContainerTypeDialog = 1 << 4,
    BEAccessibilityContainerTypeTree = 1 << 5,
    BEAccessibilityContainerTypeFrame = 1 << 6,
    BEAccessibilityContainerTypeArticle = 1 << 7,
    BEAccessibilityContainerTypeSemanticGroup = 1 << 8,
    BEAccessibilityContainerTypeScrollArea = 1 << 9,
    BEAccessibilityContainerTypeAlert = 1 << 10,
    BEAccessibilityContainerTypeDescriptionList = 1 << 11
};
enum __attribute__((enum_extensibility(open))) BEAccessibilityOrientation : NSInteger;
typedef enum BEAccessibilityOrientation BEAccessibilityOrientation;

enum API_AVAILABLE(ios(27), visionos(27)) BEAccessibilityOrientation : NSInteger {
    BEAccessibilityOrientationUnknown = 0,
    BEAccessibilityOrientationVertical,
    BEAccessibilityOrientationHorizontal
};

@interface NSObject(BEAccessibility)
@property (nonatomic, strong, nullable) NSString *browserAccessibilityCurrentStatus API_AVAILABLE(ios(18.0), visionos(2.0)) API_UNAVAILABLE(watchos);
@property (nonatomic, strong, nullable) NSString *browserAccessibilitySortDirection API_AVAILABLE(ios(18.0), visionos(2.0)) API_UNAVAILABLE(watchos);
@property (nonatomic, strong, nullable) NSString *browserAccessibilityRoleDescription API_AVAILABLE(ios(18.0), visionos(2.0)) API_UNAVAILABLE(watchos);
@property (assign, nonatomic) BOOL browserAccessibilityIsRequired API_AVAILABLE(ios(18.0), visionos(2.0)) API_UNAVAILABLE(watchos);
@property (assign, nonatomic) BEAccessibilityPressedState browserAccessibilityPressedState API_AVAILABLE(ios(18.0), visionos(2.0)) API_UNAVAILABLE(watchos);
@property (assign, nonatomic) BOOL browserAccessibilityHasDOMFocus API_AVAILABLE(ios(18.0), visionos(2.0)) API_UNAVAILABLE(watchos);
@property (assign, nonatomic) BEAccessibilityContainerType browserAccessibilityContainerType API_AVAILABLE(ios(18.0), visionos(2.0)) API_UNAVAILABLE(watchos);
- (NSRange)browserAccessibilitySelectedTextRange API_AVAILABLE(ios(18.0), visionos(2.0)) API_UNAVAILABLE(watchos);
- (void)browserAccessibilitySetSelectedTextRange:(NSRange)range API_AVAILABLE(ios(18.0), visionos(2.0)) API_UNAVAILABLE(watchos);
- (nonnull NSString *)browserAccessibilityValueInRange:(NSRange)range API_AVAILABLE(ios(18.0), visionos(2.0)) API_UNAVAILABLE(watchos);
- (nonnull NSAttributedString *)browserAccessibilityAttributedValueInRange:(NSRange)range API_AVAILABLE(ios(18.0), visionos(2.0)) API_UNAVAILABLE(watchos);
- (void)browserAccessibilityInsertTextAtCursor:(nonnull NSString *)text __attribute__((swift_name("browserAccessibilityInsertTextAtCursor(text:)"))) API_AVAILABLE(ios(18.0), visionos(2.0)) API_UNAVAILABLE(watchos);
- (void)browserAccessibilityDeleteTextAtCursor:(NSInteger)numberOfCharacters __attribute__((swift_name("browserAccessibilityDeleteTextAtCursor(numberOfCharacters:)"))) API_AVAILABLE(ios(18.0), visionos(2.0)) API_UNAVAILABLE(watchos);
- (NSInteger)accessibilityLineEndPositionFromCurrentSelection API_AVAILABLE(ios(18.2), visionos(2.2));
- (NSInteger)accessibilityLineStartPositionFromCurrentSelection API_AVAILABLE(ios(18.2), visionos(2.2));
- (NSRange)accessibilityLineRangeForPosition:(NSInteger)position API_AVAILABLE(ios(18.2), visionos(2.2));
@property (nonatomic, strong, nullable) NSString *browserAccessibilityKeyboardShortcuts API_AVAILABLE(ios(27.0), visionos(27.0));
@property (nonatomic, strong) NSArray<NSObject *> * _Nonnull browserAccessibilityDetailsElements API_AVAILABLE(ios(27.0), visionos(27.0));
@property (assign, nonatomic) BEAccessibilityOrientation browserAccessibilityOrientation API_AVAILABLE(ios(27.0), visionos(27.0));
- (nullable NSValue *)browserAccessibilityImageDataSize __attribute__((swift_private)) API_AVAILABLE(ios(27), visionos(27));
- (nullable CVPixelBufferRef)browserAccessibilityImageData:(nonnull NSDictionary *)attributes __attribute__((cf_returns_retained)) API_AVAILABLE(ios(27), visionos(27));
@end

#ifdef __cplusplus
}
#endif
