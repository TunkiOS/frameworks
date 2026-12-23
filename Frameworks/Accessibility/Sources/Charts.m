// The description of a chart: its axes and its series of points. Each object keeps what it is given, and a copy has all of it.
#import <Accessibility/Accessibility.h>

static NSAttributedString *Attributed(NSString *text) { return text ? [[NSAttributedString alloc] initWithString:text] : nil; }
/// For names that can't be missing.
static NSAttributedString *AttributedOrEmpty(NSString *text) { return Attributed(text ?: @""); }

@implementation AXNumericDataAxisDescriptor
@synthesize attributedTitle = _attributedTitle;

- (instancetype)initWithAttributedTitle:(NSAttributedString *)title lowerBound:(double)lowerBound upperBound:(double)upperBound gridlinePositions:(NSArray<NSNumber *> *)gridlinePositions valueDescriptionProvider:(NSString * (^)(double))valueDescriptionProvider {
    self = [super init];
    _attributedTitle = [title copy] ?: AttributedOrEmpty(nil);
    _lowerBound = lowerBound;
    _upperBound = upperBound;
    _gridlinePositions = [gridlinePositions copy];
    _valueDescriptionProvider = [valueDescriptionProvider copy];
    return self;
}
- (instancetype)initWithTitle:(NSString *)title lowerBound:(double)lowerBound upperBound:(double)upperBound gridlinePositions:(NSArray<NSNumber *> *)gridlinePositions valueDescriptionProvider:(NSString * (^)(double))valueDescriptionProvider {
    return [self initWithAttributedTitle:AttributedOrEmpty(title) lowerBound:lowerBound upperBound:upperBound gridlinePositions:gridlinePositions valueDescriptionProvider:valueDescriptionProvider];
}

- (NSString *)title { return _attributedTitle.string; }
- (void)setTitle:(NSString *)title { _attributedTitle = AttributedOrEmpty(title); }

- (id)copyWithZone:(NSZone *)zone {
    AXNumericDataAxisDescriptor *copy = [[AXNumericDataAxisDescriptor allocWithZone:zone] initWithAttributedTitle:_attributedTitle lowerBound:_lowerBound upperBound:_upperBound gridlinePositions:_gridlinePositions valueDescriptionProvider:_valueDescriptionProvider];
    copy.scaleType = _scaleType;
    return copy;
}
@end

@implementation AXCategoricalDataAxisDescriptor
@synthesize attributedTitle = _attributedTitle;

- (instancetype)initWithAttributedTitle:(NSAttributedString *)title categoryOrder:(NSArray<NSString *> *)categoryOrder {
    self = [super init];
    _attributedTitle = [title copy] ?: AttributedOrEmpty(nil);
    _categoryOrder = [categoryOrder copy];
    return self;
}
- (instancetype)initWithTitle:(NSString *)title categoryOrder:(NSArray<NSString *> *)categoryOrder {
    return [self initWithAttributedTitle:AttributedOrEmpty(title) categoryOrder:categoryOrder];
}

- (NSString *)title { return _attributedTitle.string; }
- (void)setTitle:(NSString *)title { _attributedTitle = AttributedOrEmpty(title); }

- (id)copyWithZone:(NSZone *)zone {
    return [[self.class allocWithZone:zone] initWithAttributedTitle:_attributedTitle categoryOrder:_categoryOrder];
}
@end

@implementation AXDataPointValue
+ (instancetype)valueWithNumber:(double)number {
    AXDataPointValue *value = [[self alloc] init];
    value.number = number;
    return value;
}
+ (instancetype)valueWithCategory:(NSString *)category {
    AXDataPointValue *value = [[self alloc] init];
    value.category = category;
    return value;
}

- (id)copyWithZone:(NSZone *)zone {
    AXDataPointValue *copy = [[AXDataPointValue allocWithZone:zone] init];
    copy.number = _number;
    copy.category = _category;
    return copy;
}
@end

@implementation AXDataPoint
// Not the copies that the header says: the objects themselves, which is what Apple's keeps too.
@synthesize xValue = _xValue, yValue = _yValue;

- (instancetype)initWithX:(AXDataPointValue *)xValue y:(AXDataPointValue *)yValue additionalValues:(NSArray<AXDataPointValue *> *)additionalValues label:(NSString *)label {
    self = [super init];
    _xValue = xValue;
    _yValue = yValue;
    _additionalValues = [additionalValues copy];
    _attributedLabel = Attributed(label);
    return self;
}
- (instancetype)initWithX:(AXDataPointValue *)xValue y:(AXDataPointValue *)yValue additionalValues:(NSArray<AXDataPointValue *> *)additionalValues {
    return [self initWithX:xValue y:yValue additionalValues:additionalValues label:nil];
}
- (instancetype)initWithX:(AXDataPointValue *)xValue y:(AXDataPointValue *)yValue {
    return [self initWithX:xValue y:yValue additionalValues:nil label:nil];
}

- (NSString *)label { return _attributedLabel.string; }
- (void)setLabel:(NSString *)label { _attributedLabel = Attributed(label); }

- (id)copyWithZone:(NSZone *)zone {
    AXDataPoint *copy = [[AXDataPoint allocWithZone:zone] initWithX:_xValue y:_yValue additionalValues:_additionalValues label:nil];
    copy.attributedLabel = _attributedLabel;
    return copy;
}
@end

@implementation AXDataSeriesDescriptor
- (instancetype)initWithAttributedName:(NSAttributedString *)name isContinuous:(BOOL)isContinuous dataPoints:(NSArray<AXDataPoint *> *)dataPoints {
    self = [super init];
    _attributedName = [name copy] ?: AttributedOrEmpty(nil);
    _isContinuous = isContinuous;
    _dataPoints = [dataPoints copy];
    return self;
}
- (instancetype)initWithName:(NSString *)name isContinuous:(BOOL)isContinuous dataPoints:(NSArray<AXDataPoint *> *)dataPoints {
    return [self initWithAttributedName:AttributedOrEmpty(name) isContinuous:isContinuous dataPoints:dataPoints];
}

- (NSString *)name { return _attributedName.string; }
- (void)setName:(NSString *)name { _attributedName = AttributedOrEmpty(name); }

- (id)copyWithZone:(NSZone *)zone {
    return [[self.class allocWithZone:zone] initWithAttributedName:_attributedName isContinuous:_isContinuous dataPoints:_dataPoints];
}
@end

@implementation AXChartDescriptor
- (instancetype)initWithAttributedTitle:(NSAttributedString *)title summary:(NSString *)summary xAxisDescriptor:(id<AXDataAxisDescriptor>)xAxis yAxisDescriptor:(AXNumericDataAxisDescriptor *)yAxis additionalAxes:(NSArray<id<AXDataAxisDescriptor>> *)additionalAxes series:(NSArray<AXDataSeriesDescriptor *> *)series {
    self = [super init];
    _attributedTitle = [title copy];
    _summary = [summary copy];
    _xAxis = xAxis;
    _yAxis = yAxis;
    _additionalAxes = [additionalAxes copy];
    _series = [series copy];
    return self;
}
- (instancetype)initWithTitle:(NSString *)title summary:(NSString *)summary xAxisDescriptor:(id<AXDataAxisDescriptor>)xAxis yAxisDescriptor:(AXNumericDataAxisDescriptor *)yAxis additionalAxes:(NSArray<id<AXDataAxisDescriptor>> *)additionalAxes series:(NSArray<AXDataSeriesDescriptor *> *)series {
    return [self initWithAttributedTitle:Attributed(title) summary:summary xAxisDescriptor:xAxis yAxisDescriptor:yAxis additionalAxes:additionalAxes series:series];
}
- (instancetype)initWithAttributedTitle:(NSAttributedString *)title summary:(NSString *)summary xAxisDescriptor:(id<AXDataAxisDescriptor>)xAxis yAxisDescriptor:(AXNumericDataAxisDescriptor *)yAxis series:(NSArray<AXDataSeriesDescriptor *> *)series {
    return [self initWithAttributedTitle:title summary:summary xAxisDescriptor:xAxis yAxisDescriptor:yAxis additionalAxes:nil series:series];
}
- (instancetype)initWithTitle:(NSString *)title summary:(NSString *)summary xAxisDescriptor:(id<AXDataAxisDescriptor>)xAxis yAxisDescriptor:(AXNumericDataAxisDescriptor *)yAxis series:(NSArray<AXDataSeriesDescriptor *> *)series {
    return [self initWithAttributedTitle:Attributed(title) summary:summary xAxisDescriptor:xAxis yAxisDescriptor:yAxis additionalAxes:nil series:series];
}

- (NSString *)title { return _attributedTitle.string; }
- (void)setTitle:(NSString *)title { _attributedTitle = Attributed(title); }

- (id)copyWithZone:(NSZone *)zone {
    AXChartDescriptor *copy = [[AXChartDescriptor allocWithZone:zone] initWithAttributedTitle:_attributedTitle summary:_summary xAxisDescriptor:_xAxis yAxisDescriptor:_yAxis additionalAxes:_additionalAxes series:_series];
    copy.contentDirection = _contentDirection;
    copy.contentFrame = _contentFrame;
    return copy;
}
@end

// There is no sound for a graph to be played with.
@implementation AXLiveAudioGraph
+ (void)start {}
+ (void)updateValue:(double)value {}
+ (void)stop {}
@end
