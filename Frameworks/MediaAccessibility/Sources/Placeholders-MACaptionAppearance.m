// Placeholder bodies for what MediaAccessibility declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <MediaAccessibility/MediaAccessibility.h>
#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "MediaAccessibility: %s is not implemented\n", name);
    abort();
}

bool MACaptionAppearanceAddSelectedLanguage(MACaptionAppearanceDomain domain, CFStringRef _Nonnull language) { Stop(__func__); }
CFStringRef _Nonnull MACaptionAppearanceCopyActiveProfileID(void) { Stop(__func__); }
CGColorRef _Nonnull MACaptionAppearanceCopyBackgroundColor(MACaptionAppearanceDomain domain, MACaptionAppearanceBehavior * _Nullable behavior) { Stop(__func__); }
CTFontDescriptorRef _Nonnull MACaptionAppearanceCopyFontDescriptorForStyle(MACaptionAppearanceDomain domain, MACaptionAppearanceBehavior * _Nullable behavior, MACaptionAppearanceFontStyle fontStyle) { Stop(__func__); }
CGColorRef _Nonnull MACaptionAppearanceCopyForegroundColor(MACaptionAppearanceDomain domain, MACaptionAppearanceBehavior * _Nullable behavior) { Stop(__func__); }
CFArrayRef _Nonnull MACaptionAppearanceCopyPreferredCaptioningMediaCharacteristics(MACaptionAppearanceDomain domain) { Stop(__func__); }
CFArrayRef _Nonnull MACaptionAppearanceCopyProfileIDs(void) { Stop(__func__); }
CFStringRef _Nonnull MACaptionAppearanceCopyProfileName(CFStringRef _Nonnull profileID) { Stop(__func__); }
CFArrayRef _Nonnull MACaptionAppearanceCopySelectedLanguages(MACaptionAppearanceDomain domain) { Stop(__func__); }
CGColorRef _Nonnull MACaptionAppearanceCopyWindowColor(MACaptionAppearanceDomain domain, MACaptionAppearanceBehavior * _Nullable behavior) { Stop(__func__); }
void MACaptionAppearanceDidDisplayCaptions(CFArrayRef _Nonnull strings) { Stop(__func__); }
void MACaptionAppearanceExecuteBlockForProfileID(CFStringRef _Nonnull profileID, void (^ _Nonnull aBlock)(void)) { Stop(__func__); }
CGFloat MACaptionAppearanceGetBackgroundOpacity(MACaptionAppearanceDomain domain, MACaptionAppearanceBehavior * _Nullable behavior) { Stop(__func__); }
MACaptionAppearanceDisplayType MACaptionAppearanceGetDisplayType(MACaptionAppearanceDomain domain) { Stop(__func__); }
CGFloat MACaptionAppearanceGetForegroundOpacity(MACaptionAppearanceDomain domain, MACaptionAppearanceBehavior * _Nullable behavior) { Stop(__func__); }
CGFloat MACaptionAppearanceGetRelativeCharacterSize(MACaptionAppearanceDomain domain, MACaptionAppearanceBehavior * _Nullable behavior) { Stop(__func__); }
MACaptionAppearanceTextEdgeStyle MACaptionAppearanceGetTextEdgeStyle(MACaptionAppearanceDomain domain, MACaptionAppearanceBehavior * _Nullable behavior) { Stop(__func__); }
CGFloat MACaptionAppearanceGetWindowOpacity(MACaptionAppearanceDomain domain, MACaptionAppearanceBehavior * _Nullable behavior) { Stop(__func__); }
CGFloat MACaptionAppearanceGetWindowRoundedCornerRadius(MACaptionAppearanceDomain domain, MACaptionAppearanceBehavior * _Nullable behavior) { Stop(__func__); }
bool MACaptionAppearanceIsCustomized(MACaptionAppearanceDomain domain) { Stop(__func__); }
void MACaptionAppearanceSetActiveProfileID(CFStringRef _Nonnull profileID) { Stop(__func__); }
void MACaptionAppearanceSetDisplayType(MACaptionAppearanceDomain domain, MACaptionAppearanceDisplayType displayType) { Stop(__func__); }
