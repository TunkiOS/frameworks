#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <WebKit/WKFoundation.h>
#import <WebKit/WKWebExtensionControllerDelegate.h>
#import <WebKit/WKWebExtensionDataType.h>
#import <WebKit/WKWebExtensionTab.h>
#import <WebKit/WKWebExtensionWindow.h>

@class WKWebExtension;
@class WKWebExtensionContext;
@class WKWebExtensionControllerConfiguration;
@class WKWebExtensionDataRecord;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(15.4), ios(18.4), visionos(2.4)) __attribute__((swift_attr("@MainActor")))
@interface WKWebExtensionController : NSObject
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithConfiguration:(nonnull WKWebExtensionControllerConfiguration *)configuration __attribute__((objc_designated_initializer));
@property (nonatomic, weak) id<WKWebExtensionControllerDelegate> _Nullable delegate;
@property (readonly, copy, nonatomic) WKWebExtensionControllerConfiguration * _Nonnull configuration;
- (BOOL)loadExtensionContext:(nonnull WKWebExtensionContext *)extensionContext error:(NSError * _Nullable * _Nullable)error __attribute__((swift_name("load(_:)")));
- (BOOL)unloadExtensionContext:(nonnull WKWebExtensionContext *)extensionContext error:(NSError * _Nullable * _Nullable)error __attribute__((swift_name("unload(_:)")));
- (nullable WKWebExtensionContext *)extensionContextForExtension:(nonnull WKWebExtension *)extension __attribute__((swift_name("extensionContext(for:)")));
- (nullable WKWebExtensionContext *)extensionContextForURL:(nonnull NSURL *)URL __attribute__((swift_name("extensionContext(for:)")));
@property (readonly, copy, nonatomic) NSSet<WKWebExtension *> * _Nonnull extensions;
@property (readonly, copy, nonatomic) NSSet<WKWebExtensionContext *> * _Nonnull extensionContexts;
@property (readonly, copy, nonatomic, class) NSSet<WKWebExtensionDataType> * _Nonnull allExtensionDataTypes;
- (void)fetchDataRecordsOfTypes:(nonnull NSSet<WKWebExtensionDataType> *)dataTypes completionHandler:(nonnull void (^)(NSArray<WKWebExtensionDataRecord *> * _Nonnull))completionHandler __attribute__((swift_name("fetchDataRecords(ofTypes:completionHandler:)"))) __attribute__((swift_async_name("dataRecords(ofTypes:)")));
- (void)fetchDataRecordOfTypes:(nonnull NSSet<WKWebExtensionDataType> *)dataTypes forExtensionContext:(nonnull WKWebExtensionContext *)extensionContext completionHandler:(nonnull void (^)(WKWebExtensionDataRecord * _Nullable))completionHandler __attribute__((swift_name("fetchDataRecord(ofTypes:for:completionHandler:)"))) __attribute__((swift_async_name("dataRecord(ofTypes:for:)")));
- (void)removeDataOfTypes:(nonnull NSSet<WKWebExtensionDataType> *)dataTypes fromDataRecords:(nonnull NSArray<WKWebExtensionDataRecord *> *)dataRecords completionHandler:(nonnull void (^)(void))completionHandler __attribute__((swift_name("removeData(ofTypes:from:completionHandler:)")));
- (void)didOpenWindow:(nonnull id<WKWebExtensionWindow>)newWindow __attribute__((swift_name("didOpenWindow(_:)")));
- (void)didCloseWindow:(nonnull id<WKWebExtensionWindow>)closedWindow __attribute__((swift_name("didCloseWindow(_:)")));
- (void)didFocusWindow:(nullable id<WKWebExtensionWindow>)focusedWindow __attribute__((swift_name("didFocusWindow(_:)")));
- (void)didOpenTab:(nonnull id<WKWebExtensionTab>)newTab __attribute__((swift_name("didOpenTab(_:)")));
- (void)didCloseTab:(nonnull id<WKWebExtensionTab>)closedTab windowIsClosing:(BOOL)windowIsClosing __attribute__((swift_private));
- (void)didActivateTab:(nonnull id<WKWebExtensionTab>)activatedTab previousActiveTab:(nullable id<WKWebExtensionTab>)previousTab __attribute__((swift_private));
- (void)didSelectTabs:(nonnull NSArray<id<WKWebExtensionTab>> *)selectedTabs __attribute__((swift_name("didSelectTabs(_:)")));
- (void)didDeselectTabs:(nonnull NSArray<id<WKWebExtensionTab>> *)deselectedTabs __attribute__((swift_name("didDeselectTabs(_:)")));
- (void)didMoveTab:(nonnull id<WKWebExtensionTab>)movedTab fromIndex:(NSUInteger)index inWindow:(nullable id<WKWebExtensionWindow>)oldWindow __attribute__((swift_private));
- (void)didReplaceTab:(nonnull id<WKWebExtensionTab>)oldTab withTab:(nonnull id<WKWebExtensionTab>)newTab __attribute__((swift_name("didReplaceTab(_:with:)")));
- (void)didChangeTabProperties:(WKWebExtensionTabChangedProperties)properties forTab:(nonnull id<WKWebExtensionTab>)changedTab __attribute__((swift_name("didChangeTabProperties(_:for:)")));
@end

#ifdef __cplusplus
}
#endif
