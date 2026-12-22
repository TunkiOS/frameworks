#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>

@class AXChartDescriptor;
@class AXNumericDataAxisDescriptor;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), watchos(8.0))
@protocol AXChart <NSObject>
@property (nonatomic, strong, nullable) AXChartDescriptor *accessibilityChartDescriptor;
@end

API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), watchos(8.0))
@protocol AXDataAxisDescriptor <NSCopying>
@property (copy, nonatomic) NSString * _Nonnull title;
@property (copy, nonatomic) NSAttributedString * _Nonnull attributedTitle;
@end

enum __attribute__((enum_extensibility(open))) AXNumericDataAxisDescriptorScale : NSInteger;
typedef enum AXNumericDataAxisDescriptorScale AXNumericDataAxisDescriptorScale API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0));

enum __attribute__((swift_name("AXNumericDataAxisDescriptor.ScaleType"))) AXNumericDataAxisDescriptorScale : NSInteger {
    AXScaleTypeLinear __attribute__((swift_name("linear"))) = 0,
    AXScaleTypeLog10 __attribute__((swift_name("log10"))),
    AXScaleTypeLn __attribute__((swift_name("ln")))
};

API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0)) __attribute__((objc_subclassing_restricted))
@interface AXNumericDataAxisDescriptor : NSObject <AXDataAxisDescriptor>
@property (assign, nonatomic) AXNumericDataAxisDescriptorScale scaleType;
@property (assign, nonatomic) double lowerBound __attribute__((swift_private));
@property (assign, nonatomic) double upperBound __attribute__((swift_private));
@property (copy, nonatomic) NSString * _Nonnull (^ _Nonnull valueDescriptionProvider)(double);
@property (copy, nonatomic) NSArray<NSNumber *> *gridlinePositions __attribute__((swift_private));
- (nonnull instancetype)initWithTitle:(nonnull NSString *)title lowerBound:(double)lowerbound upperBound:(double)upperBound gridlinePositions:(nullable NSArray<NSNumber *> *)gridlinePositions valueDescriptionProvider:(nonnull NSString * _Nonnull (^)(double))valueDescriptionProvider __attribute__((objc_designated_initializer)) __attribute__((swift_private));
- (nonnull instancetype)initWithAttributedTitle:(nonnull NSAttributedString *)attributedTitle lowerBound:(double)lowerbound upperBound:(double)upperBound gridlinePositions:(nullable NSArray<NSNumber *> *)gridlinePositions valueDescriptionProvider:(nonnull NSString * _Nonnull (^)(double))valueDescriptionProvider __attribute__((objc_designated_initializer)) __attribute__((swift_private));
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0))
@interface AXCategoricalDataAxisDescriptor : NSObject <AXDataAxisDescriptor>
@property (copy, nonatomic) NSArray<NSString *> * _Nonnull categoryOrder;
- (nonnull instancetype)initWithTitle:(nonnull NSString *)title categoryOrder:(nonnull NSArray<NSString *> *)categoryOrder __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithAttributedTitle:(nonnull NSAttributedString *)attributedTitle categoryOrder:(nonnull NSArray<NSString *> *)categoryOrder __attribute__((objc_designated_initializer));
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0)) __attribute__((objc_subclassing_restricted))
@interface AXDataPointValue : NSObject <NSCopying>
@property (assign, nonatomic) double number __attribute__((swift_private));
@property (copy, nonatomic) NSString *category __attribute__((swift_private));
+ (nonnull instancetype)valueWithNumber:(double)number __attribute__((swift_private));
+ (nonnull instancetype)valueWithCategory:(nonnull NSString *)category __attribute__((swift_private));
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0)) __attribute__((objc_subclassing_restricted))
@interface AXDataPoint : NSObject <NSCopying>
@property (copy, nonatomic) AXDataPointValue * _Nonnull xValue;
@property (copy, nonatomic, nullable) AXDataPointValue *yValue;
@property (copy, nonatomic) NSArray<AXDataPointValue *> *additionalValues __attribute__((swift_private));
@property (copy, nonatomic, nullable) NSString *label;
@property (copy, nonatomic, nullable) NSAttributedString *attributedLabel;
- (nonnull instancetype)initWithX:(nonnull AXDataPointValue *)xValue y:(nullable AXDataPointValue *)yValue __attribute__((swift_private));
- (nonnull instancetype)initWithX:(nonnull AXDataPointValue *)xValue y:(nullable AXDataPointValue *)yValue additionalValues:(nullable NSArray<AXDataPointValue *> *)additionalValues __attribute__((swift_private));
- (nonnull instancetype)initWithX:(nonnull AXDataPointValue *)xValue y:(nullable AXDataPointValue *)yValue additionalValues:(nullable NSArray<AXDataPointValue *> *)additionalValues label:(nullable NSString *)label __attribute__((objc_designated_initializer)) __attribute__((swift_private));
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0))
@interface AXDataSeriesDescriptor : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSString *name;
@property (copy, nonatomic) NSAttributedString * _Nonnull attributedName;
@property (assign, nonatomic) BOOL isContinuous;
@property (copy, nonatomic) NSArray<AXDataPoint *> * _Nonnull dataPoints;
- (nonnull instancetype)initWithName:(nonnull NSString *)name isContinuous:(BOOL)isContinuous dataPoints:(nonnull NSArray<AXDataPoint *> *)dataPoints __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithAttributedName:(nonnull NSAttributedString *)attributedName isContinuous:(BOOL)isContinuous dataPoints:(nonnull NSArray<AXDataPoint *> *)dataPoints __attribute__((objc_designated_initializer));
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

enum __attribute__((enum_extensibility(open))) AXChartDescriptorContentDirection : NSInteger;
typedef enum AXChartDescriptorContentDirection AXChartDescriptorContentDirection API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0));

enum __attribute__((swift_name("AXChartDescriptor.ContentDirection"))) AXChartDescriptorContentDirection : NSInteger {
    AXChartContentDirectionLeftToRight __attribute__((swift_name("leftToRight"))) = 0,
    AXChartContentDirectionRightToLeft __attribute__((swift_name("rightToLeft"))),
    AXChartContentDirectionTopToBottom __attribute__((swift_name("topToBottom"))),
    AXChartContentDirectionBottomToTop __attribute__((swift_name("bottomToTop"))),
    AXChartContentDirectionRadialClockwise __attribute__((swift_name("radialClockwise"))),
    AXChartContentDirectionRadialCounterClockwise __attribute__((swift_name("radialCounterClockwise")))
};

API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0)) __attribute__((objc_subclassing_restricted))
@interface AXChartDescriptor : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSString *title;
@property (copy, nonatomic, nullable) NSAttributedString *attributedTitle;
@property (copy, nonatomic, nullable) NSString *summary;
@property (assign, nonatomic) AXChartDescriptorContentDirection contentDirection;
@property (assign, nonatomic) CGRect contentFrame;
@property (copy, nonatomic) NSArray<AXDataSeriesDescriptor *> * _Nonnull series;
@property (nonatomic, strong) id<AXDataAxisDescriptor> xAxis __attribute__((swift_private));
@property (nonatomic, strong, nullable) AXNumericDataAxisDescriptor *yAxis;
@property (copy, nonatomic, nullable) NSArray<id<AXDataAxisDescriptor>> *additionalAxes __attribute__((swift_private));
- (nonnull instancetype)initWithTitle:(nullable NSString *)title summary:(nullable NSString *)summary xAxisDescriptor:(nonnull id<AXDataAxisDescriptor>)xAxis yAxisDescriptor:(nullable AXNumericDataAxisDescriptor *)yAxis series:(nonnull NSArray<AXDataSeriesDescriptor *> *)series __attribute__((swift_private));
- (nonnull instancetype)initWithAttributedTitle:(nullable NSAttributedString *)attributedTitle summary:(nullable NSString *)summary xAxisDescriptor:(nonnull id<AXDataAxisDescriptor>)xAxis yAxisDescriptor:(nonnull AXNumericDataAxisDescriptor *)yAxis series:(nonnull NSArray<AXDataSeriesDescriptor *> *)series __attribute__((swift_private));
- (nonnull instancetype)initWithTitle:(nullable NSString *)title summary:(nullable NSString *)summary xAxisDescriptor:(nonnull id<AXDataAxisDescriptor>)xAxis yAxisDescriptor:(nullable AXNumericDataAxisDescriptor *)yAxis additionalAxes:(nullable NSArray<id<AXDataAxisDescriptor>> *)additionalAxes series:(nonnull NSArray<AXDataSeriesDescriptor *> *)series __attribute__((objc_designated_initializer)) __attribute__((swift_private));
- (nonnull instancetype)initWithAttributedTitle:(nullable NSAttributedString *)attributedTitle summary:(nullable NSString *)summary xAxisDescriptor:(nonnull id<AXDataAxisDescriptor>)xAxis yAxisDescriptor:(nullable AXNumericDataAxisDescriptor *)yAxis additionalAxes:(nullable NSArray<id<AXDataAxisDescriptor>> *)additionalAxes series:(nonnull NSArray<AXDataSeriesDescriptor *> *)series __attribute__((objc_designated_initializer)) __attribute__((swift_private));
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0))
@interface AXLiveAudioGraph : NSObject
+ (void)start;
+ (void)updateValue:(double)value;
+ (void)stop;
@end

#ifdef __cplusplus
}
#endif
