#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>

@class AXChartDescriptor;
@class AXNumericDataAxisDescriptor;

#ifdef __cplusplus
extern "C" {
#endif

/// A view that shows a chart.
API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), watchos(8.0))
@protocol AXChart <NSObject>
/// What the chart shows.
@property (nonatomic, strong, nullable) AXChartDescriptor *accessibilityChartDescriptor;
@end

/// One axis of a chart.
API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), watchos(8.0))
@protocol AXDataAxisDescriptor <NSCopying>
/// The title without attributes.
@property (copy, nonatomic) NSString * _Nonnull title;
/// The title.
@property (copy, nonatomic) NSAttributedString * _Nonnull attributedTitle;
@end

enum __attribute__((enum_extensibility(open))) AXNumericDataAxisDescriptorScale : NSInteger;
typedef enum AXNumericDataAxisDescriptorScale AXNumericDataAxisDescriptorScale API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0));

/// How numbers are spread along an axis.
enum __attribute__((swift_name("AXNumericDataAxisDescriptor.ScaleType"))) AXNumericDataAxisDescriptorScale : NSInteger {
    AXScaleTypeLinear __attribute__((swift_name("linear"))) = 0,
    AXScaleTypeLog10 __attribute__((swift_name("log10"))),
    AXScaleTypeLn __attribute__((swift_name("ln")))
};

/// An axis of numbers.
API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0)) __attribute__((objc_subclassing_restricted))
@interface AXNumericDataAxisDescriptor : NSObject <AXDataAxisDescriptor>
/// Linear unless it is set.
@property (assign, nonatomic) AXNumericDataAxisDescriptorScale scaleType;
/// The least number.
@property (assign, nonatomic) double lowerBound __attribute__((swift_private));
/// The greatest number.
@property (assign, nonatomic) double upperBound __attribute__((swift_private));
/// What says a number in words.
@property (copy, nonatomic) NSString * _Nonnull (^ _Nonnull valueDescriptionProvider)(double);
/// Where the lines across the chart are.
@property (copy, nonatomic) NSArray<NSNumber *> *gridlinePositions __attribute__((swift_private));
/// An axis between two numbers.
- (nonnull instancetype)initWithTitle:(nonnull NSString *)title lowerBound:(double)lowerbound upperBound:(double)upperBound gridlinePositions:(nullable NSArray<NSNumber *> *)gridlinePositions valueDescriptionProvider:(nonnull NSString * _Nonnull (^)(double))valueDescriptionProvider __attribute__((objc_designated_initializer)) __attribute__((swift_private));
/// An axis between two numbers, with an attributed title.
- (nonnull instancetype)initWithAttributedTitle:(nonnull NSAttributedString *)attributedTitle lowerBound:(double)lowerbound upperBound:(double)upperBound gridlinePositions:(nullable NSArray<NSNumber *> *)gridlinePositions valueDescriptionProvider:(nonnull NSString * _Nonnull (^)(double))valueDescriptionProvider __attribute__((objc_designated_initializer)) __attribute__((swift_private));
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

/// An axis of names.
API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0))
@interface AXCategoricalDataAxisDescriptor : NSObject <AXDataAxisDescriptor>
/// The names, in order.
@property (copy, nonatomic) NSArray<NSString *> * _Nonnull categoryOrder;
/// An axis of names.
- (nonnull instancetype)initWithTitle:(nonnull NSString *)title categoryOrder:(nonnull NSArray<NSString *> *)categoryOrder __attribute__((objc_designated_initializer));
/// An axis of names, with an attributed title.
- (nonnull instancetype)initWithAttributedTitle:(nonnull NSAttributedString *)attributedTitle categoryOrder:(nonnull NSArray<NSString *> *)categoryOrder __attribute__((objc_designated_initializer));
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

/// Where a point is on an axis: a number or a name.
API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0)) __attribute__((objc_subclassing_restricted))
@interface AXDataPointValue : NSObject <NSCopying>
/// The number, 0 for a name.
@property (assign, nonatomic) double number __attribute__((swift_private));
/// The name, or nil for a number.
@property (copy, nonatomic) NSString *category __attribute__((swift_private));
/// A number.
+ (nonnull instancetype)valueWithNumber:(double)number __attribute__((swift_private));
/// A name.
+ (nonnull instancetype)valueWithCategory:(nonnull NSString *)category __attribute__((swift_private));
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

/// One point of a series.
API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0)) __attribute__((objc_subclassing_restricted))
@interface AXDataPoint : NSObject <NSCopying>
/// Where it is on the x axis.
@property (copy, nonatomic) AXDataPointValue * _Nonnull xValue;
/// Where it is on the y axis, if there is one.
@property (copy, nonatomic, nullable) AXDataPointValue *yValue;
/// Where it is on the other axes, in their order.
@property (copy, nonatomic) NSArray<AXDataPointValue *> *additionalValues __attribute__((swift_private));
/// What the point is called, without attributes.
@property (copy, nonatomic, nullable) NSString *label;
/// What the point is called.
@property (copy, nonatomic, nullable) NSAttributedString *attributedLabel;
/// A point.
- (nonnull instancetype)initWithX:(nonnull AXDataPointValue *)xValue y:(nullable AXDataPointValue *)yValue __attribute__((swift_private));
/// Where it is on the other axes, in their order.
- (nonnull instancetype)initWithX:(nonnull AXDataPointValue *)xValue y:(nullable AXDataPointValue *)yValue additionalValues:(nullable NSArray<AXDataPointValue *> *)additionalValues __attribute__((swift_private));
/// A point with a label.
- (nonnull instancetype)initWithX:(nonnull AXDataPointValue *)xValue y:(nullable AXDataPointValue *)yValue additionalValues:(nullable NSArray<AXDataPointValue *> *)additionalValues label:(nullable NSString *)label __attribute__((objc_designated_initializer)) __attribute__((swift_private));
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

/// Points that belong together.
API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0))
@interface AXDataSeriesDescriptor : NSObject <NSCopying>
/// The name without attributes. Setting nil leaves an empty one.
@property (copy, nonatomic, nullable) NSString *name;
/// The name.
@property (copy, nonatomic) NSAttributedString * _Nonnull attributedName;
/// Whether the points are of one line, and not on their own.
@property (assign, nonatomic) BOOL isContinuous;
/// The points.
@property (copy, nonatomic) NSArray<AXDataPoint *> * _Nonnull dataPoints;
/// A series of points.
- (nonnull instancetype)initWithName:(nonnull NSString *)name isContinuous:(BOOL)isContinuous dataPoints:(nonnull NSArray<AXDataPoint *> *)dataPoints __attribute__((objc_designated_initializer));
/// A series of points, with an attributed name.
- (nonnull instancetype)initWithAttributedName:(nonnull NSAttributedString *)attributedName isContinuous:(BOOL)isContinuous dataPoints:(nonnull NSArray<AXDataPoint *> *)dataPoints __attribute__((objc_designated_initializer));
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

enum __attribute__((enum_extensibility(open))) AXChartDescriptorContentDirection : NSInteger;
typedef enum AXChartDescriptorContentDirection AXChartDescriptorContentDirection API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0));

/// Which way a chart is read.
enum __attribute__((swift_name("AXChartDescriptor.ContentDirection"))) AXChartDescriptorContentDirection : NSInteger {
    AXChartContentDirectionLeftToRight __attribute__((swift_name("leftToRight"))) = 0,
    AXChartContentDirectionRightToLeft __attribute__((swift_name("rightToLeft"))),
    AXChartContentDirectionTopToBottom __attribute__((swift_name("topToBottom"))),
    AXChartContentDirectionBottomToTop __attribute__((swift_name("bottomToTop"))),
    AXChartContentDirectionRadialClockwise __attribute__((swift_name("radialClockwise"))),
    AXChartContentDirectionRadialCounterClockwise __attribute__((swift_name("radialCounterClockwise")))
};

/// All that a chart shows. A copy has the same axes and series.
API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0)) __attribute__((objc_subclassing_restricted))
@interface AXChartDescriptor : NSObject <NSCopying>
/// The title without attributes.
@property (copy, nonatomic, nullable) NSString *title;
/// The title.
@property (copy, nonatomic, nullable) NSAttributedString *attributedTitle;
/// What the chart says, in short.
@property (copy, nonatomic, nullable) NSString *summary;
/// From left to right unless it is set.
@property (assign, nonatomic) AXChartDescriptorContentDirection contentDirection;
/// Where the chart's content is, on the screen.
@property (assign, nonatomic) CGRect contentFrame;
/// The series.
@property (copy, nonatomic) NSArray<AXDataSeriesDescriptor *> * _Nonnull series;
/// The x axis.
@property (nonatomic, strong) id<AXDataAxisDescriptor> xAxis __attribute__((swift_private));
/// The y axis, if there is one.
@property (nonatomic, strong, nullable) AXNumericDataAxisDescriptor *yAxis;
/// The other axes.
@property (copy, nonatomic, nullable) NSArray<id<AXDataAxisDescriptor>> *additionalAxes __attribute__((swift_private));
/// A chart.
- (nonnull instancetype)initWithTitle:(nullable NSString *)title summary:(nullable NSString *)summary xAxisDescriptor:(nonnull id<AXDataAxisDescriptor>)xAxis yAxisDescriptor:(nullable AXNumericDataAxisDescriptor *)yAxis series:(nonnull NSArray<AXDataSeriesDescriptor *> *)series __attribute__((swift_private));
/// A chart with an attributed title.
- (nonnull instancetype)initWithAttributedTitle:(nullable NSAttributedString *)attributedTitle summary:(nullable NSString *)summary xAxisDescriptor:(nonnull id<AXDataAxisDescriptor>)xAxis yAxisDescriptor:(nonnull AXNumericDataAxisDescriptor *)yAxis series:(nonnull NSArray<AXDataSeriesDescriptor *> *)series __attribute__((swift_private));
/// A chart of more than two axes.
- (nonnull instancetype)initWithTitle:(nullable NSString *)title summary:(nullable NSString *)summary xAxisDescriptor:(nonnull id<AXDataAxisDescriptor>)xAxis yAxisDescriptor:(nullable AXNumericDataAxisDescriptor *)yAxis additionalAxes:(nullable NSArray<id<AXDataAxisDescriptor>> *)additionalAxes series:(nonnull NSArray<AXDataSeriesDescriptor *> *)series __attribute__((objc_designated_initializer)) __attribute__((swift_private));
/// A chart of more than two axes, with an attributed title.
- (nonnull instancetype)initWithAttributedTitle:(nullable NSAttributedString *)attributedTitle summary:(nullable NSString *)summary xAxisDescriptor:(nonnull id<AXDataAxisDescriptor>)xAxis yAxisDescriptor:(nullable AXNumericDataAxisDescriptor *)yAxis additionalAxes:(nullable NSArray<id<AXDataAxisDescriptor>> *)additionalAxes series:(nonnull NSArray<AXDataSeriesDescriptor *> *)series __attribute__((objc_designated_initializer)) __attribute__((swift_private));
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

/// A graph that is heard while its values change. There is no sound for it here, so nothing happens.
API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0))
@interface AXLiveAudioGraph : NSObject
/// Begins the sound.
+ (void)start;
/// Changes the sound to a value from 0 to 1.
+ (void)updateValue:(double)value;
/// Ends the sound.
+ (void)stop;
@end

#ifdef __cplusplus
}
#endif
