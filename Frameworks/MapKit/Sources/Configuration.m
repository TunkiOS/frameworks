#import "Internal.h"

#pragma mark Filters

@implementation MKPointOfInterestFilter {
    NSSet<MKPointOfInterestCategory> *_inclusions, *_exclusions;
}
+ (MKPointOfInterestFilter *)filterIncludingAllCategories { return [[self alloc] initExcludingCategories:@[]]; }
+ (MKPointOfInterestFilter *)filterExcludingAllCategories { return [[self alloc] initIncludingCategories:@[]]; }
- (instancetype)initIncludingCategories:(NSArray<MKPointOfInterestCategory> *)categories {
    if ((self = [super init])) _inclusions = [NSSet setWithArray:categories];
    return self;
}
- (instancetype)initExcludingCategories:(NSArray<MKPointOfInterestCategory> *)categories {
    if ((self = [super init])) _exclusions = [NSSet setWithArray:categories];
    return self;
}
- (BOOL)includesCategory:(MKPointOfInterestCategory)category { return _inclusions ? [_inclusions containsObject:category] : ![_exclusions containsObject:category]; }
- (BOOL)excludesCategory:(MKPointOfInterestCategory)category { return ![self includesCategory:category]; }
- (BOOL)isEqual:(id)object {
    if (![object isKindOfClass:MKPointOfInterestFilter.class]) return NO;
    MKPointOfInterestFilter *other = object;
    return (_inclusions == other->_inclusions || [_inclusions isEqual:other->_inclusions]) && (_exclusions == other->_exclusions || [_exclusions isEqual:other->_exclusions]);
}
- (NSUInteger)hash { return _inclusions.hash ^ _exclusions.hash; }
- (id)copyWithZone:(NSZone *)zone { return self; }
+ (BOOL)supportsSecureCoding { return YES; }
- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeObject:_inclusions forKey:@"MKPointOfInterestFilterInclusions"];
    [coder encodeObject:_exclusions forKey:@"MKPointOfInterestFilterExclusions"];
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    if (!(self = [super init])) return nil;
    NSSet *classes = [NSSet setWithObjects:NSSet.class, NSString.class, nil];
    _inclusions = [coder decodeObjectOfClasses:classes forKey:@"MKPointOfInterestFilterInclusions"];
    _exclusions = [coder decodeObjectOfClasses:classes forKey:@"MKPointOfInterestFilterExclusions"];
    return self;
}
@end

@implementation MKAddressFilter {
    NSUInteger _inclusions, _exclusions;
}
+ (MKAddressFilter *)filterIncludingAll { return [[self alloc] initExcludingOptions:0]; }
+ (MKAddressFilter *)filterExcludingAll { return [[self alloc] initIncludingOptions:0]; }
- (instancetype)initIncludingOptions:(MKAddressFilterOption)options {
    if (!(self = [super init])) return nil;
    _inclusions = options;
    // Including nothing is the same as leaving out everything.
    if (!options) _exclusions = NSUIntegerMax;
    return self;
}
- (instancetype)initExcludingOptions:(MKAddressFilterOption)options {
    if ((self = [super init])) _exclusions = options;
    return self;
}
- (BOOL)includesOptions:(MKAddressFilterOption)options { return MKOptionFilterIncludes(_inclusions, _exclusions, options); }
- (BOOL)excludesOptions:(MKAddressFilterOption)options { return ![self includesOptions:options]; }
- (BOOL)isEqual:(id)object {
    return [object isKindOfClass:MKAddressFilter.class] && ((MKAddressFilter *)object)->_inclusions == _inclusions && ((MKAddressFilter *)object)->_exclusions == _exclusions;
}
- (NSUInteger)hash { return _inclusions * 31 ^ _exclusions; }
- (id)copyWithZone:(NSZone *)zone { return self; }
+ (BOOL)supportsSecureCoding { return YES; }
- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeInt64:(int64_t)_inclusions forKey:@"inclusions"];
    [coder encodeInt64:(int64_t)_exclusions forKey:@"exclusions"];
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    if (!(self = [super init])) return nil;
    _inclusions = (NSUInteger)[coder decodeInt64ForKey:@"inclusions"];
    _exclusions = (NSUInteger)[coder decodeInt64ForKey:@"exclusions"];
    return self;
}
@end

#pragma mark Configurations

@interface MKMapConfiguration ()
/// The names of the properties that subclasses add, and their keys in an archive.
- (NSDictionary<NSString *, NSString *> *)_archivedProperties;
@end

@implementation MKMapConfiguration
@synthesize elevationStyle = _elevationStyle;
- (NSDictionary<NSString *, NSString *> *)_archivedProperties { return @{}; }
- (instancetype)_initWithElevationStyle:(MKMapElevationStyle)style {
    if ((self = [super init])) _elevationStyle = style;
    return self;
}
- (BOOL)isEqual:(id)object {
    if (object == self) return YES;
    if (![object isMemberOfClass:self.class] || ((MKMapConfiguration *)object).elevationStyle != _elevationStyle) return NO;
    for (NSString *name in self._archivedProperties) {
        id mine = [self valueForKey:name], other = [object valueForKey:name];
        if (mine != other && ![mine isEqual:other]) return NO;
    }
    return YES;
}
- (NSUInteger)hash { return self.class.hash ^ (NSUInteger)_elevationStyle; }
- (id)copyWithZone:(NSZone *)zone {
    MKMapConfiguration *copy = [[self.class allocWithZone:zone] _initWithElevationStyle:_elevationStyle];
    for (NSString *name in self._archivedProperties) [copy setValue:[self valueForKey:name] forKey:name];
    return copy;
}
+ (BOOL)supportsSecureCoding { return YES; }
- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeInteger:_elevationStyle forKey:@"MKMapConfigurationElevationStyle"];
    [self._archivedProperties enumerateKeysAndObjectsUsingBlock:^(NSString *name, NSString *key, BOOL *stop) {
        id value = [self valueForKey:name];
        if ([name hasPrefix:@"shows"]) [coder encodeBool:[value boolValue] forKey:key];
        else if ([value isKindOfClass:NSNumber.class]) [coder encodeInteger:[value integerValue] forKey:key];
        else [coder encodeObject:value forKey:key];
    }];
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    if (!(self = [self _initWithElevationStyle:[coder decodeIntegerForKey:@"MKMapConfigurationElevationStyle"]])) return nil;
    [self._archivedProperties enumerateKeysAndObjectsUsingBlock:^(NSString *name, NSString *key, BOOL *stop) {
        if ([name isEqualToString:@"pointOfInterestFilter"]) [self setValue:[coder decodeObjectOfClass:MKPointOfInterestFilter.class forKey:key] forKey:name];
        else if ([name hasPrefix:@"shows"]) [self setValue:@([coder decodeBoolForKey:key]) forKey:name];
        else [self setValue:@([coder decodeIntegerForKey:key]) forKey:name];
    }];
    return self;
}
- (NSString *)description { return [NSString stringWithFormat:@"<%@ %p elevation:%ld>", self.class, self, (long)_elevationStyle]; }
@end

@interface MKMapConfiguration (Elevation)
- (instancetype)_initWithElevationStyle:(MKMapElevationStyle)style;
@end

@implementation MKStandardMapConfiguration
@synthesize emphasisStyle = _emphasisStyle, pointOfInterestFilter = _pointOfInterestFilter, showsTraffic = _showsTraffic;
- (NSDictionary<NSString *, NSString *> *)_archivedProperties {
    return @{@"emphasisStyle" : @"MKStandardMapConfigurationEmphasisStyle", @"pointOfInterestFilter" : @"MKMapConfigurationPointOfInterestFilter", @"showsTraffic" : @"MKMapConfigurationShowsTraffic"};
}
- (instancetype)init { return [self initWithElevationStyle:MKMapElevationStyleFlat]; }
- (instancetype)initWithElevationStyle:(MKMapElevationStyle)style { return [self initWithElevationStyle:style emphasisStyle:MKStandardMapEmphasisStyleDefault]; }
- (instancetype)initWithEmphasisStyle:(MKStandardMapEmphasisStyle)style { return [self initWithElevationStyle:MKMapElevationStyleFlat emphasisStyle:style]; }
- (instancetype)initWithElevationStyle:(MKMapElevationStyle)elevation emphasisStyle:(MKStandardMapEmphasisStyle)emphasis {
    if ((self = [super _initWithElevationStyle:elevation])) _emphasisStyle = emphasis;
    return self;
}
- (NSString *)description { return [NSString stringWithFormat:@"<%@ %p elevation:%ld emphasis:%ld>", self.class, self, (long)self.elevationStyle, (long)_emphasisStyle]; }
@end

@implementation MKImageryMapConfiguration
- (instancetype)init { return [self initWithElevationStyle:MKMapElevationStyleFlat]; }
- (instancetype)initWithElevationStyle:(MKMapElevationStyle)style { return [super _initWithElevationStyle:style]; }
@end

@implementation MKHybridMapConfiguration
@synthesize pointOfInterestFilter = _pointOfInterestFilter, showsTraffic = _showsTraffic;
- (NSDictionary<NSString *, NSString *> *)_archivedProperties { return @{@"pointOfInterestFilter" : @"MKMapConfigurationPointOfInterestFilter", @"showsTraffic" : @"MKMapConfigurationShowsTraffic"}; }
- (instancetype)init { return [self initWithElevationStyle:MKMapElevationStyleFlat]; }
- (instancetype)initWithElevationStyle:(MKMapElevationStyle)style { return [super _initWithElevationStyle:style]; }
@end

#pragma mark The camera

@implementation MKMapCamera
@synthesize centerCoordinate = _centerCoordinate, heading = _heading, pitch = _pitch, altitude = _altitude;
+ (instancetype)camera { return [self new]; }
+ (instancetype)cameraLookingAtCenterCoordinate:(CLLocationCoordinate2D)center fromEyeCoordinate:(CLLocationCoordinate2D)eye eyeAltitude:(CLLocationDistance)altitude {
    MKMapCamera *camera = [self new];
    double pitch = 0, heading = 0;
    MKCameraLook(center, eye, altitude, &pitch, &heading);
    camera->_centerCoordinate = center;
    camera->_altitude = altitude;
    camera->_pitch = pitch;
    camera->_heading = heading;
    return camera;
}
+ (instancetype)cameraLookingAtCenterCoordinate:(CLLocationCoordinate2D)center fromDistance:(CLLocationDistance)distance pitch:(CGFloat)pitch heading:(CLLocationDirection)heading {
    MKMapCamera *camera = [self new];
    camera->_centerCoordinate = center;
    camera->_pitch = pitch;
    camera->_heading = heading;
    camera.centerCoordinateDistance = distance;
    return camera;
}
+ (instancetype)cameraLookingAtMapItem:(MKMapItem *)item forViewSize:(CGSize)size allowPitch:(BOOL)allowPitch {
    // A place without an outline: some hundred meters around it.
    return [self cameraLookingAtCenterCoordinate:item.location.coordinate fromDistance:1000 pitch:0 heading:0];
}
- (CLLocationDistance)centerCoordinateDistance { return MKCameraDistance(_altitude, _pitch); }
- (void)setCenterCoordinateDistance:(CLLocationDistance)distance { _altitude = MKCameraAltitude(distance, _pitch); }
- (BOOL)isEqual:(id)object {
    if (![object isKindOfClass:MKMapCamera.class]) return NO;
    MKMapCamera *other = object;
    return other->_centerCoordinate.latitude == _centerCoordinate.latitude && other->_centerCoordinate.longitude == _centerCoordinate.longitude && other->_heading == _heading
        && other->_pitch == _pitch && other->_altitude == _altitude;
}
- (NSUInteger)hash { return @(_centerCoordinate.latitude).hash ^ @(_centerCoordinate.longitude).hash ^ @(_altitude).hash; }
- (id)copyWithZone:(NSZone *)zone {
    MKMapCamera *copy = [[self.class allocWithZone:zone] init];
    copy->_centerCoordinate = _centerCoordinate;
    copy->_heading = _heading;
    copy->_pitch = _pitch;
    copy->_altitude = _altitude;
    return copy;
}
+ (BOOL)supportsSecureCoding { return YES; }
- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeDouble:_centerCoordinate.latitude forKey:@"centerCoordinate.latitude"];
    [coder encodeDouble:_centerCoordinate.longitude forKey:@"centerCoordinate.longitude"];
    [coder encodeDouble:_heading forKey:@"heading"];
    [coder encodeDouble:_pitch forKey:@"pitch"];
    [coder encodeDouble:_altitude forKey:@"altitude"];
    [coder encodeBool:NO forKey:@"pitchAdjustsAltitude"];
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    if (!(self = [super init])) return nil;
    _centerCoordinate = CLLocationCoordinate2DMake([coder decodeDoubleForKey:@"centerCoordinate.latitude"], [coder decodeDoubleForKey:@"centerCoordinate.longitude"]);
    _heading = [coder decodeDoubleForKey:@"heading"];
    _pitch = [coder decodeDoubleForKey:@"pitch"];
    _altitude = [coder decodeDoubleForKey:@"altitude"];
    return self;
}
- (NSString *)description {
    return [NSString stringWithFormat:@"<%@ %p center:%f, %f altitude:%f heading:%f pitch:%f>", self.class, self, _centerCoordinate.latitude, _centerCoordinate.longitude, _altitude, _heading, _pitch];
}
@end

@implementation MKMapCameraZoomRange
@synthesize minCenterCoordinateDistance = _minCenterCoordinateDistance, maxCenterCoordinateDistance = _maxCenterCoordinateDistance;
- (instancetype)initWithMinCenterCoordinateDistance:(CLLocationDistance)least maxCenterCoordinateDistance:(CLLocationDistance)most {
    BOOL isValid = (least >= 0 || least == MKMapCameraZoomDefault) && (most >= 0 || most == MKMapCameraZoomDefault) && (least < 0 || most < 0 || least <= most);
    if (!isValid || !(self = [super init])) return nil;
    _minCenterCoordinateDistance = least;
    _maxCenterCoordinateDistance = most;
    return self;
}
- (instancetype)initWithMinCenterCoordinateDistance:(CLLocationDistance)least { return [self initWithMinCenterCoordinateDistance:least maxCenterCoordinateDistance:MKMapCameraZoomDefault]; }
- (instancetype)initWithMaxCenterCoordinateDistance:(CLLocationDistance)most { return [self initWithMinCenterCoordinateDistance:MKMapCameraZoomDefault maxCenterCoordinateDistance:most]; }
- (id)copyWithZone:(NSZone *)zone { return self; }
+ (BOOL)supportsSecureCoding { return YES; }
- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeDouble:_minCenterCoordinateDistance forKey:@"MKMapCameraZoomRangeMinDistance"];
    [coder encodeDouble:_maxCenterCoordinateDistance forKey:@"MKMapCameraZoomRangeMaxDistance"];
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    return [self initWithMinCenterCoordinateDistance:[coder decodeDoubleForKey:@"MKMapCameraZoomRangeMinDistance"] maxCenterCoordinateDistance:[coder decodeDoubleForKey:@"MKMapCameraZoomRangeMaxDistance"]];
}
@end

@implementation MKMapCameraBoundary
@synthesize mapRect = _mapRect, region = _region;
- (instancetype)initWithMapRect:(MKMapRect)rect {
    if (MKMapRectIsNull(rect) || !(self = [super init])) return nil;
    _mapRect = rect;
    _region = MKCoordinateRegionForMapRect(rect);
    return self;
}
- (instancetype)initWithCoordinateRegion:(MKCoordinateRegion)region {
    if (!MKCoordinateRegionIsValidForMap(region) || !(self = [super init])) return nil;
    _region = region;
    _mapRect = MKMapRectForCoordinateRegion(region);
    return self;
}
- (id)copyWithZone:(NSZone *)zone { return self; }
+ (BOOL)supportsSecureCoding { return YES; }
- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeDouble:_region.center.latitude forKey:@"MKMapCameraBoundaryRegionLatitude"];
    [coder encodeDouble:_region.center.longitude forKey:@"MKMapCameraBoundaryRegionLongitude"];
    [coder encodeDouble:_region.span.latitudeDelta forKey:@"MKMapCameraBoundaryRegionLatitudeSpan"];
    [coder encodeDouble:_region.span.longitudeDelta forKey:@"MKMapCameraBoundaryRegionLongitudeSpan"];
    [coder encodeDouble:_mapRect.origin.x forKey:@"MKMapCameraBoundaryMapRectX"];
    [coder encodeDouble:_mapRect.origin.y forKey:@"MKMapCameraBoundaryMapRectY"];
    [coder encodeDouble:_mapRect.size.width forKey:@"MKMapCameraBoundaryMapRectWidth"];
    [coder encodeDouble:_mapRect.size.height forKey:@"MKMapCameraBoundaryMapRectHeight"];
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    MKMapRect rect = MKMapRectMake([coder decodeDoubleForKey:@"MKMapCameraBoundaryMapRectX"], [coder decodeDoubleForKey:@"MKMapCameraBoundaryMapRectY"],
                                   [coder decodeDoubleForKey:@"MKMapCameraBoundaryMapRectWidth"], [coder decodeDoubleForKey:@"MKMapCameraBoundaryMapRectHeight"]);
    if (!(self = [self initWithMapRect:rect])) return nil;
    _region.center = CLLocationCoordinate2DMake([coder decodeDoubleForKey:@"MKMapCameraBoundaryRegionLatitude"], [coder decodeDoubleForKey:@"MKMapCameraBoundaryRegionLongitude"]);
    _region.span = MKCoordinateSpanMake([coder decodeDoubleForKey:@"MKMapCameraBoundaryRegionLatitudeSpan"], [coder decodeDoubleForKey:@"MKMapCameraBoundaryRegionLongitudeSpan"]);
    return self;
}
@end

#pragma mark Distances

@implementation MKDistanceFormatter
@synthesize locale = _locale, units = _units, unitStyle = _unitStyle;
- (NSLocale *)locale { return _locale ?: NSLocale.currentLocale; }
- (void)setLocale:(NSLocale *)locale { _locale = [locale copy]; }
- (NSString *)stringFromDistance:(CLLocationDistance)distance { return MKCopyDistanceText(distance, self.locale, (NSInteger)_units, (NSInteger)_unitStyle); }
- (CLLocationDistance)distanceFromString:(NSString *)text { return MKDistanceInText(text ?: @""); }
- (NSString *)stringForObjectValue:(id)object { return [object isKindOfClass:NSNumber.class] ? [self stringFromDistance:[object doubleValue]] : nil; }
- (BOOL)getObjectValue:(id *)object forString:(NSString *)text errorDescription:(NSString **)error {
    double distance = [self distanceFromString:text];
    if (distance < 0) return NO;
    if (object) *object = @(distance);
    return YES;
}
- (id)copyWithZone:(NSZone *)zone {
    MKDistanceFormatter *copy = [self.class new];
    copy->_locale = _locale;
    copy->_units = _units;
    copy->_unitStyle = _unitStyle;
    return copy;
}
- (void)encodeWithCoder:(NSCoder *)coder {
    [super encodeWithCoder:coder];
    [coder encodeObject:_locale forKey:@"locale"];
    [coder encodeInteger:(NSInteger)_units forKey:@"units"];
    [coder encodeInteger:(NSInteger)_unitStyle forKey:@"unitStyle"];
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    if (!(self = [super initWithCoder:coder])) return nil;
    _locale = [coder decodeObjectOfClass:NSLocale.class forKey:@"locale"];
    _units = (MKDistanceFormatterUnits)[coder decodeIntegerForKey:@"units"];
    _unitStyle = (MKDistanceFormatterUnitStyle)[coder decodeIntegerForKey:@"unitStyle"];
    return self;
}
@end

#pragma mark Map types

MKMapType MKMapTypeForConfiguration(MKMapConfiguration *configuration) {
    BOOL isRealistic = configuration.elevationStyle == MKMapElevationStyleRealistic;
    if ([configuration isKindOfClass:MKImageryMapConfiguration.class]) return isRealistic ? MKMapTypeSatelliteFlyover : MKMapTypeSatellite;
    if ([configuration isKindOfClass:MKHybridMapConfiguration.class]) return isRealistic ? MKMapTypeHybridFlyover : MKMapTypeHybrid;
    return ((MKStandardMapConfiguration *)configuration).emphasisStyle == MKStandardMapEmphasisStyleMuted ? MKMapTypeMutedStandard : MKMapTypeStandard;
}
MKMapConfiguration *MKConfigurationForMapType(MKMapType type, MKMapConfiguration *old) {
    MKMapElevationStyle realistic = MKMapElevationStyleRealistic, flat = MKMapElevationStyleFlat;
    MKMapConfiguration *new;
    switch (type) {
        case MKMapTypeSatellite: return [MKImageryMapConfiguration alloc].init;
        case MKMapTypeSatelliteFlyover: return [[MKImageryMapConfiguration alloc] initWithElevationStyle:realistic];
        case MKMapTypeHybrid: new = [[MKHybridMapConfiguration alloc] initWithElevationStyle:flat]; break;
        case MKMapTypeHybridFlyover: new = [[MKHybridMapConfiguration alloc] initWithElevationStyle:realistic]; break;
        case MKMapTypeMutedStandard: new = [[MKStandardMapConfiguration alloc] initWithEmphasisStyle:MKStandardMapEmphasisStyleMuted]; break;
        default: new = [[MKStandardMapConfiguration alloc] initWithElevationStyle:flat]; break;
    }
    if (old && ![old isKindOfClass:MKImageryMapConfiguration.class]) {
        ((MKStandardMapConfiguration *)new).pointOfInterestFilter = ((MKStandardMapConfiguration *)old).pointOfInterestFilter;
        ((MKStandardMapConfiguration *)new).showsTraffic = ((MKStandardMapConfiguration *)old).showsTraffic;
    }
    return new;
}
