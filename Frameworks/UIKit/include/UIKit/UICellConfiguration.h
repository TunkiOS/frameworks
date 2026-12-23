#import <Foundation/Foundation.h>
#import <UIKit/UICollectionViewCell.h>
#import <UIKit/UITableViewCell.h>
#import <UIKit/UITableViewHeaderFooterView.h>
#import <UIKit/UIContentConfiguration.h>
#import <UIKit/UIViewConfigurationState.h>
#import <UIKit/UIListContentConfiguration.h>
#import <UIKit/UIBackgroundConfiguration.h>

NS_ASSUME_NONNULL_BEGIN

@class UICellAccessory, UILayoutGuide;

/// A block that configures a collection view cell for a state.
typedef void (^UICollectionViewCellConfigurationUpdateHandler)(__kindof UICollectionViewCell *cell, UICellConfigurationState *state) API_AVAILABLE(ios(15.0), tvos(15.0)) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT;
/// A block that configures a table cell for a state.
typedef void (^UITableViewCellConfigurationUpdateHandler)(__kindof UITableViewCell *cell, UICellConfigurationState *state) API_AVAILABLE(ios(15.0), tvos(15.0)) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT;
/// A block that configures a header or footer view for a state.
typedef void (^UITableViewHeaderFooterViewConfigurationUpdateHandler)(__kindof UITableViewHeaderFooterView *headerFooterView, UIViewConfigurationState *state) API_AVAILABLE(ios(15.0), tvos(15.0)) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT;

@interface UICollectionViewCell (UICollectionViewCellConfiguration)
/// The cell's current state.
@property (nonatomic, readonly) UICellConfigurationState *configurationState API_AVAILABLE(ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT;
/// Asks for the configuration to be updated for the current state before the next layout.
- (void)setNeedsUpdateConfiguration API_AVAILABLE(ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos);
/// Updates the configurations for a state and calls the update handler; subclasses override it.
- (void)updateConfigurationUsingState:(UICellConfigurationState *)state API_AVAILABLE(ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT;
/// A block called after each configuration update.
@property (nonatomic, copy, nullable) UICollectionViewCellConfigurationUpdateHandler configurationUpdateHandler API_AVAILABLE(ios(15.0), tvos(15.0)) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT;
/// The content; setting it puts the view it makes in place of the content view.
@property (nonatomic, copy, nullable) id<UIContentConfiguration> contentConfiguration API_AVAILABLE(ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT;
/// Whether the content is updated for each new state; YES by default.
@property (nonatomic) BOOL automaticallyUpdatesContentConfiguration API_AVAILABLE(ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos);
/// The background a cell of this kind starts from.
- (UIBackgroundConfiguration *)defaultBackgroundConfiguration API_AVAILABLE(ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT;
/// The background; setting it takes away the background view, and setting that takes this away.
@property (nonatomic, copy, nullable) UIBackgroundConfiguration *backgroundConfiguration API_AVAILABLE(ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT;
/// Whether the background is updated for each new state; YES by default.
@property (nonatomic) BOOL automaticallyUpdatesBackgroundConfiguration API_AVAILABLE(ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos);
@end

@interface UITableViewCell (UITableViewCellConfiguration)
/// The cell's current state.
@property (nonatomic, readonly) UICellConfigurationState *configurationState API_AVAILABLE(ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT;
/// Asks for the configuration to be updated for the current state before the next layout.
- (void)setNeedsUpdateConfiguration API_AVAILABLE(ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos);
/// Updates the configurations for a state and calls the update handler; subclasses override it.
- (void)updateConfigurationUsingState:(UICellConfigurationState *)state API_AVAILABLE(ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT;
/// A block called after each configuration update.
@property (nonatomic, copy, nullable) UITableViewCellConfigurationUpdateHandler configurationUpdateHandler API_AVAILABLE(ios(15.0), tvos(15.0)) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT;
/// The list content a cell of this style starts from.
- (UIListContentConfiguration *)defaultContentConfiguration API_AVAILABLE(ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT;
/// The content; setting it puts the view it makes in place of the content view and its labels.
@property (nonatomic, copy, nullable) id<UIContentConfiguration> contentConfiguration API_AVAILABLE(ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT;
/// Whether the content is updated for each new state; YES by default.
@property (nonatomic) BOOL automaticallyUpdatesContentConfiguration API_AVAILABLE(ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos);
/// The background a table cell starts from.
- (UIBackgroundConfiguration *)defaultBackgroundConfiguration API_AVAILABLE(ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT;
/// The background; setting it takes away the background view, and setting that takes this away.
@property (nonatomic, copy, nullable) UIBackgroundConfiguration *backgroundConfiguration API_AVAILABLE(ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT;
/// Whether the background is updated for each new state; YES by default.
@property (nonatomic) BOOL automaticallyUpdatesBackgroundConfiguration API_AVAILABLE(ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos);
@end

@interface UITableViewHeaderFooterView (UITableViewHeaderFooterViewConfiguration)
/// The view's current state.
@property (nonatomic, readonly) UIViewConfigurationState *configurationState API_AVAILABLE(ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT;
/// Asks for the configuration to be updated for the current state before the next layout.
- (void)setNeedsUpdateConfiguration API_AVAILABLE(ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos);
/// Updates the configurations for a state and calls the update handler; subclasses override it.
- (void)updateConfigurationUsingState:(UIViewConfigurationState *)state API_AVAILABLE(ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT;
/// A block called after each configuration update.
@property (nonatomic, copy, nullable) UITableViewHeaderFooterViewConfigurationUpdateHandler configurationUpdateHandler API_AVAILABLE(ios(15.0), tvos(15.0)) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT;
/// The list content a header starts from.
- (UIListContentConfiguration *)defaultContentConfiguration API_AVAILABLE(ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT;
/// The content; setting it puts the view it makes in place of the content view and its labels.
@property (nonatomic, copy, nullable) id<UIContentConfiguration> contentConfiguration API_AVAILABLE(ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT;
/// Whether the content is updated for each new state; YES by default.
@property (nonatomic) BOOL automaticallyUpdatesContentConfiguration API_AVAILABLE(ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos);
/// The background a header starts from.
- (UIBackgroundConfiguration *)defaultBackgroundConfiguration API_AVAILABLE(ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT;
/// The background; setting it takes away the background view, and setting that takes this away.
@property (nonatomic, copy, nullable) UIBackgroundConfiguration *backgroundConfiguration API_AVAILABLE(ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT;
/// Whether the background is updated for each new state; YES by default.
@property (nonatomic) BOOL automaticallyUpdatesBackgroundConfiguration API_AVAILABLE(ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos);
@end

/// A collection view cell for a list: list content, indentation and accessories.
API_AVAILABLE(ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UICollectionViewListCell : UICollectionViewCell
/// The list content a list cell starts from.
- (UIListContentConfiguration *)defaultContentConfiguration NS_REFINED_FOR_SWIFT;
/// How many levels the content is indented.
@property (nonatomic) NSInteger indentationLevel;
/// The width of a level of indentation; 10 by default.
@property (nonatomic) CGFloat indentationWidth;
/// Whether accessories are indented with the content; YES by default.
@property (nonatomic) BOOL indentsAccessories;
/// The accessories, kept in order; they are not drawn yet.
@property (nonatomic, copy) NSArray<UICellAccessory *> *accessories NS_REFINED_FOR_SWIFT;
/// A guide along the cell's bottom edge where its separator goes.
@property (nonatomic, readonly) UILayoutGuide *separatorLayoutGuide API_UNAVAILABLE(tvos);
@end

/// Background configurations made for a state.
@interface UIBackgroundConfiguration (UIBackgroundConfigurationStateUpdating)
/// The configuration as a cell in a state shows it, for the list styles; others are returned as they are.
- (instancetype)updatedConfigurationForState:(id<UIConfigurationState>)state API_AVAILABLE(ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos);
@end

NS_ASSUME_NONNULL_END
