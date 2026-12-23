#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// An older name, for a title that has changed.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MKAnnotationCalloutInfoDidChangeNotification;
enum __attribute__((enum_extensibility(open))) MKAnnotationViewDragState : NSUInteger;
typedef enum MKAnnotationViewDragState MKAnnotationViewDragState;

/// Where the user is in dragging a view.
enum API_AVAILABLE(macos(10.9), ios(4.0)) API_UNAVAILABLE(tvos, watchos) MKAnnotationViewDragState : NSUInteger {
    /// They aren't.
    MKAnnotationViewDragStateNone = 0,
    /// They have begun.
    MKAnnotationViewDragStateStarting,
    /// They drag.
    MKAnnotationViewDragStateDragging,
    /// They have changed their mind.
    MKAnnotationViewDragStateCanceling,
    /// They have let go.
    MKAnnotationViewDragStateEnding
};
/// What to leave out first if there is no room, from 0 to 1000.
typedef float MKFeatureDisplayPriority __attribute__((swift_wrapper(struct))) API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0)) API_UNAVAILABLE(watchos);
/// Never left out.
static const MKFeatureDisplayPriority MKFeatureDisplayPriorityRequired API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0)) API_UNAVAILABLE(watchos) = 1000;
/// Left out late.
static const MKFeatureDisplayPriority MKFeatureDisplayPriorityDefaultHigh API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0)) API_UNAVAILABLE(watchos) = 750;
/// Left out early.
static const MKFeatureDisplayPriority MKFeatureDisplayPriorityDefaultLow API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0)) API_UNAVAILABLE(watchos) = 250;
/// What is in front, from 0 to 1000.
typedef float MKAnnotationViewZPriority __attribute__((swift_wrapper(struct))) API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0)) API_UNAVAILABLE(watchos);
/// In front of all.
static const MKAnnotationViewZPriority MKAnnotationViewZPriorityMax API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0)) API_UNAVAILABLE(watchos) = 1000;
/// Where something is that was selected.
static const MKAnnotationViewZPriority MKAnnotationViewZPriorityDefaultSelected API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0)) API_UNAVAILABLE(watchos) = 1000;
/// Where something is that wasn't selected.
static const MKAnnotationViewZPriority MKAnnotationViewZPriorityDefaultUnselected API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0)) API_UNAVAILABLE(watchos) = 500;
/// Behind all.
static const MKAnnotationViewZPriority MKAnnotationViewZPriorityMin API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0)) API_UNAVAILABLE(watchos) = 0;
enum __attribute__((enum_extensibility(open))) MKAnnotationViewCollisionMode : NSInteger;
typedef enum MKAnnotationViewCollisionMode MKAnnotationViewCollisionMode;

/// Which part of a view needs room for itself.
enum API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0)) API_UNAVAILABLE(watchos) MKAnnotationViewCollisionMode : NSInteger {
    /// All of it.
    MKAnnotationViewCollisionModeRectangle,
    /// The circle in it.
    MKAnnotationViewCollisionModeCircle,
    /// None.
    MKAnnotationViewCollisionModeNone API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0)) API_UNAVAILABLE(watchos)
};
@protocol MKAnnotation;

/// The view of something on the map.
__attribute__((visibility("default"))) API_AVAILABLE(ios(3.0), macos(10.9))
@interface MKAnnotationView : _MKView
/// Makes a view.
- (nonnull instancetype)initWithAnnotation:(nullable id<MKAnnotation>)annotation reuseIdentifier:(nullable NSString *)reuseIdentifier __attribute__((objc_designated_initializer));
/// Reads one from an archive.
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)aDecoder __attribute__((objc_designated_initializer));
/// What tells the kind of view.
@property (readonly, nonatomic, nullable) NSString *reuseIdentifier;
/// The view is about to be used for something else.
- (void)prepareForReuse;
/// The view is about to be shown.
- (void)prepareForDisplay __attribute__((objc_requires_super)) API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0)) API_UNAVAILABLE(watchos);
/// What it shows.
@property (nonatomic, strong, nullable) id<MKAnnotation> annotation;
/// The image in it.
@property (nonatomic, strong, nullable) _MKImage *image;
/// How far its middle is from the place, in points.
@property (nonatomic) CGPoint centerOffset;
/// How far the accessory is from where it would be.
@property (assign, nonatomic) CGPoint accessoryOffset API_AVAILABLE(ios(18.0), macos(15.0), visionos(2.0)) API_UNAVAILABLE(tvos, watchos);
/// How far the bubble is from where it would be.
@property (nonatomic) CGPoint calloutOffset;
#if TARGET_OS_OSX || TARGET_OS_MACCATALYST
/// How far the bubble is from where it would be, if it is on the left.
@property (nonatomic) CGPoint leftCalloutOffset API_AVAILABLE(macCatalyst(13.0), macos(10.9)) API_UNAVAILABLE(ios, tvos, watchos);
/// How far the bubble is from where it would be, if it is on the right.
@property (nonatomic) CGPoint rightCalloutOffset API_AVAILABLE(macCatalyst(13.0), macos(10.9)) API_UNAVAILABLE(ios, tvos, watchos);
#endif
/// Whether it can be selected.
@property (getter=isEnabled, nonatomic) BOOL enabled;
/// Whether it is being pressed.
@property (getter=isHighlighted, nonatomic) BOOL highlighted;
/// Whether it is selected.
@property (getter=isSelected, nonatomic) BOOL selected;
/// Selects it, or no longer.
- (void)setSelected:(BOOL)selected animated:(BOOL)animated;
/// Whether a bubble comes when it is selected.
@property (nonatomic) BOOL canShowCallout;
/// What is at the left of the bubble.
@property (nonatomic, strong, nullable) _MKView *leftCalloutAccessoryView;
/// What is at the right of the bubble.
@property (nonatomic, strong, nullable) _MKView *rightCalloutAccessoryView;
/// What is in the bubble in place of the second title.
@property (nonatomic, strong, nullable) _MKView *detailCalloutAccessoryView API_AVAILABLE(ios(9.0), macos(10.11));
/// Whether the user can drag it.
@property (getter=isDraggable, nonatomic) BOOL draggable API_AVAILABLE(ios(4.0), macos(10.9)) API_UNAVAILABLE(tvos, watchos);
/// Where they are in that.
@property (nonatomic) MKAnnotationViewDragState dragState API_AVAILABLE(ios(4.0), macos(10.9)) API_UNAVAILABLE(tvos, watchos);
/// Says where they are in that.
- (void)setDragState:(MKAnnotationViewDragState)newDragState animated:(BOOL)animated API_AVAILABLE(macos(10.9), ios(4.2)) API_UNAVAILABLE(tvos, watchos);
/// Views with the same one become one if there is no room.
@property (copy, nonatomic, nullable) NSString *clusteringIdentifier API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0)) API_UNAVAILABLE(watchos);
/// The view that this one is a part of.
@property (readonly, nonatomic, weak, nullable) MKAnnotationView *clusterAnnotationView API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0)) API_UNAVAILABLE(watchos);
/// What to leave out first if there is no room.
@property (nonatomic) MKFeatureDisplayPriority displayPriority API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0)) API_UNAVAILABLE(watchos);
/// What is in front.
@property (nonatomic) MKAnnotationViewZPriority zPriority API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0)) API_UNAVAILABLE(watchos);
/// What is in front when it is selected.
@property (nonatomic) MKAnnotationViewZPriority selectedZPriority API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0)) API_UNAVAILABLE(watchos);
/// Which part of it needs room for itself.
@property (nonatomic) MKAnnotationViewCollisionMode collisionMode API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0)) API_UNAVAILABLE(watchos);
@end

#ifdef __cplusplus
}
#endif
