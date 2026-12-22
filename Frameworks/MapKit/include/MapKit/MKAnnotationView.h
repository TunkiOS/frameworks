#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>
#import <AppKit/AppKit.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern NSString *const _Nonnull MKAnnotationCalloutInfoDidChangeNotification;
enum __attribute__((enum_extensibility(open))) MKAnnotationViewDragState : NSUInteger;
typedef enum MKAnnotationViewDragState MKAnnotationViewDragState;

enum API_AVAILABLE(macos(10.9), ios(4.0)) API_UNAVAILABLE(tvos, watchos) MKAnnotationViewDragState : NSUInteger {
    MKAnnotationViewDragStateNone = 0,
    MKAnnotationViewDragStateStarting,
    MKAnnotationViewDragStateDragging,
    MKAnnotationViewDragStateCanceling,
    MKAnnotationViewDragStateEnding
};
typedef float MKFeatureDisplayPriority __attribute__((swift_wrapper(struct))) API_AVAILABLE(macos(10.13), tvos(11.0)) API_UNAVAILABLE(watchos);
static const MKFeatureDisplayPriority MKFeatureDisplayPriorityRequired API_AVAILABLE(macos(10.13), tvos(11.0)) API_UNAVAILABLE(watchos) = 1000;
static const MKFeatureDisplayPriority MKFeatureDisplayPriorityDefaultHigh API_AVAILABLE(macos(10.13), tvos(11.0)) API_UNAVAILABLE(watchos) = 750;
static const MKFeatureDisplayPriority MKFeatureDisplayPriorityDefaultLow API_AVAILABLE(macos(10.13), tvos(11.0)) API_UNAVAILABLE(watchos) = 250;
typedef float MKAnnotationViewZPriority __attribute__((swift_wrapper(struct))) API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0)) API_UNAVAILABLE(watchos);
static const MKAnnotationViewZPriority MKAnnotationViewZPriorityMax API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0)) API_UNAVAILABLE(watchos) = 1000;
static const MKAnnotationViewZPriority MKAnnotationViewZPriorityDefaultSelected API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0)) API_UNAVAILABLE(watchos) = 1000;
static const MKAnnotationViewZPriority MKAnnotationViewZPriorityDefaultUnselected API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0)) API_UNAVAILABLE(watchos) = 500;
static const MKAnnotationViewZPriority MKAnnotationViewZPriorityMin API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0)) API_UNAVAILABLE(watchos) = 0;
enum __attribute__((enum_extensibility(open))) MKAnnotationViewCollisionMode : NSInteger;
typedef enum MKAnnotationViewCollisionMode MKAnnotationViewCollisionMode;

enum API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0)) API_UNAVAILABLE(watchos) MKAnnotationViewCollisionMode : NSInteger {
    MKAnnotationViewCollisionModeRectangle,
    MKAnnotationViewCollisionModeCircle,
    MKAnnotationViewCollisionModeNone API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0)) API_UNAVAILABLE(watchos)
};
@protocol MKAnnotation;

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.9))
@interface MKAnnotationView : NSView
- (nonnull instancetype)initWithAnnotation:(nullable id<MKAnnotation>)annotation reuseIdentifier:(nullable NSString *)reuseIdentifier __attribute__((objc_designated_initializer));
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)aDecoder __attribute__((objc_designated_initializer));
@property (readonly, nonatomic, nullable) NSString *reuseIdentifier;
- (void)prepareForReuse;
- (void)prepareForDisplay __attribute__((objc_requires_super)) API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0)) API_UNAVAILABLE(watchos);
@property (nonatomic, strong, nullable) id<MKAnnotation> annotation;
@property (nonatomic, strong, nullable) NSImage *image;
@property (nonatomic) CGPoint centerOffset;
@property (assign, nonatomic) CGPoint accessoryOffset API_AVAILABLE(ios(18.0), macos(15.0), visionos(2.0)) API_UNAVAILABLE(tvos, watchos);
@property (nonatomic) CGPoint calloutOffset;
@property (nonatomic) CGPoint leftCalloutOffset API_AVAILABLE(macCatalyst(13.0), macos(10.9)) API_UNAVAILABLE(ios, tvos, watchos);
@property (nonatomic) CGPoint rightCalloutOffset API_AVAILABLE(macCatalyst(13.0), macos(10.9)) API_UNAVAILABLE(ios, tvos, watchos);
@property (getter=isEnabled, nonatomic) BOOL enabled;
@property (getter=isHighlighted, nonatomic) BOOL highlighted;
@property (getter=isSelected, nonatomic) BOOL selected;
- (void)setSelected:(BOOL)selected animated:(BOOL)animated;
@property (nonatomic) BOOL canShowCallout;
@property (nonatomic, strong, nullable) NSView *leftCalloutAccessoryView;
@property (nonatomic, strong, nullable) NSView *rightCalloutAccessoryView;
@property (nonatomic, strong, nullable) NSView *detailCalloutAccessoryView API_AVAILABLE(macos(10.11));
@property (getter=isDraggable, nonatomic) BOOL draggable API_AVAILABLE(ios(4.0), macos(10.9)) API_UNAVAILABLE(tvos, watchos);
@property (nonatomic) MKAnnotationViewDragState dragState API_AVAILABLE(ios(4.0), macos(10.9)) API_UNAVAILABLE(tvos, watchos);
- (void)setDragState:(MKAnnotationViewDragState)newDragState animated:(BOOL)animated API_AVAILABLE(macos(10.9), ios(4.2)) API_UNAVAILABLE(tvos, watchos);
@property (copy, nonatomic, nullable) NSString *clusteringIdentifier API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0)) API_UNAVAILABLE(watchos);
@property (readonly, nonatomic, weak, nullable) MKAnnotationView *clusterAnnotationView API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0)) API_UNAVAILABLE(watchos);
@property (nonatomic) MKFeatureDisplayPriority displayPriority API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0)) API_UNAVAILABLE(watchos);
@property (nonatomic) MKAnnotationViewZPriority zPriority API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0)) API_UNAVAILABLE(watchos);
@property (nonatomic) MKAnnotationViewZPriority selectedZPriority API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0)) API_UNAVAILABLE(watchos);
@property (nonatomic) MKAnnotationViewCollisionMode collisionMode API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0)) API_UNAVAILABLE(watchos);
@end

#ifdef __cplusplus
}
#endif
