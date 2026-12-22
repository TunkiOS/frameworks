// Placeholder bodies for what BrowserEngineKit declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <BrowserEngineKit/BrowserEngineKit.h>
#import <BrowserEngineKit/BEAccessibility.h>
#import <BrowserEngineKit/BEAccessibilityConstants.h>
#import <BrowserEngineKit/BEAccessibilityRemoteElement.h>
#import <BrowserEngineKit/BEAccessibilityTextMarker.h>
#import <BrowserEngineKit/BEAutoFillTextSuggestion.h>
#import <BrowserEngineKit/BECapability.h>
#import <BrowserEngineKit/BEContextMenuConfiguration.h>
#import <BrowserEngineKit/BEDownloads.h>
#import <BrowserEngineKit/BEDragInteraction.h>
#import <BrowserEngineKit/BEExtensionProcess.h>
#import <BrowserEngineKit/BEKeyEntry.h>
#import <BrowserEngineKit/BEKeyEntryContext.h>
#import <BrowserEngineKit/BELayerHierarchy.h>
#import <BrowserEngineKit/BELayerHierarchyHandle.h>
#import <BrowserEngineKit/BELayerHierarchyHostingTransactionCoordinator.h>
#import <BrowserEngineKit/BELayerHierarchyHostingView.h>
#import <BrowserEngineKit/BEMacros.h>
#import <BrowserEngineKit/BEMemory.h>
#import <BrowserEngineKit/BENetworkingProcess.h>
#import <BrowserEngineKit/BERenderingProcess.h>
#import <BrowserEngineKit/BEScrollView.h>
#import <BrowserEngineKit/BETextAlternatives.h>
#import <BrowserEngineKit/BETextDocumentContext.h>
#import <BrowserEngineKit/BETextDocumentRequest.h>
#import <BrowserEngineKit/BETextInput.h>
#import <BrowserEngineKit/BETextInputDelegate.h>
#import <BrowserEngineKit/BETextInteraction.h>
#import <BrowserEngineKit/BETextInteractionDelegate.h>
#import <BrowserEngineKit/BETextSelectionTypes.h>
#import <BrowserEngineKit/BETextSuggestion.h>
#import <BrowserEngineKit/BEWebAppManifest.h>
#import <BrowserEngineKit/BEWebContentFilter.h>
#import <BrowserEngineKit/BEWebContentProcess.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"BrowserEngineCore\"");
__asm__(".linker_option \"-framework\", \"CoreVideo\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "BrowserEngineKit: %s is not implemented\n", name);
    abort();
}


@implementation BEAccessibilityTextMarker
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation BEAccessibilityTextMarkerRange
- (BEAccessibilityTextMarker *)startMarker { Stop(__func__); }
- (void)setStartMarker:(BEAccessibilityTextMarker *)value { Stop(__func__); }
- (BEAccessibilityTextMarker *)endMarker { Stop(__func__); }
- (void)setEndMarker:(BEAccessibilityTextMarker *)value { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation BENetworkingProcess
+ (void)networkProcessWithInterruptionHandler:(nonnull void (^)(void))interruptionHandler completion:(nonnull void (^)(BENetworkingProcess * _Nullable __strong, NSError * _Nullable))completion { Stop(__func__); }
+ (void)networkProcessWithBundleID:(nonnull NSString *)bundleID interruptionHandler:(nonnull void (^)(void))interruptionHandler completion:(nonnull void (^)(BENetworkingProcess * _Nullable __strong, NSError * _Nullable))completion { Stop(__func__); }
- (void)invalidate { Stop(__func__); }
- (nullable xpc_connection_t)makeLibXPCConnectionError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable id<BEProcessCapabilityGrant>)grantCapability:(nonnull BEProcessCapability *)capability error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
@end

@implementation BEProcessCapability
+ (nonnull instancetype)background { Stop(__func__); }
+ (nonnull instancetype)foreground { Stop(__func__); }
+ (nonnull instancetype)suspended { Stop(__func__); }
- (nonnull id<BEProcessCapabilityGrant>)requestWithError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
@end

@implementation BERenderingProcess
+ (void)renderingProcessWithInterruptionHandler:(nonnull void (^)(void))interruptionHandler completion:(nonnull void (^)(BERenderingProcess * _Nullable __strong, NSError * _Nullable))completion { Stop(__func__); }
+ (void)renderingProcessWithBundleID:(nonnull NSString *)bundleID interruptionHandler:(nonnull void (^)(void))interruptionHandler completion:(nonnull void (^)(BERenderingProcess * _Nullable __strong, NSError * _Nullable))completion { Stop(__func__); }
- (void)invalidate { Stop(__func__); }
- (nullable xpc_connection_t)makeLibXPCConnectionError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable id<BEProcessCapabilityGrant>)grantCapability:(nonnull BEProcessCapability *)capability error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
@end

@implementation BETextAlternatives
- (NSString *)primaryString { Stop(__func__); }
- (NSArray<NSString *> *)alternativeStrings { Stop(__func__); }
@end

@implementation BETextSuggestion
- (nonnull instancetype)initWithInputText:(nonnull NSString *)inputText { Stop(__func__); }
- (NSString *)inputText { Stop(__func__); }
@end

@implementation BEWebAppManifest
- (nullable BEWebAppManifest *)initWithJSONData:(nonnull NSData *)jsonData manifestURL:(nonnull NSURL *)manifestURL { Stop(__func__); }
- (NSData *)jsonData { Stop(__func__); }
- (NSURL *)manifestURL { Stop(__func__); }
@end

@implementation BEWebContentProcess
+ (void)webContentProcessWithInterruptionHandler:(nonnull void (^)(void))interruptionHandler completion:(nonnull void (^)(BEWebContentProcess * _Nullable __strong, NSError * _Nullable))completion { Stop(__func__); }
+ (void)webContentProcessWithBundleID:(nonnull NSString *)bundleID interruptionHandler:(nonnull void (^)(void))interruptionHandler completion:(nonnull void (^)(BEWebContentProcess * _Nullable __strong, NSError * _Nullable))completion { Stop(__func__); }
- (void)invalidate { Stop(__func__); }
- (nullable xpc_connection_t)makeLibXPCConnectionError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable id<BEProcessCapabilityGrant>)grantCapability:(nonnull BEProcessCapability *)capability error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
@end

@implementation NSObject (BrowserEngineKitPlaceholders)
- (NSString *)browserAccessibilityCurrentStatus { Stop(__func__); }
- (void)setBrowserAccessibilityCurrentStatus:(NSString *)value { Stop(__func__); }
- (NSString *)browserAccessibilitySortDirection { Stop(__func__); }
- (void)setBrowserAccessibilitySortDirection:(NSString *)value { Stop(__func__); }
- (NSString *)browserAccessibilityRoleDescription { Stop(__func__); }
- (void)setBrowserAccessibilityRoleDescription:(NSString *)value { Stop(__func__); }
- (BOOL)browserAccessibilityIsRequired { Stop(__func__); }
- (void)setBrowserAccessibilityIsRequired:(BOOL)value { Stop(__func__); }
- (BEAccessibilityPressedState)browserAccessibilityPressedState { Stop(__func__); }
- (void)setBrowserAccessibilityPressedState:(BEAccessibilityPressedState)value { Stop(__func__); }
- (BOOL)browserAccessibilityHasDOMFocus { Stop(__func__); }
- (void)setBrowserAccessibilityHasDOMFocus:(BOOL)value { Stop(__func__); }
- (BEAccessibilityContainerType)browserAccessibilityContainerType { Stop(__func__); }
- (void)setBrowserAccessibilityContainerType:(BEAccessibilityContainerType)value { Stop(__func__); }
- (NSRange)browserAccessibilitySelectedTextRange { Stop(__func__); }
- (void)browserAccessibilitySetSelectedTextRange:(NSRange)range { Stop(__func__); }
- (nonnull NSString *)browserAccessibilityValueInRange:(NSRange)range { Stop(__func__); }
- (nonnull NSAttributedString *)browserAccessibilityAttributedValueInRange:(NSRange)range { Stop(__func__); }
- (void)browserAccessibilityInsertTextAtCursor:(nonnull NSString *)text { Stop(__func__); }
- (void)browserAccessibilityDeleteTextAtCursor:(NSInteger)numberOfCharacters { Stop(__func__); }
- (NSInteger)accessibilityLineEndPositionFromCurrentSelection { Stop(__func__); }
- (NSInteger)accessibilityLineStartPositionFromCurrentSelection { Stop(__func__); }
- (NSRange)accessibilityLineRangeForPosition:(NSInteger)position { Stop(__func__); }
- (nullable NSValue *)browserAccessibilityImageDataSize { Stop(__func__); }
- (nullable CVPixelBufferRef)browserAccessibilityImageData:(nonnull NSDictionary *)attributes { Stop(__func__); }
@end
