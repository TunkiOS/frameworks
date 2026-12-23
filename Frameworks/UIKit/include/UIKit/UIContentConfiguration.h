#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@class UIView, UITraitCollection;
@protocol UIContentView;

/// The name of a state an app adds to a configuration state.
typedef NSString * UIConfigurationStateCustomKey NS_TYPED_EXTENSIBLE_ENUM API_AVAILABLE(ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos);

/// The state of a view that configurations update themselves for, such as selected or disabled.
API_AVAILABLE(ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR NS_REFINED_FOR_SWIFT
@protocol UIConfigurationState <NSObject, NSCopying, NSSecureCoding>
/// Makes a state with a trait collection.
- (instancetype)initWithTraitCollection:(UITraitCollection *)traitCollection;
/// The view's traits.
@property (nonatomic, strong) UITraitCollection *traitCollection;
/// The app's own state under a key, or nil.
- (nullable id)customStateForKey:(UIConfigurationStateCustomKey)key;
/// Sets the app's own state under a key; nil takes it away.
- (void)setCustomState:(nullable id)customState forKey:(UIConfigurationStateCustomKey)key;
/// The app's own state under a key, by subscript.
- (nullable id)objectForKeyedSubscript:(UIConfigurationStateCustomKey)key;
/// Sets the app's own state under a key, by subscript.
- (void)setObject:(nullable id)obj forKeyedSubscript:(UIConfigurationStateCustomKey)key;
@end

/// A description of a view's content that can make the view showing it.
API_AVAILABLE(ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR NS_REFINED_FOR_SWIFT
@protocol UIContentConfiguration <NSObject, NSCopying>
/// Makes a view showing this content.
- (__kindof UIView<UIContentView> *)makeContentView;
/// A copy adjusted for a state.
- (instancetype)updatedConfigurationForState:(id<UIConfigurationState>)state;
@end

/// A view made by a content configuration, showing it.
API_AVAILABLE(ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR NS_REFINED_FOR_SWIFT
@protocol UIContentView <NSObject>
/// The content shown.
@property (nonatomic, copy) id<UIContentConfiguration> configuration NS_REFINED_FOR_SWIFT;
@optional
/// Whether the view can show a configuration.
- (BOOL)supportsConfiguration:(id<UIContentConfiguration>)configuration API_AVAILABLE(ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT;
@end

NS_ASSUME_NONNULL_END
