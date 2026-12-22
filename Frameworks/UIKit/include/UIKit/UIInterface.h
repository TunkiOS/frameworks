#pragma once
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@class UIImage;

/// The kind of interface a device has.
typedef NS_ENUM(NSInteger, UIUserInterfaceIdiom) {
    /// Not given.
    UIUserInterfaceIdiomUnspecified = -1,
    /// A phone's.
    UIUserInterfaceIdiomPhone API_AVAILABLE(ios(3.2), macCatalyst(13.1)),
    /// A tablet's.
    UIUserInterfaceIdiomPad API_AVAILABLE(ios(3.2), macCatalyst(13.1)),
    /// A television's.
    UIUserInterfaceIdiomTV API_AVAILABLE(ios(9.0), macCatalyst(13.1)),
    /// A car's display.
    UIUserInterfaceIdiomCarPlay API_AVAILABLE(ios(9.0), macCatalyst(13.1)),
    /// A Mac's.
    UIUserInterfaceIdiomMac API_AVAILABLE(ios(14.0), macCatalyst(14.0)) = 5,
    /// A headset's.
    UIUserInterfaceIdiomVision API_AVAILABLE(ios(17.0), macCatalyst(17.0)) = 6,
};

/// Light or dark appearance.
typedef NS_ENUM(NSInteger, UIUserInterfaceStyle) {
    /// Not given.
    UIUserInterfaceStyleUnspecified API_AVAILABLE(ios(12.0), macCatalyst(13.1)),
    /// Dark content on light backgrounds.
    UIUserInterfaceStyleLight API_AVAILABLE(ios(12.0), macCatalyst(13.1)),
    /// Light content on dark backgrounds.
    UIUserInterfaceStyleDark API_AVAILABLE(ios(12.0), macCatalyst(13.1)),
} API_AVAILABLE(ios(12.0), macCatalyst(13.1));

/// The direction text and layout run in.
typedef NS_ENUM(NSInteger, UIUserInterfaceLayoutDirection) {
    /// Left to right.
    UIUserInterfaceLayoutDirectionLeftToRight API_AVAILABLE(ios(5.0), macCatalyst(13.1)),
    /// Right to left.
    UIUserInterfaceLayoutDirectionRightToLeft API_AVAILABLE(ios(5.0), macCatalyst(13.1)),
} API_AVAILABLE(ios(5.0), macCatalyst(13.1));

/// The layout direction as a trait, which may be left unset.
typedef NS_ENUM(NSInteger, UITraitEnvironmentLayoutDirection) {
    /// Not given.
    UITraitEnvironmentLayoutDirectionUnspecified API_AVAILABLE(ios(10.0), macCatalyst(13.1)) = -1,
    /// Left to right.
    UITraitEnvironmentLayoutDirectionLeftToRight API_AVAILABLE(ios(10.0), macCatalyst(13.1)) = UIUserInterfaceLayoutDirectionLeftToRight,
    /// Right to left.
    UITraitEnvironmentLayoutDirectionRightToLeft API_AVAILABLE(ios(10.0), macCatalyst(13.1)) = UIUserInterfaceLayoutDirectionRightToLeft,
} API_AVAILABLE(ios(10.0), macCatalyst(13.1));

/// How much room there is along one axis.
typedef NS_ENUM(NSInteger, UIUserInterfaceSizeClass) {
    /// Not given.
    UIUserInterfaceSizeClassUnspecified API_AVAILABLE(ios(8.0), macCatalyst(13.1)) = 0,
    /// Little room.
    UIUserInterfaceSizeClassCompact API_AVAILABLE(ios(8.0), macCatalyst(13.1)) = 1,
    /// Plenty of room.
    UIUserInterfaceSizeClassRegular API_AVAILABLE(ios(8.0), macCatalyst(13.1)) = 2,
} API_AVAILABLE(ios(8.0), macCatalyst(13.1));

/// The range of colors a display shows.
typedef NS_ENUM(NSInteger, UIDisplayGamut) {
    /// Not given.
    UIDisplayGamutUnspecified API_AVAILABLE(ios(10.0), macCatalyst(13.1)) = -1,
    /// The sRGB range.
    UIDisplayGamutSRGB API_AVAILABLE(ios(10.0), macCatalyst(13.1)),
    /// The wider Display P3 range.
    UIDisplayGamutP3 API_AVAILABLE(ios(10.0), macCatalyst(13.1)),
} API_AVAILABLE(ios(10.0), macCatalyst(13.1));

/// Whether content sits at the base level or above it, as in a sheet.
typedef NS_ENUM(NSInteger, UIUserInterfaceLevel) {
    /// Not given.
    UIUserInterfaceLevelUnspecified API_AVAILABLE(ios(13.0), macCatalyst(13.1)) = -1,
    /// The window's own level.
    UIUserInterfaceLevelBase API_AVAILABLE(ios(13.0), macCatalyst(13.1)),
    /// Content raised above the base.
    UIUserInterfaceLevelElevated API_AVAILABLE(ios(13.0), macCatalyst(13.1)),
} API_AVAILABLE(ios(13.0), macCatalyst(13.1));

/// Whether the user asked for higher contrast.
typedef NS_ENUM(NSInteger, UIAccessibilityContrast) {
    /// Not given.
    UIAccessibilityContrastUnspecified API_AVAILABLE(ios(13.0), macCatalyst(13.1)) = -1,
    /// Ordinary contrast.
    UIAccessibilityContrastNormal API_AVAILABLE(ios(13.0), macCatalyst(13.1)),
    /// Higher contrast.
    UIAccessibilityContrastHigh API_AVAILABLE(ios(13.0), macCatalyst(13.1)),
} API_AVAILABLE(ios(13.0), macCatalyst(13.1));

/// Whether the user asked for bolder text.
typedef NS_ENUM(NSInteger, UILegibilityWeight) {
    /// Not given.
    UILegibilityWeightUnspecified API_AVAILABLE(ios(13.0), macCatalyst(13.1)) = -1,
    /// Ordinary weight.
    UILegibilityWeightRegular API_AVAILABLE(ios(13.0), macCatalyst(13.1)),
    /// Bolder text.
    UILegibilityWeightBold API_AVAILABLE(ios(13.0), macCatalyst(13.1)),
} API_AVAILABLE(ios(13.0), macCatalyst(13.1));

/// Whether content is in the window that is in front.
typedef NS_ENUM(NSInteger, UIUserInterfaceActiveAppearance) {
    /// Not given.
    UIUserInterfaceActiveAppearanceUnspecified API_AVAILABLE(ios(14.0), macCatalyst(14.0)) = -1,
    /// In a window that is not in front.
    UIUserInterfaceActiveAppearanceInactive API_AVAILABLE(ios(14.0), macCatalyst(14.0)),
    /// In the front window.
    UIUserInterfaceActiveAppearanceActive API_AVAILABLE(ios(14.0), macCatalyst(14.0)),
} API_AVAILABLE(ios(14.0), macCatalyst(14.0));

/// Whether the screen can tell how hard it is pressed.
typedef NS_ENUM(NSInteger, UIForceTouchCapability) {
    /// Not known.
    UIForceTouchCapabilityUnknown = 0,
    /// It cannot.
    UIForceTouchCapabilityUnavailable = 1,
    /// It can.
    UIForceTouchCapabilityAvailable = 2,
};

/// The size of a toolbar's items in a Mac window.
typedef NS_ENUM(NSInteger, UINSToolbarItemPresentationSize) {
    /// Not given.
    UINSToolbarItemPresentationSizeUnspecified API_AVAILABLE(macCatalyst(16.0)) = -1,
    /// Ordinary.
    UINSToolbarItemPresentationSizeRegular API_AVAILABLE(macCatalyst(16.0)) = 0,
    /// Small.
    UINSToolbarItemPresentationSizeSmall API_AVAILABLE(macCatalyst(16.0)) = 1,
    /// Large.
    UINSToolbarItemPresentationSizeLarge API_AVAILABLE(macCatalyst(16.0)) = 3,
} API_AVAILABLE(macCatalyst(16.0));

/// How bright the images shown may be, beyond standard white.
typedef NS_ENUM(NSInteger, UIImageDynamicRange) {
    /// Not given.
    UIImageDynamicRangeUnspecified API_AVAILABLE(ios(17.0), macCatalyst(17.0)) = -1,
    /// Standard range only.
    UIImageDynamicRangeStandard API_AVAILABLE(ios(17.0), macCatalyst(17.0)) = 0,
    /// Some extended range.
    UIImageDynamicRangeConstrainedHigh API_AVAILABLE(ios(17.0), macCatalyst(17.0)) = 1,
    /// The full extended range.
    UIImageDynamicRangeHigh API_AVAILABLE(ios(17.0), macCatalyst(17.0)) = 2,
} NS_SWIFT_NAME(UIImage.DynamicRange) API_AVAILABLE(ios(17.0), macCatalyst(17.0));

/// Whether the screen is being recorded or mirrored.
typedef NS_ENUM(NSInteger, UISceneCaptureState) {
    /// Not given.
    UISceneCaptureStateUnspecified API_AVAILABLE(ios(17.0), macCatalyst(17.0)) = -1,
    /// Not captured.
    UISceneCaptureStateInactive API_AVAILABLE(ios(17.0), macCatalyst(17.0)) = 0,
    /// Captured.
    UISceneCaptureStateActive API_AVAILABLE(ios(17.0), macCatalyst(17.0)) = 1,
} API_AVAILABLE(ios(17.0), macCatalyst(17.0));

/// The kind of list content is shown in.
typedef NS_ENUM(NSInteger, UIListEnvironment) {
    /// Not given.
    UIListEnvironmentUnspecified API_AVAILABLE(ios(18.0), macCatalyst(18.0)),
    /// Not in a list.
    UIListEnvironmentNone API_AVAILABLE(ios(18.0), macCatalyst(18.0)),
    /// A plain list.
    UIListEnvironmentPlain API_AVAILABLE(ios(18.0), macCatalyst(18.0)),
    /// A grouped list.
    UIListEnvironmentGrouped API_AVAILABLE(ios(18.0), macCatalyst(18.0)),
    /// A grouped list inset from the edges.
    UIListEnvironmentInsetGrouped API_AVAILABLE(ios(18.0), macCatalyst(18.0)),
    /// A sidebar.
    UIListEnvironmentSidebar API_AVAILABLE(ios(18.0), macCatalyst(18.0)),
    /// A plain sidebar.
    UIListEnvironmentSidebarPlain API_AVAILABLE(ios(18.0), macCatalyst(18.0)),
} API_AVAILABLE(ios(18.0), macCatalyst(18.0));

/// Whether content may use extended brightness right now.
typedef NS_ENUM(NSInteger, UIHDRHeadroomUsageLimit) {
    /// Not given.
    UIHDRHeadroomUsageLimitUnspecified = -1,
    /// The limit applies.
    UIHDRHeadroomUsageLimitActive,
    /// No limit.
    UIHDRHeadroomUsageLimitInactive,
};

/// The size of text the user prefers, as a string.
typedef NSString *UIContentSizeCategory NS_TYPED_ENUM;

/// No preference given.
extern UIContentSizeCategory const UIContentSizeCategoryUnspecified API_AVAILABLE(ios(10.0), macCatalyst(13.1));
/// The ordinary sizes, smallest first.
extern UIContentSizeCategory const UIContentSizeCategoryExtraSmall API_AVAILABLE(ios(7.0), macCatalyst(13.1));
extern UIContentSizeCategory const UIContentSizeCategorySmall API_AVAILABLE(ios(7.0), macCatalyst(13.1));
extern UIContentSizeCategory const UIContentSizeCategoryMedium API_AVAILABLE(ios(7.0), macCatalyst(13.1));
extern UIContentSizeCategory const UIContentSizeCategoryLarge API_AVAILABLE(ios(7.0), macCatalyst(13.1));
extern UIContentSizeCategory const UIContentSizeCategoryExtraLarge API_AVAILABLE(ios(7.0), macCatalyst(13.1));
extern UIContentSizeCategory const UIContentSizeCategoryExtraExtraLarge API_AVAILABLE(ios(7.0), macCatalyst(13.1));
extern UIContentSizeCategory const UIContentSizeCategoryExtraExtraExtraLarge API_AVAILABLE(ios(7.0), macCatalyst(13.1));
/// The larger accessibility sizes, smallest first.
extern UIContentSizeCategory const UIContentSizeCategoryAccessibilityMedium API_AVAILABLE(ios(7.0), macCatalyst(13.1));
extern UIContentSizeCategory const UIContentSizeCategoryAccessibilityLarge API_AVAILABLE(ios(7.0), macCatalyst(13.1));
extern UIContentSizeCategory const UIContentSizeCategoryAccessibilityExtraLarge API_AVAILABLE(ios(7.0), macCatalyst(13.1));
extern UIContentSizeCategory const UIContentSizeCategoryAccessibilityExtraExtraLarge API_AVAILABLE(ios(7.0), macCatalyst(13.1));
extern UIContentSizeCategory const UIContentSizeCategoryAccessibilityExtraExtraExtraLarge API_AVAILABLE(ios(7.0), macCatalyst(13.1));

/// Whether a category is one of the accessibility sizes.
extern BOOL UIContentSizeCategoryIsAccessibilityCategory(UIContentSizeCategory category) NS_REFINED_FOR_SWIFT API_AVAILABLE(ios(11.0), macCatalyst(13.1));
/// Orders two categories by size.
extern NSComparisonResult UIContentSizeCategoryCompareToCategory(UIContentSizeCategory lhs, UIContentSizeCategory rhs) NS_REFINED_FOR_SWIFT API_AVAILABLE(ios(11.0), macCatalyst(13.1));

NS_ASSUME_NONNULL_END
