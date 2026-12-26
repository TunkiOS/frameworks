#import <Foundation/Foundation.h>
#import <UIKit/UIMenuSystem.h>

NS_ASSUME_NONNULL_BEGIN

@class UIMainMenuSystemConfiguration;
@protocol UIMenuBuilder;

/// Whether the menu bar has a group of standard elements.
typedef NS_ENUM(NSInteger, UIMenuSystemElementGroupPreference) {
    /// Where it suits the device and the program.
    UIMenuSystemElementGroupPreferenceAutomatic = 0,
    /// It does not.
    UIMenuSystemElementGroupPreferenceRemoved,
    /// It does.
    UIMenuSystemElementGroupPreferenceIncluded,
} API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UIMenuSystem.ElementGroupPreference) NS_SWIFT_SENDABLE;

/// What the elements that find something are for.
typedef NS_ENUM(NSInteger, UIMenuSystemFindElementGroupConfigurationStyle) {
    /// Where it suits the device and the program.
    UIMenuSystemFindElementGroupConfigurationStyleAutomatic = 0,
    /// A search: one element.
    UIMenuSystemFindElementGroupConfigurationStyleSearch,
    /// Text that is only read: no replacing.
    UIMenuSystemFindElementGroupConfigurationStyleNonEditableText,
    /// Text that is edited: replacing too.
    UIMenuSystemFindElementGroupConfigurationStyleEditableText,
} API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UIMenuSystemFindElementGroupConfiguration.Style) NS_SWIFT_SENDABLE;

/// The system of the main menu bar, through which a program sets how the
/// bar is built.
API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UIMainMenuSystem : UIMenuSystem

/// The one main menu system, the same object as `UIMenuSystem.mainSystem`.
@property (class, nonatomic, readonly) UIMainMenuSystem *sharedSystem;

/// Keeps the configuration, and a block that builds the menus in place of the
/// responders' `buildMenuWithBuilder:`, and has the menu bar built again.
- (void)setBuildConfiguration:(UIMainMenuSystemConfiguration *)configuration buildHandler:(void(^ _Nullable)(id<UIMenuBuilder> builder))buildHandler NS_REFINED_FOR_SWIFT;

@property (class, nonatomic, readonly) UIMenuSystem *mainSystem NS_UNAVAILABLE;
@property (class, nonatomic, readonly) UIMenuSystem *contextSystem NS_UNAVAILABLE;

/// The configuration last set; nil until one is.
@property (nonatomic, readonly, nullable) UIMainMenuSystemConfiguration *_compatConfiguration;

@end

/// Which elements the group for finding has.
API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR NS_SWIFT_NAME(UIMenuSystem.FindElementGroupConfiguration)
@interface UIMenuSystemFindElementGroupConfiguration : NSObject
/// What they are for; automatic at first.
@property (nonatomic, assign) UIMenuSystemFindElementGroupConfigurationStyle style;
@end

/// Which standard elements the menu bar starts with, before a build handler changes it. Each preference is automatic at
/// first, for which every element is there.
API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UIMainMenuSystem.Configuration) NS_SWIFT_UI_ACTOR
@interface UIMainMenuSystemConfiguration : NSObject <NSCopying>
/// Opening another window.
@property (nonatomic, assign) UIMenuSystemElementGroupPreference newScenePreference;
/// Duplicating, moving, renaming and exporting a document.
@property (nonatomic, assign) UIMenuSystemElementGroupPreference documentPreference;
/// Printing.
@property (nonatomic, assign) UIMenuSystemElementGroupPreference printingPreference;
/// Finding, as the finding configuration says.
@property (nonatomic, assign) UIMenuSystemElementGroupPreference findingPreference;
/// Which elements finding has.
@property (nonatomic, strong, readonly) UIMenuSystemFindElementGroupConfiguration *findingConfiguration;
/// Showing and customizing the toolbar.
@property (nonatomic, assign) UIMenuSystemElementGroupPreference toolbarPreference;
/// Showing the sidebar.
@property (nonatomic, assign) UIMenuSystemElementGroupPreference sidebarPreference;
/// Showing the inspector.
@property (nonatomic, assign) UIMenuSystemElementGroupPreference inspectorPreference;
/// The Format menu.
@property (nonatomic, assign) UIMenuSystemElementGroupPreference textFormattingPreference;
@end

NS_ASSUME_NONNULL_END
