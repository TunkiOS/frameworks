#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/UIGeometry.h>
#import <UIKit/UICollectionViewCompositionalLayout.h>

NS_ASSUME_NONNULL_BEGIN

@class UIColor, UISwipeActionsConfiguration, UIListSeparatorConfiguration, UIVisualEffect;

/// The look of a list.
typedef NS_ENUM(NSInteger, UICollectionLayoutListAppearance) {
    /// Rows from edge to edge.
    UICollectionLayoutListAppearancePlain,
    /// Sections apart, on a grouped background.
    UICollectionLayoutListAppearanceGrouped,
    /// Grouped sections inset from the edges.
    UICollectionLayoutListAppearanceInsetGrouped API_UNAVAILABLE(tvos),
    /// A sidebar's rows.
    UICollectionLayoutListAppearanceSidebar API_UNAVAILABLE(tvos),
    /// A sidebar's rows on a plain background.
    UICollectionLayoutListAppearanceSidebarPlain API_UNAVAILABLE(tvos),
} API_AVAILABLE(ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT;

/// Where a list's section headers come from.
typedef NS_ENUM(NSInteger, UICollectionLayoutListHeaderMode) {
    /// No headers.
    UICollectionLayoutListHeaderModeNone,
    /// Supplementary views of the section header kind.
    UICollectionLayoutListHeaderModeSupplementary,
    /// Each section's first item, shown as a header.
    UICollectionLayoutListHeaderModeFirstItemInSection,
} API_AVAILABLE(ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT;

/// Where a list's section footers come from.
typedef NS_ENUM(NSInteger, UICollectionLayoutListFooterMode) {
    /// No footers.
    UICollectionLayoutListFooterModeNone,
    /// Supplementary views of the section footer kind.
    UICollectionLayoutListFooterModeSupplementary,
} API_AVAILABLE(ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT;

/// A block giving the swipe actions of a row.
typedef UISwipeActionsConfiguration *_Nullable (^UICollectionLayoutListSwipeActionsConfigurationProvider)(NSIndexPath *indexPath) API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos) API_UNAVAILABLE(tvos) NS_REFINED_FOR_SWIFT;

/// A block giving a row's separators, from the section's.
typedef UIListSeparatorConfiguration *_Nonnull (^UICollectionLayoutListItemSeparatorHandler)(NSIndexPath *_Nonnull indexPath, UIListSeparatorConfiguration *_Nonnull sectionSeparatorConfiguration) API_AVAILABLE(ios(14.5)) API_UNAVAILABLE(watchos) API_UNAVAILABLE(tvos) NS_REFINED_FOR_SWIFT;

/// The parts of a list that size to their content across.
typedef NS_OPTIONS(NSUInteger, UICollectionLayoutListContentHuggingElements) {
    /// None.
    UICollectionLayoutListContentHuggingElementsNone = 0,
    /// The section headers.
    UICollectionLayoutListContentHuggingElementsSupplementaryHeader = 1 << 0
} API_AVAILABLE(ios(18.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT;

/// Whether a separator is shown.
typedef NS_ENUM(NSInteger, UIListSeparatorVisibility) {
    /// As the list decides.
    UIListSeparatorVisibilityAutomatic,
    /// Shown.
    UIListSeparatorVisibilityVisible,
    /// Hidden.
    UIListSeparatorVisibilityHidden
} API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT;

/// How a list's rows' separators look.
API_AVAILABLE(ios(14.5)) API_UNAVAILABLE(watchos) API_UNAVAILABLE(tvos) NS_SWIFT_UI_ACTOR NS_REFINED_FOR_SWIFT
@interface UIListSeparatorConfiguration : NSObject <NSCopying, NSSecureCoding>
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;
/// Separators as a list of an appearance shows them.
- (instancetype)initWithListAppearance:(UICollectionLayoutListAppearance)listAppearance NS_DESIGNATED_INITIALIZER;
/// Reads a configuration from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// Whether the separator above a row is shown.
@property (nonatomic) UIListSeparatorVisibility topSeparatorVisibility;
/// Whether the separator below a row is shown.
@property (nonatomic) UIListSeparatorVisibility bottomSeparatorVisibility;
/// The insets of the separator above a row; the leading and trailing are automatic at first.
@property (nonatomic) NSDirectionalEdgeInsets topSeparatorInsets;
/// The insets of the separator below a row; the leading and trailing are automatic at first.
@property (nonatomic) NSDirectionalEdgeInsets bottomSeparatorInsets;
/// The separators' color.
@property (nonatomic, strong) UIColor *color;
/// The separators' color while several rows are selected.
@property (nonatomic, strong) UIColor *multipleSelectionColor;
/// An effect the separators are drawn with.
@property (nonatomic, copy, nullable) UIVisualEffect *visualEffect API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(watchos) API_UNAVAILABLE(tvos);
@end

/// What a list section is made from: an appearance, separators, headers, footers and swipe actions.
API_AVAILABLE(ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR NS_REFINED_FOR_SWIFT
@interface UICollectionLayoutListConfiguration : NSObject <NSCopying>
+ (instancetype)new NS_UNAVAILABLE;
- (instancetype)init NS_UNAVAILABLE;
/// A configuration of an appearance.
- (instancetype)initWithAppearance:(UICollectionLayoutListAppearance)appearance NS_DESIGNATED_INITIALIZER;
/// The look of the list.
@property (nonatomic, readonly) UICollectionLayoutListAppearance appearance;
/// Whether rows have separators; off for a sidebar.
@property (nonatomic) BOOL showsSeparators API_UNAVAILABLE(tvos);
/// How the separators look.
@property (nonatomic, copy) UIListSeparatorConfiguration *separatorConfiguration API_AVAILABLE(ios(14.5)) API_UNAVAILABLE(watchos) API_UNAVAILABLE(tvos);
/// A block giving each row's separators.
@property (nonatomic, copy, nullable) UICollectionLayoutListItemSeparatorHandler itemSeparatorHandler API_AVAILABLE(ios(14.5)) API_UNAVAILABLE(watchos) API_UNAVAILABLE(tvos);
/// The list's background; nil for the appearance's.
@property (nonatomic, nullable, strong) UIColor *backgroundColor;
/// A block giving the swipe actions at a row's leading edge.
@property (nonatomic, copy, nullable) UICollectionLayoutListSwipeActionsConfigurationProvider leadingSwipeActionsConfigurationProvider API_UNAVAILABLE(tvos);
/// A block giving the swipe actions at a row's trailing edge.
@property (nonatomic, copy, nullable) UICollectionLayoutListSwipeActionsConfigurationProvider trailingSwipeActionsConfigurationProvider API_UNAVAILABLE(tvos);
/// Where section headers come from.
@property (nonatomic) UICollectionLayoutListHeaderMode headerMode;
/// Where section footers come from.
@property (nonatomic) UICollectionLayoutListFooterMode footerMode;
/// The space above each header; a negative value for the appearance's.
@property (nonatomic) CGFloat headerTopPadding API_AVAILABLE(ios(15.0), tvos(15.0)) API_UNAVAILABLE(watchos);
/// The parts that size to their content across.
@property (nonatomic) UICollectionLayoutListContentHuggingElements contentHuggingElements API_AVAILABLE(ios(18.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos);
@end

/// List sections.
@interface NSCollectionLayoutSection (UICollectionLayoutListSectionFactories)
/// A section laid out as a list: full-width rows, measured, with the appearance's insets, headers and footers.
+ (instancetype)sectionWithListConfiguration:(UICollectionLayoutListConfiguration *)configuration layoutEnvironment:(id<NSCollectionLayoutEnvironment>)layoutEnvironment API_AVAILABLE(ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT;
@end

/// Filling in list sections.
@interface NSCollectionLayoutSection (UICollectionLayoutListSection)
/// Gives a section made by the class factory the list's group, insets and boundary items.
- (void)_compatApplyListConfiguration:(UICollectionLayoutListConfiguration *)configuration layoutEnvironment:(id<NSCollectionLayoutEnvironment>)layoutEnvironment NS_SWIFT_NAME(_compatApplyListConfiguration(_:layoutEnvironment:));
@end

/// List layouts.
@interface UICollectionViewCompositionalLayout (UICollectionLayoutListSectionFactories)
/// A layout whose every section is a list section of the configuration.
+ (instancetype)layoutWithListConfiguration:(UICollectionLayoutListConfiguration *)configuration API_AVAILABLE(ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT;
@end

NS_ASSUME_NONNULL_END
