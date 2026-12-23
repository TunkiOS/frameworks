// What the person has set, which is nothing here: every setting has the value it has on a new system.
#import <Accessibility/Accessibility.h>

BOOL AXAnimatedImagesEnabled(void) { return YES; }
BOOL AXApplicationAccessibilityEnabled(void) { return NO; }
BOOL AXAssistiveAccessEnabled(void) { return NO; }
BOOL AXPrefersActionSliderAlternative(void) { return NO; }
BOOL AXPrefersHorizontalTextLayout(void) { return NO; }
BOOL AXPrefersNonBlinkingTextInsertionIndicator(void) { return NO; }
BOOL AXReduceHighlightingEffectsEnabled(void) { return NO; }
BOOL AXShowBordersEnabled(void) { return NO; }

Boolean AXOpenSettingsFeatureIsSupported(AXSettingsFeature feature) { return false; }

void AXOpenSettingsFeature(AXSettingsFeature feature, void (^completionHandler)(NSError *)) {
    if (!completionHandler) return;
    NSError *error = [NSError errorWithDomain:NSCocoaErrorDomain code:NSFeatureUnsupportedError userInfo:nil];
    dispatch_async(dispatch_get_main_queue(), ^{ completionHandler(error); });
}

// No assistive technology asks a program for anything, so there never is a request.
@implementation AXRequest {
    NSString *_technologyName;
}
+ (AXRequest *)currentRequest { return nil; }
- (AXTechnology)technology { return _technologyName; }
- (id)copyWithZone:(NSZone *)zone { return self; }
+ (BOOL)supportsSecureCoding { return YES; }
- (void)encodeWithCoder:(NSCoder *)coder { [coder encodeObject:_technologyName forKey:@"technology"]; }
- (instancetype)initWithCoder:(NSCoder *)coder {
    self = [super init];
    _technologyName = [[coder decodeObjectOfClass:NSString.class forKey:@"technology"] copy];
    return _technologyName ? self : nil;
}
@end
