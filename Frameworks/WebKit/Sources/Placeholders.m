// Placeholder bodies for what WebKit declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <WebKit/WebKit.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AppKit\"");
__asm__(".linker_option \"-framework\", \"CoreGraphics\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"JavaScriptCore\"");
__asm__(".linker_option \"-framework\", \"Network\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "WebKit: %s is not implemented\n", name);
    abort();
}


@implementation WKWebExtension
+ (void)extensionWithAppExtensionBundle:(nonnull NSBundle *)appExtensionBundle completionHandler:(nonnull void (^)(WKWebExtension * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
+ (void)extensionWithResourceBaseURL:(nonnull NSURL *)resourceBaseURL completionHandler:(nonnull void (^)(WKWebExtension * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (NSArray<NSError *> *)errors { Stop(__func__); }
- (NSDictionary<NSString *,id> *)manifest { Stop(__func__); }
- (double)manifestVersion { Stop(__func__); }
- (BOOL)supportsManifestVersion:(double)manifestVersion { Stop(__func__); }
- (NSLocale *)defaultLocale { Stop(__func__); }
- (NSString *)displayName { Stop(__func__); }
- (NSString *)displayShortName { Stop(__func__); }
- (NSString *)displayVersion { Stop(__func__); }
- (NSString *)displayDescription { Stop(__func__); }
- (NSString *)displayActionLabel { Stop(__func__); }
- (NSString *)version { Stop(__func__); }
- (nullable NSImage *)iconForSize:(CGSize)size { Stop(__func__); }
- (nullable NSImage *)actionIconForSize:(CGSize)size { Stop(__func__); }
- (NSSet<WKWebExtensionPermission> *)requestedPermissions { Stop(__func__); }
- (NSSet<WKWebExtensionPermission> *)optionalPermissions { Stop(__func__); }
- (NSSet<WKWebExtensionMatchPattern *> *)requestedPermissionMatchPatterns { Stop(__func__); }
- (NSSet<WKWebExtensionMatchPattern *> *)optionalPermissionMatchPatterns { Stop(__func__); }
- (NSSet<WKWebExtensionMatchPattern *> *)allRequestedMatchPatterns { Stop(__func__); }
- (BOOL)hasBackgroundContent { Stop(__func__); }
- (BOOL)hasPersistentBackgroundContent { Stop(__func__); }
- (BOOL)hasInjectedContent { Stop(__func__); }
- (BOOL)hasOptionsPage { Stop(__func__); }
- (BOOL)hasOverrideNewTabPage { Stop(__func__); }
- (BOOL)hasCommands { Stop(__func__); }
- (BOOL)hasContentModificationRules { Stop(__func__); }
@end

@implementation WKWebExtensionAction
- (WKWebExtensionContext *)webExtensionContext { Stop(__func__); }
- (id<WKWebExtensionTab>)associatedTab { Stop(__func__); }
- (nullable NSImage *)iconForSize:(CGSize)size { Stop(__func__); }
- (NSString *)label { Stop(__func__); }
- (NSString *)badgeText { Stop(__func__); }
- (BOOL)hasUnreadBadgeText { Stop(__func__); }
- (void)setHasUnreadBadgeText:(BOOL)value { Stop(__func__); }
- (NSString *)inspectionName { Stop(__func__); }
- (void)setInspectionName:(NSString *)value { Stop(__func__); }
- (BOOL)isEnabled { Stop(__func__); }
- (NSArray<NSMenuItem *> *)menuItems { Stop(__func__); }
- (BOOL)presentsPopup { Stop(__func__); }
- (NSPopover *)popupPopover { Stop(__func__); }
- (WKWebView *)popupWebView { Stop(__func__); }
- (void)closePopup { Stop(__func__); }
@end

@implementation WKWebExtensionCommand
- (WKWebExtensionContext *)webExtensionContext { Stop(__func__); }
- (NSString *)identifier { Stop(__func__); }
- (NSString *)title { Stop(__func__); }
- (NSString *)activationKey { Stop(__func__); }
- (void)setActivationKey:(NSString *)value { Stop(__func__); }
- (NSEventModifierFlags)modifierFlags { Stop(__func__); }
- (void)setModifierFlags:(NSEventModifierFlags)value { Stop(__func__); }
- (NSMenuItem *)menuItem { Stop(__func__); }
@end

@implementation WKWebExtensionContext
+ (nonnull instancetype)contextForExtension:(nonnull WKWebExtension *)extension { Stop(__func__); }
- (nonnull instancetype)initForExtension:(nonnull WKWebExtension *)extension { Stop(__func__); }
- (WKWebExtension *)webExtension { Stop(__func__); }
- (WKWebExtensionController *)webExtensionController { Stop(__func__); }
- (BOOL)isLoaded { Stop(__func__); }
- (NSArray<NSError *> *)errors { Stop(__func__); }
- (NSURL *)baseURL { Stop(__func__); }
- (void)setBaseURL:(NSURL *)value { Stop(__func__); }
- (NSString *)uniqueIdentifier { Stop(__func__); }
- (void)setUniqueIdentifier:(NSString *)value { Stop(__func__); }
- (BOOL)isInspectable { Stop(__func__); }
- (void)setInspectable:(BOOL)value { Stop(__func__); }
- (NSString *)inspectionName { Stop(__func__); }
- (void)setInspectionName:(NSString *)value { Stop(__func__); }
- (NSSet<NSString *> *)unsupportedAPIs { Stop(__func__); }
- (void)setUnsupportedAPIs:(NSSet<NSString *> *)value { Stop(__func__); }
- (WKWebViewConfiguration *)webViewConfiguration { Stop(__func__); }
- (NSURL *)optionsPageURL { Stop(__func__); }
- (NSURL *)overrideNewTabPageURL { Stop(__func__); }
- (NSDictionary<WKWebExtensionPermission,NSDate *> *)grantedPermissions { Stop(__func__); }
- (void)setGrantedPermissions:(NSDictionary<WKWebExtensionPermission,NSDate *> *)value { Stop(__func__); }
- (NSDictionary<WKWebExtensionMatchPattern *,NSDate *> *)grantedPermissionMatchPatterns { Stop(__func__); }
- (void)setGrantedPermissionMatchPatterns:(NSDictionary<WKWebExtensionMatchPattern *,NSDate *> *)value { Stop(__func__); }
- (NSDictionary<WKWebExtensionPermission,NSDate *> *)deniedPermissions { Stop(__func__); }
- (void)setDeniedPermissions:(NSDictionary<WKWebExtensionPermission,NSDate *> *)value { Stop(__func__); }
- (NSDictionary<WKWebExtensionMatchPattern *,NSDate *> *)deniedPermissionMatchPatterns { Stop(__func__); }
- (void)setDeniedPermissionMatchPatterns:(NSDictionary<WKWebExtensionMatchPattern *,NSDate *> *)value { Stop(__func__); }
- (BOOL)hasRequestedOptionalAccessToAllHosts { Stop(__func__); }
- (void)setHasRequestedOptionalAccessToAllHosts:(BOOL)value { Stop(__func__); }
- (BOOL)hasAccessToPrivateData { Stop(__func__); }
- (void)setHasAccessToPrivateData:(BOOL)value { Stop(__func__); }
- (NSSet<WKWebExtensionPermission> *)currentPermissions { Stop(__func__); }
- (NSSet<WKWebExtensionMatchPattern *> *)currentPermissionMatchPatterns { Stop(__func__); }
- (BOOL)hasPermission:(nonnull WKWebExtensionPermission)permission { Stop(__func__); }
- (BOOL)hasPermission:(nonnull WKWebExtensionPermission)permission inTab:(nullable id<WKWebExtensionTab>)tab { Stop(__func__); }
- (BOOL)hasAccessToURL:(nonnull NSURL *)url { Stop(__func__); }
- (BOOL)hasAccessToURL:(nonnull NSURL *)url inTab:(nullable id<WKWebExtensionTab>)tab { Stop(__func__); }
- (BOOL)hasAccessToAllURLs { Stop(__func__); }
- (BOOL)hasAccessToAllHosts { Stop(__func__); }
- (BOOL)hasInjectedContent { Stop(__func__); }
- (BOOL)hasInjectedContentForURL:(nonnull NSURL *)url { Stop(__func__); }
- (BOOL)hasContentModificationRules { Stop(__func__); }
- (WKWebExtensionContextPermissionStatus)permissionStatusForPermission:(nonnull WKWebExtensionPermission)permission { Stop(__func__); }
- (WKWebExtensionContextPermissionStatus)permissionStatusForPermission:(nonnull WKWebExtensionPermission)permission inTab:(nullable id<WKWebExtensionTab>)tab { Stop(__func__); }
- (void)setPermissionStatus:(WKWebExtensionContextPermissionStatus)status forPermission:(nonnull WKWebExtensionPermission)permission { Stop(__func__); }
- (void)setPermissionStatus:(WKWebExtensionContextPermissionStatus)status forPermission:(nonnull WKWebExtensionPermission)permission expirationDate:(nullable NSDate *)expirationDate { Stop(__func__); }
- (WKWebExtensionContextPermissionStatus)permissionStatusForURL:(nonnull NSURL *)url { Stop(__func__); }
- (WKWebExtensionContextPermissionStatus)permissionStatusForURL:(nonnull NSURL *)url inTab:(nullable id<WKWebExtensionTab>)tab { Stop(__func__); }
- (void)setPermissionStatus:(WKWebExtensionContextPermissionStatus)status forURL:(nonnull NSURL *)url { Stop(__func__); }
- (void)setPermissionStatus:(WKWebExtensionContextPermissionStatus)status forURL:(nonnull NSURL *)url expirationDate:(nullable NSDate *)expirationDate { Stop(__func__); }
- (WKWebExtensionContextPermissionStatus)permissionStatusForMatchPattern:(nonnull WKWebExtensionMatchPattern *)pattern { Stop(__func__); }
- (WKWebExtensionContextPermissionStatus)permissionStatusForMatchPattern:(nonnull WKWebExtensionMatchPattern *)pattern inTab:(nullable id<WKWebExtensionTab>)tab { Stop(__func__); }
- (void)setPermissionStatus:(WKWebExtensionContextPermissionStatus)status forMatchPattern:(nonnull WKWebExtensionMatchPattern *)pattern { Stop(__func__); }
- (void)setPermissionStatus:(WKWebExtensionContextPermissionStatus)status forMatchPattern:(nonnull WKWebExtensionMatchPattern *)pattern expirationDate:(nullable NSDate *)expirationDate { Stop(__func__); }
- (void)loadBackgroundContentWithCompletionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (nullable WKWebExtensionAction *)actionForTab:(nullable id<WKWebExtensionTab>)tab { Stop(__func__); }
- (void)performActionForTab:(nullable id<WKWebExtensionTab>)tab { Stop(__func__); }
- (NSArray<WKWebExtensionCommand *> *)commands { Stop(__func__); }
- (void)performCommand:(nonnull WKWebExtensionCommand *)command { Stop(__func__); }
- (BOOL)performCommandForEvent:(nonnull NSEvent *)event { Stop(__func__); }
- (nullable WKWebExtensionCommand *)commandForEvent:(nonnull NSEvent *)event { Stop(__func__); }
- (nonnull NSArray<NSMenuItem *> *)menuItemsForTab:(nonnull id<WKWebExtensionTab>)tab { Stop(__func__); }
- (void)userGesturePerformedInTab:(nonnull id<WKWebExtensionTab>)tab { Stop(__func__); }
- (BOOL)hasActiveUserGestureInTab:(nonnull id<WKWebExtensionTab>)tab { Stop(__func__); }
- (void)clearUserGestureInTab:(nonnull id<WKWebExtensionTab>)tab { Stop(__func__); }
- (NSArray<id<WKWebExtensionWindow>> *)openWindows { Stop(__func__); }
- (id<WKWebExtensionWindow>)focusedWindow { Stop(__func__); }
- (NSSet<id<WKWebExtensionTab>> *)openTabs { Stop(__func__); }
- (void)didOpenWindow:(nonnull id<WKWebExtensionWindow>)newWindow { Stop(__func__); }
- (void)didCloseWindow:(nonnull id<WKWebExtensionWindow>)closedWindow { Stop(__func__); }
- (void)didFocusWindow:(nullable id<WKWebExtensionWindow>)focusedWindow { Stop(__func__); }
- (void)didOpenTab:(nonnull id<WKWebExtensionTab>)newTab { Stop(__func__); }
- (void)didCloseTab:(nonnull id<WKWebExtensionTab>)closedTab windowIsClosing:(BOOL)windowIsClosing { Stop(__func__); }
- (void)didActivateTab:(nonnull id<WKWebExtensionTab>)activatedTab previousActiveTab:(nullable id<WKWebExtensionTab>)previousTab { Stop(__func__); }
- (void)didSelectTabs:(nonnull NSArray<id<WKWebExtensionTab>> *)selectedTabs { Stop(__func__); }
- (void)didDeselectTabs:(nonnull NSArray<id<WKWebExtensionTab>> *)deselectedTabs { Stop(__func__); }
- (void)didMoveTab:(nonnull id<WKWebExtensionTab>)movedTab fromIndex:(NSUInteger)index inWindow:(nullable id<WKWebExtensionWindow>)oldWindow { Stop(__func__); }
- (void)didReplaceTab:(nonnull id<WKWebExtensionTab>)oldTab withTab:(nonnull id<WKWebExtensionTab>)newTab { Stop(__func__); }
- (void)didChangeTabProperties:(WKWebExtensionTabChangedProperties)properties forTab:(nonnull id<WKWebExtensionTab>)changedTab { Stop(__func__); }
@end

@implementation WKWebExtensionController
- (nonnull instancetype)init { Stop(__func__); }
- (nonnull instancetype)initWithConfiguration:(nonnull WKWebExtensionControllerConfiguration *)configuration { Stop(__func__); }
- (id<WKWebExtensionControllerDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<WKWebExtensionControllerDelegate>)value { Stop(__func__); }
- (WKWebExtensionControllerConfiguration *)configuration { Stop(__func__); }
- (BOOL)loadExtensionContext:(nonnull WKWebExtensionContext *)extensionContext error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)unloadExtensionContext:(nonnull WKWebExtensionContext *)extensionContext error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable WKWebExtensionContext *)extensionContextForExtension:(nonnull WKWebExtension *)extension { Stop(__func__); }
- (nullable WKWebExtensionContext *)extensionContextForURL:(nonnull NSURL *)URL { Stop(__func__); }
- (NSSet<WKWebExtension *> *)extensions { Stop(__func__); }
- (NSSet<WKWebExtensionContext *> *)extensionContexts { Stop(__func__); }
+ (NSSet<WKWebExtensionDataType> *)allExtensionDataTypes { Stop(__func__); }
- (void)fetchDataRecordsOfTypes:(nonnull NSSet<WKWebExtensionDataType> *)dataTypes completionHandler:(nonnull void (^)(NSArray<WKWebExtensionDataRecord *> * _Nonnull))completionHandler { Stop(__func__); }
- (void)fetchDataRecordOfTypes:(nonnull NSSet<WKWebExtensionDataType> *)dataTypes forExtensionContext:(nonnull WKWebExtensionContext *)extensionContext completionHandler:(nonnull void (^)(WKWebExtensionDataRecord * _Nullable))completionHandler { Stop(__func__); }
- (void)removeDataOfTypes:(nonnull NSSet<WKWebExtensionDataType> *)dataTypes fromDataRecords:(nonnull NSArray<WKWebExtensionDataRecord *> *)dataRecords completionHandler:(nonnull void (^)(void))completionHandler { Stop(__func__); }
- (void)didOpenWindow:(nonnull id<WKWebExtensionWindow>)newWindow { Stop(__func__); }
- (void)didCloseWindow:(nonnull id<WKWebExtensionWindow>)closedWindow { Stop(__func__); }
- (void)didFocusWindow:(nullable id<WKWebExtensionWindow>)focusedWindow { Stop(__func__); }
- (void)didOpenTab:(nonnull id<WKWebExtensionTab>)newTab { Stop(__func__); }
- (void)didCloseTab:(nonnull id<WKWebExtensionTab>)closedTab windowIsClosing:(BOOL)windowIsClosing { Stop(__func__); }
- (void)didActivateTab:(nonnull id<WKWebExtensionTab>)activatedTab previousActiveTab:(nullable id<WKWebExtensionTab>)previousTab { Stop(__func__); }
- (void)didSelectTabs:(nonnull NSArray<id<WKWebExtensionTab>> *)selectedTabs { Stop(__func__); }
- (void)didDeselectTabs:(nonnull NSArray<id<WKWebExtensionTab>> *)deselectedTabs { Stop(__func__); }
- (void)didMoveTab:(nonnull id<WKWebExtensionTab>)movedTab fromIndex:(NSUInteger)index inWindow:(nullable id<WKWebExtensionWindow>)oldWindow { Stop(__func__); }
- (void)didReplaceTab:(nonnull id<WKWebExtensionTab>)oldTab withTab:(nonnull id<WKWebExtensionTab>)newTab { Stop(__func__); }
- (void)didChangeTabProperties:(WKWebExtensionTabChangedProperties)properties forTab:(nonnull id<WKWebExtensionTab>)changedTab { Stop(__func__); }
@end

@implementation WKWebExtensionControllerConfiguration
+ (nonnull instancetype)defaultConfiguration { Stop(__func__); }
+ (nonnull instancetype)nonPersistentConfiguration { Stop(__func__); }
+ (nonnull instancetype)configurationWithIdentifier:(nonnull NSUUID *)identifier { Stop(__func__); }
- (BOOL)isPersistent { Stop(__func__); }
- (NSUUID *)identifier { Stop(__func__); }
- (WKWebViewConfiguration *)webViewConfiguration { Stop(__func__); }
- (void)setWebViewConfiguration:(WKWebViewConfiguration *)value { Stop(__func__); }
- (WKWebsiteDataStore *)defaultWebsiteDataStore { Stop(__func__); }
- (void)setDefaultWebsiteDataStore:(WKWebsiteDataStore *)value { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation WKWebExtensionDataRecord
- (NSString *)displayName { Stop(__func__); }
- (NSString *)uniqueIdentifier { Stop(__func__); }
- (NSSet<WKWebExtensionDataType> *)containedDataTypes { Stop(__func__); }
- (NSArray<NSError *> *)errors { Stop(__func__); }
- (NSUInteger)totalSizeInBytes { Stop(__func__); }
- (NSUInteger)sizeInBytesOfTypes:(nonnull NSSet<WKWebExtensionDataType> *)dataTypes { Stop(__func__); }
@end

@implementation WKWebExtensionMatchPattern
+ (void)registerCustomURLScheme:(nonnull NSString *)urlScheme { Stop(__func__); }
+ (nonnull instancetype)allURLsMatchPattern { Stop(__func__); }
+ (nonnull instancetype)allHostsAndSchemesMatchPattern { Stop(__func__); }
+ (nullable instancetype)matchPatternWithString:(nonnull NSString *)string { Stop(__func__); }
+ (nullable instancetype)matchPatternWithScheme:(nonnull NSString *)scheme host:(nonnull NSString *)host path:(nonnull NSString *)path { Stop(__func__); }
- (nullable instancetype)initWithString:(nonnull NSString *)string error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable instancetype)initWithScheme:(nonnull NSString *)scheme host:(nonnull NSString *)host path:(nonnull NSString *)path error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (NSString *)string { Stop(__func__); }
- (NSString *)scheme { Stop(__func__); }
- (NSString *)host { Stop(__func__); }
- (NSString *)path { Stop(__func__); }
- (BOOL)matchesAllURLs { Stop(__func__); }
- (BOOL)matchesAllHosts { Stop(__func__); }
- (BOOL)matchesURL:(nullable NSURL *)url { Stop(__func__); }
- (BOOL)matchesURL:(nullable NSURL *)url options:(WKWebExtensionMatchPatternOptions)options { Stop(__func__); }
- (BOOL)matchesPattern:(nullable WKWebExtensionMatchPattern *)pattern { Stop(__func__); }
- (BOOL)matchesPattern:(nullable WKWebExtensionMatchPattern *)pattern options:(WKWebExtensionMatchPatternOptions)options { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation WKWebExtensionMessagePort
- (NSString *)applicationIdentifier { Stop(__func__); }
- (void (^)(id _Nullable __strong, NSError * _Nullable))messageHandler { Stop(__func__); }
- (void)setMessageHandler:(void (^)(id _Nullable __strong, NSError * _Nullable))value { Stop(__func__); }
- (void (^)(NSError * _Nullable))disconnectHandler { Stop(__func__); }
- (void)setDisconnectHandler:(void (^)(NSError * _Nullable))value { Stop(__func__); }
- (BOOL)isDisconnected { Stop(__func__); }
- (void)sendMessage:(nullable id)message completionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)disconnect { Stop(__func__); }
- (void)disconnectWithError:(nullable NSError *)error { Stop(__func__); }
@end

@implementation WKWebExtensionTabConfiguration
- (id<WKWebExtensionWindow>)window { Stop(__func__); }
- (NSUInteger)index { Stop(__func__); }
- (id<WKWebExtensionTab>)parentTab { Stop(__func__); }
- (NSURL *)url { Stop(__func__); }
- (BOOL)shouldBeActive { Stop(__func__); }
- (BOOL)shouldAddToSelection { Stop(__func__); }
- (BOOL)shouldBePinned { Stop(__func__); }
- (BOOL)shouldBeMuted { Stop(__func__); }
- (BOOL)shouldReaderModeBeActive { Stop(__func__); }
@end

@implementation WKWebExtensionWindowConfiguration
- (WKWebExtensionWindowType)windowType { Stop(__func__); }
- (WKWebExtensionWindowState)windowState { Stop(__func__); }
- (CGRect)frame { Stop(__func__); }
- (NSArray<NSURL *> *)tabURLs { Stop(__func__); }
- (NSArray<id<WKWebExtensionTab>> *)tabs { Stop(__func__); }
- (BOOL)shouldBeFocused { Stop(__func__); }
- (BOOL)shouldBePrivate { Stop(__func__); }
@end
