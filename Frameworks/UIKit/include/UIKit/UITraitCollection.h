#pragma once
#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/UIInterface.h>
#import <UIKit/UITrait.h>

NS_ASSUME_NONNULL_BEGIN

@class UITraitCollection, UIImageConfiguration;

/// A class that stands for a trait: its identity, its name, and whether a
/// change of it changes how colors look. Each member is optional; a trait
/// without an identifier is known by its class name.
NS_SWIFT_UI_ACTOR
API_AVAILABLE(ios(17.0), macCatalyst(17.0))
NS_REFINED_FOR_SWIFT
@protocol UITraitDefinition
@optional
/// The trait's identity, unique among traits.
@property (nonatomic, class, readonly) NSString *identifier API_AVAILABLE(ios(17.0), macCatalyst(17.0));
/// The trait's name, for descriptions.
@property (nonatomic, class, readonly) NSString *name API_AVAILABLE(ios(17.0), macCatalyst(17.0));
/// Whether dynamic colors may resolve differently when the trait changes.
@property (nonatomic, class, readonly) BOOL affectsColorAppearance API_AVAILABLE(ios(17.0), macCatalyst(17.0));
@end

/// A trait whose value is a number.
NS_SWIFT_UI_ACTOR
API_AVAILABLE(ios(17.0), macCatalyst(17.0))
NS_REFINED_FOR_SWIFT
@protocol UICGFloatTraitDefinition <UITraitDefinition>
/// The value of the trait where none is given.
@property (nonatomic, class, readonly) CGFloat defaultValue API_AVAILABLE(ios(17.0), macCatalyst(17.0));
@end

/// A trait whose value is a whole number.
NS_SWIFT_UI_ACTOR
API_AVAILABLE(ios(17.0), macCatalyst(17.0))
NS_REFINED_FOR_SWIFT
@protocol UINSIntegerTraitDefinition <UITraitDefinition>
/// The value of the trait where none is given.
@property (nonatomic, class, readonly) NSInteger defaultValue API_AVAILABLE(ios(17.0), macCatalyst(17.0));
@end

/// A trait whose value is an object.
NS_SWIFT_UI_ACTOR
API_AVAILABLE(ios(17.0), macCatalyst(17.0))
NS_REFINED_FOR_SWIFT
@protocol UIObjectTraitDefinition <UITraitDefinition>
/// The value of the trait where none is given.
@property (nonatomic, class, readonly, nullable) __kindof id<NSObject> defaultValue API_AVAILABLE(ios(17.0), macCatalyst(17.0));
@end

/// The trait of the device's kind of interface.
API_AVAILABLE(ios(17.0), macCatalyst(17.0))
NS_REFINED_FOR_SWIFT
@interface UITraitUserInterfaceIdiom : NSObject <UINSIntegerTraitDefinition>
@end

/// The trait of light or dark appearance.
API_AVAILABLE(ios(17.0), macCatalyst(17.0))
NS_REFINED_FOR_SWIFT
@interface UITraitUserInterfaceStyle : NSObject <UINSIntegerTraitDefinition>
@end

/// The trait of the layout direction.
API_AVAILABLE(ios(17.0), macCatalyst(17.0))
NS_REFINED_FOR_SWIFT
@interface UITraitLayoutDirection : NSObject <UINSIntegerTraitDefinition>
@end

/// The trait of pixels in a point.
API_AVAILABLE(ios(17.0), macCatalyst(17.0))
NS_REFINED_FOR_SWIFT
@interface UITraitDisplayScale : NSObject <UICGFloatTraitDefinition>
@end

/// The trait of room across.
API_AVAILABLE(ios(17.0), macCatalyst(17.0))
NS_REFINED_FOR_SWIFT
@interface UITraitHorizontalSizeClass : NSObject <UINSIntegerTraitDefinition>
@end

/// The trait of room down.
API_AVAILABLE(ios(17.0), macCatalyst(17.0))
NS_REFINED_FOR_SWIFT
@interface UITraitVerticalSizeClass : NSObject <UINSIntegerTraitDefinition>
@end

/// The trait of whether pressure is sensed.
API_AVAILABLE(ios(17.0), macCatalyst(17.0))
NS_REFINED_FOR_SWIFT
@interface UITraitForceTouchCapability : NSObject <UINSIntegerTraitDefinition>
@end

/// The trait of the text size preferred.
API_AVAILABLE(ios(17.0), macCatalyst(17.0))
NS_REFINED_FOR_SWIFT
@interface UITraitPreferredContentSizeCategory : NSObject <UIObjectTraitDefinition>
@end

/// The trait of the display's color range.
API_AVAILABLE(ios(17.0), macCatalyst(17.0))
NS_REFINED_FOR_SWIFT
@interface UITraitDisplayGamut : NSObject <UINSIntegerTraitDefinition>
@end

/// The trait of the contrast asked for.
API_AVAILABLE(ios(17.0), macCatalyst(17.0))
NS_REFINED_FOR_SWIFT
@interface UITraitAccessibilityContrast : NSObject <UINSIntegerTraitDefinition>
@end

/// The trait of base or elevated content.
API_AVAILABLE(ios(17.0), macCatalyst(17.0))
NS_REFINED_FOR_SWIFT
@interface UITraitUserInterfaceLevel : NSObject <UINSIntegerTraitDefinition>
@end

/// The trait of whether bold text is asked for.
API_AVAILABLE(ios(17.0), macCatalyst(17.0))
NS_REFINED_FOR_SWIFT
@interface UITraitLegibilityWeight : NSObject <UINSIntegerTraitDefinition>
@end

/// The trait of whether the window is in front.
API_AVAILABLE(ios(17.0), macCatalyst(17.0))
NS_REFINED_FOR_SWIFT
@interface UITraitActiveAppearance : NSObject <UINSIntegerTraitDefinition>
@end

/// The trait of the Mac toolbar's item size.
API_AVAILABLE(ios(17.0), macCatalyst(17.0))
NS_REFINED_FOR_SWIFT
@interface UITraitToolbarItemPresentationSize : NSObject <UINSIntegerTraitDefinition>
@end

/// The trait of how bright images may be.
API_AVAILABLE(ios(17.0), macCatalyst(17.0))
NS_REFINED_FOR_SWIFT
@interface UITraitImageDynamicRange : NSObject <UINSIntegerTraitDefinition>
@end

/// The trait of the language text is set in.
API_AVAILABLE(ios(17.0), macCatalyst(17.0))
NS_REFINED_FOR_SWIFT
@interface UITraitTypesettingLanguage : NSObject <UIObjectTraitDefinition>
@end

/// The trait of whether the screen is captured.
NS_REFINED_FOR_SWIFT
API_AVAILABLE(ios(17.0), macCatalyst(17.0))
NS_REFINED_FOR_SWIFT
@interface UITraitSceneCaptureState : NSObject <UINSIntegerTraitDefinition>
@end

/// The trait of whether extended brightness is limited.
NS_REFINED_FOR_SWIFT
API_AVAILABLE(ios(26.0), macCatalyst(26.0))
NS_REFINED_FOR_SWIFT
@interface UITraitHDRHeadroomUsageLimit : NSObject <UINSIntegerTraitDefinition>
@end

/// The trait of whether natural alignment follows the writing direction.
API_AVAILABLE(ios(26.0), macCatalyst(26.0))
NS_REFINED_FOR_SWIFT
@interface UITraitResolvesNaturalAlignmentWithBaseWritingDirection : NSObject <UIObjectTraitDefinition>
@end

/// The trait of whether the system asks apps to use less.
NS_REFINED_FOR_SWIFT
API_AVAILABLE(ios(27.0), macCatalyst(27.0))
NS_REFINED_FOR_SWIFT
@interface UITraitSystemPrefersReducedResourceUsage : NSObject <UINSIntegerTraitDefinition>
@end

// Declared in UITabAccessory.h and UISystemPickers.h, which import this header.
typedef NS_ENUM(NSInteger, UITabAccessoryEnvironment);
typedef NS_ENUM(NSInteger, UISplitViewControllerLayoutEnvironment);

/// Trait values that can be changed, as a block building a collection sees
/// them, or as the overrides of an environment.
NS_SWIFT_UI_ACTOR
API_AVAILABLE(ios(17.0), macCatalyst(17.0))
NS_REFINED_FOR_SWIFT
@protocol UIMutableTraits <NSObject>
/// Reads and writes the value of any trait.
- (void)setCGFloatValue:(CGFloat)value forTrait:(UICGFloatTrait)trait API_AVAILABLE(ios(17.0), macCatalyst(17.0));
- (CGFloat)valueForCGFloatTrait:(UICGFloatTrait)trait API_AVAILABLE(ios(17.0), macCatalyst(17.0));
- (void)setNSIntegerValue:(NSInteger)value forTrait:(UINSIntegerTrait)trait API_AVAILABLE(ios(17.0), macCatalyst(17.0));
- (NSInteger)valueForNSIntegerTrait:(UINSIntegerTrait)trait API_AVAILABLE(ios(17.0), macCatalyst(17.0));
- (void)setObject:(nullable id<NSObject>)object forTrait:(UIObjectTrait)trait API_AVAILABLE(ios(17.0), macCatalyst(17.0));
- (nullable __kindof id<NSObject>)objectForTrait:(UIObjectTrait)trait API_AVAILABLE(ios(17.0), macCatalyst(17.0));
/// The built-in traits.
@property (nonatomic) UIUserInterfaceIdiom userInterfaceIdiom API_AVAILABLE(ios(17.0), macCatalyst(17.0));
@property (nonatomic) UIUserInterfaceStyle userInterfaceStyle API_AVAILABLE(ios(17.0), macCatalyst(17.0));
@property (nonatomic) UITraitEnvironmentLayoutDirection layoutDirection API_AVAILABLE(ios(17.0), macCatalyst(17.0));
@property (nonatomic) CGFloat displayScale API_AVAILABLE(ios(17.0), macCatalyst(17.0));
@property (nonatomic) UIUserInterfaceSizeClass horizontalSizeClass API_AVAILABLE(ios(17.0), macCatalyst(17.0));
@property (nonatomic) UIUserInterfaceSizeClass verticalSizeClass API_AVAILABLE(ios(17.0), macCatalyst(17.0));
@property (nonatomic) UIForceTouchCapability forceTouchCapability API_AVAILABLE(ios(17.0), macCatalyst(17.0));
@property (nonatomic, copy) UIContentSizeCategory preferredContentSizeCategory API_AVAILABLE(ios(17.0), macCatalyst(17.0));
@property (nonatomic) UIDisplayGamut displayGamut API_AVAILABLE(ios(17.0), macCatalyst(17.0));
@property (nonatomic) UIAccessibilityContrast accessibilityContrast API_AVAILABLE(ios(17.0), macCatalyst(17.0));
@property (nonatomic) UIUserInterfaceLevel userInterfaceLevel API_AVAILABLE(ios(17.0), macCatalyst(17.0));
@property (nonatomic) UILegibilityWeight legibilityWeight API_AVAILABLE(ios(17.0), macCatalyst(17.0));
@property (nonatomic) UIUserInterfaceActiveAppearance activeAppearance API_AVAILABLE(ios(17.0), macCatalyst(17.0));
@property (nonatomic) UINSToolbarItemPresentationSize toolbarItemPresentationSize API_AVAILABLE(ios(17.0), macCatalyst(17.0));
@property (nonatomic) UIImageDynamicRange imageDynamicRange API_AVAILABLE(ios(17.0), macCatalyst(17.0));
@property (nonatomic) UISceneCaptureState sceneCaptureState API_AVAILABLE(ios(17.0), macCatalyst(17.0));
@property (nonatomic, copy) NSString *typesettingLanguage API_AVAILABLE(ios(17.0), macCatalyst(17.0));
@property (nonatomic) UIListEnvironment listEnvironment API_AVAILABLE(ios(18.0), macCatalyst(18.0));
@property (nonatomic) BOOL resolvesNaturalAlignmentWithBaseWritingDirection API_AVAILABLE(ios(26.0), macCatalyst(26.0));
@property (nonatomic) BOOL systemPrefersReducedResourceUsage API_AVAILABLE(ios(27.0), macCatalyst(27.0));
@property (nonatomic) UITabAccessoryEnvironment tabAccessoryEnvironment API_AVAILABLE(ios(26.0), macCatalyst(26.0)) API_UNAVAILABLE(visionos, tvos, watchos);
@property (nonatomic) UISplitViewControllerLayoutEnvironment splitViewControllerLayoutEnvironment API_AVAILABLE(ios(26.0), macCatalyst(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos);
@end

/// The block that sets the values of a new trait collection.
typedef void (^UITraitMutations)(id<UIMutableTraits> mutableTraits) API_AVAILABLE(ios(17.0), macCatalyst(17.0));

/// An immutable set of trait values. A trait that was not given a value
/// reads as its default, and laying collections over each other lets later
/// values win.
API_AVAILABLE(ios(8.0), macCatalyst(13.1))
@interface UITraitCollection : NSObject <NSCopying>

/// A collection with no values.
- (instancetype)init NS_DESIGNATED_INITIALIZER API_AVAILABLE(ios(8.0), macCatalyst(13.1));

/// Whether every value `trait` gives is the same here.
- (BOOL)containsTraitsInCollection:(nullable UITraitCollection *)trait API_DEPRECATED("", ios(8.0, 17.0), macCatalyst(13.1, 17.0));
/// The collections laid over each other, later values winning.
+ (UITraitCollection *)traitCollectionWithTraitsFromCollections:(NSArray<UITraitCollection *> *)traitCollections NS_SWIFT_NAME(traitCollection(traitsFrom:)) API_DEPRECATED("", ios(8.0, 17.0), macCatalyst(13.1, 17.0));

/// Collections of one value each, and the values of the built-in traits.
+ (UITraitCollection *)traitCollectionWithUserInterfaceIdiom:(UIUserInterfaceIdiom)idiom NS_SWIFT_NAME(traitCollection(userInterfaceIdiom:)) API_AVAILABLE(ios(8.0), macCatalyst(13.1));
@property (nonatomic, readonly) UIUserInterfaceIdiom userInterfaceIdiom API_AVAILABLE(ios(8.0), macCatalyst(13.1));
+ (UITraitCollection *)traitCollectionWithUserInterfaceStyle:(UIUserInterfaceStyle)userInterfaceStyle NS_SWIFT_NAME(traitCollection(userInterfaceStyle:)) API_AVAILABLE(ios(12.0), macCatalyst(13.1));
@property (nonatomic, readonly) UIUserInterfaceStyle userInterfaceStyle API_AVAILABLE(ios(12.0), macCatalyst(13.1));
+ (UITraitCollection *)traitCollectionWithLayoutDirection:(UITraitEnvironmentLayoutDirection)layoutDirection NS_SWIFT_NAME(traitCollection(layoutDirection:)) API_AVAILABLE(ios(10.0), macCatalyst(13.1));
@property (nonatomic, readonly) UITraitEnvironmentLayoutDirection layoutDirection API_AVAILABLE(ios(10.0), macCatalyst(13.1));
+ (UITraitCollection *)traitCollectionWithDisplayScale:(CGFloat)scale NS_SWIFT_NAME(traitCollection(displayScale:)) API_AVAILABLE(ios(8.0), macCatalyst(13.1));
@property (nonatomic, readonly) CGFloat displayScale API_AVAILABLE(ios(8.0), macCatalyst(13.1));
+ (UITraitCollection *)traitCollectionWithHorizontalSizeClass:(UIUserInterfaceSizeClass)horizontalSizeClass NS_SWIFT_NAME(traitCollection(horizontalSizeClass:)) API_AVAILABLE(ios(8.0), macCatalyst(13.1));
@property (nonatomic, readonly) UIUserInterfaceSizeClass horizontalSizeClass API_AVAILABLE(ios(8.0), macCatalyst(13.1));
+ (UITraitCollection *)traitCollectionWithVerticalSizeClass:(UIUserInterfaceSizeClass)verticalSizeClass NS_SWIFT_NAME(traitCollection(verticalSizeClass:)) API_AVAILABLE(ios(8.0), macCatalyst(13.1));
@property (nonatomic, readonly) UIUserInterfaceSizeClass verticalSizeClass API_AVAILABLE(ios(8.0), macCatalyst(13.1));
+ (UITraitCollection *)traitCollectionWithForceTouchCapability:(UIForceTouchCapability)capability NS_SWIFT_NAME(traitCollection(forceTouchCapability:)) API_AVAILABLE(ios(9.0), macCatalyst(13.1));
@property (nonatomic, readonly) UIForceTouchCapability forceTouchCapability API_AVAILABLE(ios(9.0), macCatalyst(13.1));
+ (UITraitCollection *)traitCollectionWithPreferredContentSizeCategory:(UIContentSizeCategory)preferredContentSizeCategory NS_SWIFT_NAME(traitCollection(preferredContentSizeCategory:)) API_AVAILABLE(ios(10.0), macCatalyst(13.1));
@property (nonatomic, copy, readonly) UIContentSizeCategory preferredContentSizeCategory API_AVAILABLE(ios(10.0), macCatalyst(13.1));
+ (UITraitCollection *)traitCollectionWithDisplayGamut:(UIDisplayGamut)displayGamut NS_SWIFT_NAME(traitCollection(displayGamut:)) API_AVAILABLE(ios(10.0), macCatalyst(13.1));
@property (nonatomic, readonly) UIDisplayGamut displayGamut API_AVAILABLE(ios(10.0), macCatalyst(13.1));
+ (UITraitCollection *)traitCollectionWithAccessibilityContrast:(UIAccessibilityContrast)accessibilityContrast NS_SWIFT_NAME(traitCollection(accessibilityContrast:)) API_AVAILABLE(ios(13.0), macCatalyst(13.1));
@property (nonatomic, readonly) UIAccessibilityContrast accessibilityContrast API_AVAILABLE(ios(13.0), macCatalyst(13.1));
+ (UITraitCollection *)traitCollectionWithUserInterfaceLevel:(UIUserInterfaceLevel)userInterfaceLevel NS_SWIFT_NAME(traitCollection(userInterfaceLevel:)) API_AVAILABLE(ios(13.0), macCatalyst(13.1));
@property (nonatomic, readonly) UIUserInterfaceLevel userInterfaceLevel API_AVAILABLE(ios(13.0), macCatalyst(13.1));
+ (UITraitCollection *)traitCollectionWithLegibilityWeight:(UILegibilityWeight)legibilityWeight NS_SWIFT_NAME(traitCollection(legibilityWeight:)) API_AVAILABLE(ios(13.0), macCatalyst(13.1));
@property (nonatomic, readonly) UILegibilityWeight legibilityWeight API_AVAILABLE(ios(13.0), macCatalyst(13.1));
+ (UITraitCollection *)traitCollectionWithActiveAppearance:(UIUserInterfaceActiveAppearance)userInterfaceActiveAppearance NS_SWIFT_NAME(traitCollection(activeAppearance:)) API_AVAILABLE(ios(14.0), macCatalyst(14.0));
@property (nonatomic, readonly) UIUserInterfaceActiveAppearance activeAppearance API_AVAILABLE(ios(14.0), macCatalyst(14.0));
+ (UITraitCollection *)traitCollectionWithToolbarItemPresentationSize:(UINSToolbarItemPresentationSize)toolbarItemPresentationSize NS_SWIFT_NAME(traitCollection(toolbarItemPresentationSize:)) API_AVAILABLE(ios(8.0), macCatalyst(16.0));
@property (nonatomic, readonly) UINSToolbarItemPresentationSize toolbarItemPresentationSize API_AVAILABLE(ios(8.0), macCatalyst(16.0));
+ (UITraitCollection *)traitCollectionWithImageDynamicRange:(UIImageDynamicRange)imageDynamicRange NS_SWIFT_NAME(traitCollection(imageDynamicRange:)) API_AVAILABLE(ios(17.0), macCatalyst(17.0));
@property (nonatomic, readonly) UIImageDynamicRange imageDynamicRange API_AVAILABLE(ios(17.0), macCatalyst(17.0));
+ (UITraitCollection *)traitCollectionWithTypesettingLanguage:(NSString *)language NS_SWIFT_NAME(__traitCollection(typesettingLanguage:)) API_AVAILABLE(ios(17.0), macCatalyst(17.0));
@property (nonatomic, readonly) NSString *typesettingLanguage NS_REFINED_FOR_SWIFT API_AVAILABLE(ios(17.0), macCatalyst(17.0));
+ (UITraitCollection *)traitCollectionWithSceneCaptureState:(UISceneCaptureState)sceneCaptureState NS_SWIFT_NAME(traitCollection(sceneCaptureState:)) API_AVAILABLE(ios(17.0), macCatalyst(17.0));
@property (nonatomic, readonly) UISceneCaptureState sceneCaptureState API_AVAILABLE(ios(17.0), macCatalyst(17.0));
+ (UITraitCollection *)traitCollectionWithListEnvironment:(UIListEnvironment)listEnvironment NS_SWIFT_NAME(traitCollection(listEnvironment:)) API_AVAILABLE(ios(18.0), macCatalyst(18.0));
@property (nonatomic, readonly) UIListEnvironment listEnvironment API_AVAILABLE(ios(18.0), macCatalyst(18.0));
@property (nonatomic, readonly) UIHDRHeadroomUsageLimit hdrHeadroomUsageLimit API_AVAILABLE(ios(26.0), macCatalyst(26.0));
+ (UITraitCollection *)traitCollectionWithHDRHeadroomUsageLimit:(UIHDRHeadroomUsageLimit)hdrHeadroomUsageLimit NS_SWIFT_NAME(traitCollection(hdrHeadroomUsageLimit:)) API_AVAILABLE(ios(26.0), macCatalyst(26.0));
+ (UITraitCollection *)traitCollectionWithResolvesNaturalAlignmentWithBaseWritingDirection:(BOOL)resolvesNaturalAlignmentWithBaseWritingDirection NS_SWIFT_NAME(__traitCollection(resolvesNaturalAlignmentWithBaseWritingDirection:)) API_AVAILABLE(ios(26.0), macCatalyst(26.0));
@property (nonatomic, readonly) BOOL resolvesNaturalAlignmentWithBaseWritingDirection NS_REFINED_FOR_SWIFT API_AVAILABLE(ios(26.0), macCatalyst(26.0));
+ (UITraitCollection *)traitCollectionWithSystemPrefersReducedResourceUsage:(BOOL)systemPrefersReducedResourceUsage NS_SWIFT_NAME(__traitCollection(systemPrefersReducedResourceUsage:)) API_AVAILABLE(ios(27.0), macCatalyst(27.0));
@property (nonatomic, readonly) BOOL systemPrefersReducedResourceUsage NS_REFINED_FOR_SWIFT API_AVAILABLE(ios(27.0), macCatalyst(27.0));

/// A collection of the values a block sets.
+ (UITraitCollection *)traitCollectionWithTraits:(NS_NOESCAPE UITraitMutations)mutations NS_SWIFT_NAME(__traitCollection(mutations:)) API_AVAILABLE(ios(17.0), macCatalyst(17.0));
/// A copy with the values a block sets laid over this one's.
- (UITraitCollection *)traitCollectionByModifyingTraits:(NS_NOESCAPE UITraitMutations)mutations NS_REFINED_FOR_SWIFT API_AVAILABLE(ios(17.0), macCatalyst(17.0));
/// Collections of one value of any trait, copies with one value replaced,
/// and the value of any trait.
+ (UITraitCollection *)traitCollectionWithCGFloatValue:(CGFloat)value forTrait:(UICGFloatTrait)trait NS_SWIFT_NAME(__traitCollection(cgFloatValue:forTrait:)) API_AVAILABLE(ios(17.0), macCatalyst(17.0));
- (UITraitCollection *)traitCollectionByReplacingCGFloatValue:(CGFloat)value forTrait:(UICGFloatTrait)trait NS_REFINED_FOR_SWIFT API_AVAILABLE(ios(17.0), macCatalyst(17.0));
- (CGFloat)valueForCGFloatTrait:(UICGFloatTrait)trait NS_REFINED_FOR_SWIFT API_AVAILABLE(ios(17.0), macCatalyst(17.0));
+ (UITraitCollection *)traitCollectionWithNSIntegerValue:(NSInteger)value forTrait:(UINSIntegerTrait)trait NS_SWIFT_NAME(__traitCollection(nsIntegerValue:forTrait:)) API_AVAILABLE(ios(17.0), macCatalyst(17.0));
- (UITraitCollection *)traitCollectionByReplacingNSIntegerValue:(NSInteger)value forTrait:(UINSIntegerTrait)trait NS_REFINED_FOR_SWIFT API_AVAILABLE(ios(17.0), macCatalyst(17.0));
- (NSInteger)valueForNSIntegerTrait:(UINSIntegerTrait)trait NS_REFINED_FOR_SWIFT API_AVAILABLE(ios(17.0), macCatalyst(17.0));
+ (UITraitCollection *)traitCollectionWithObject:(nullable id<NSObject>)object forTrait:(UIObjectTrait)trait NS_SWIFT_NAME(__traitCollection(object:forTrait:)) API_AVAILABLE(ios(17.0), macCatalyst(17.0));
- (UITraitCollection *)traitCollectionByReplacingObject:(nullable id<NSObject>)object forTrait:(UIObjectTrait)trait NS_REFINED_FOR_SWIFT API_AVAILABLE(ios(17.0), macCatalyst(17.0));
- (nullable __kindof id<NSObject>)objectForTrait:(UIObjectTrait)trait NS_REFINED_FOR_SWIFT API_AVAILABLE(ios(17.0), macCatalyst(17.0));
/// The traits whose values differ from another collection's.
- (NSSet<UITrait> *)changedTraitsFromTraitCollection:(nullable UITraitCollection *)traitCollection NS_REFINED_FOR_SWIFT API_AVAILABLE(ios(17.0), macCatalyst(17.0));
/// The built-in traits that can change how colors look, and which image an asset gives.
@property (nonatomic, readonly, class) NSArray<UITrait> *systemTraitsAffectingColorAppearance NS_REFINED_FOR_SWIFT API_AVAILABLE(ios(17.0), macCatalyst(17.0));
@property (nonatomic, readonly, class) NSArray<UITrait> *systemTraitsAffectingImageLookup NS_REFINED_FOR_SWIFT API_AVAILABLE(ios(17.0), macCatalyst(17.0));

/// The collection dynamic colors and images resolve against on this thread.
@property (class, nonatomic, strong) UITraitCollection *currentTraitCollection NS_SWIFT_NAME(current) API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// Runs a block with this collection current.
- (void)performAsCurrentTraitCollection:(void (NS_NOESCAPE ^)(void))actions NS_SWIFT_NAME(performAsCurrent(_:)) API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// Whether a dynamic color could look different under the other collection.
- (BOOL)hasDifferentColorAppearanceComparedToTraitCollection:(nullable UITraitCollection *)traitCollection NS_SWIFT_NAME(hasDifferentColorAppearance(comparedTo:)) API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// An image configuration holding this collection.
@property (nonatomic, strong, readonly) UIImageConfiguration *imageConfiguration API_AVAILABLE(ios(13.0), macCatalyst(13.1));

@end

/// An object that has traits and hears when they change.
NS_SWIFT_UI_ACTOR
@protocol UITraitEnvironment <NSObject>
/// The object's traits.
@property (nonatomic, readonly) UITraitCollection *traitCollection API_AVAILABLE(ios(8.0), macCatalyst(13.1));
/// Called after the traits changed.
- (void)traitCollectionDidChange:(nullable UITraitCollection *)previousTraitCollection API_DEPRECATED("", ios(8.0, 17.0), macCatalyst(13.1, 17.0));
@end

/// A registration for trait changes, used to end it.
NS_SWIFT_UI_ACTOR
API_AVAILABLE(ios(17.0), macCatalyst(17.0))
@protocol UITraitChangeRegistration <NSObject, NSCopying>
@end

/// What is called when registered traits change: the environment and its
/// traits before the change.
typedef void (^UITraitChangeHandler)(__kindof id<UITraitEnvironment> traitEnvironment, UITraitCollection *previousCollection) API_AVAILABLE(ios(17.0), macCatalyst(17.0));

/// The trait values an environment sets for itself and what it contains.
NS_SWIFT_UI_ACTOR
API_AVAILABLE(ios(17.0), macCatalyst(17.0))
NS_REFINED_FOR_SWIFT
@protocol UITraitOverrides <UIMutableTraits>
/// Whether a value is set for the trait.
- (BOOL)containsTrait:(UITrait)trait API_AVAILABLE(ios(17.0), macCatalyst(17.0));
/// Removes the value set for the trait.
- (void)removeTrait:(UITrait)trait API_AVAILABLE(ios(17.0), macCatalyst(17.0));
@end

/// An object that calls back when some of its traits change.
NS_SWIFT_UI_ACTOR
API_AVAILABLE(ios(17.0), macCatalyst(17.0))
NS_REFINED_FOR_SWIFT
@protocol UITraitChangeObservable
/// Calls a block, a target's action, or the object's own action, after any
/// of the traits changes.
- (id<UITraitChangeRegistration>)registerForTraitChanges:(NSArray<UITrait> *)traits withHandler:(UITraitChangeHandler)handler NS_SWIFT_NAME(__registerForTraitChanges(_:withHandler:)) API_AVAILABLE(ios(17.0), macCatalyst(17.0));
- (id<UITraitChangeRegistration>)registerForTraitChanges:(NSArray<UITrait> *)traits withTarget:(id)target action:(SEL)action NS_SWIFT_NAME(__registerForTraitChanges(_:withTarget:action:)) API_AVAILABLE(ios(17.0), macCatalyst(17.0));
- (id<UITraitChangeRegistration>)registerForTraitChanges:(NSArray<UITrait> *)traits withAction:(SEL)action NS_SWIFT_NAME(__registerForTraitChanges(_:withAction:)) API_AVAILABLE(ios(17.0), macCatalyst(17.0));
/// Ends a registration.
- (void)unregisterForTraitChanges:(id<UITraitChangeRegistration>)registration NS_SWIFT_NAME(__unregisterForTraitChanges(_:)) API_AVAILABLE(ios(17.0), macCatalyst(17.0));
@end

NS_ASSUME_NONNULL_END
