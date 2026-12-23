#import <CoreLocation/CoreLocation.h>

// The conditions. They are in Objective-C because Swift programs can't make a CLBeaconIdentityConstraint when the
// class it is a kind of has its -initWithCoder: in Swift: the compiler says the constraint lacks one.

@implementation CLCondition

- (instancetype)init { return [super init]; }
// A condition doesn't change, so it is its own copy.
- (id)copyWithZone:(NSZone *)zone { return self; }
+ (BOOL)supportsSecureCoding { return YES; }
- (instancetype)initWithCoder:(NSCoder *)coder { return [super init]; }
- (void)encodeWithCoder:(NSCoder *)coder {}

@end

// The names of the values in an archive, as the system's library writes them.
static NSString *const LatitudeKey = @"kCircularGeographicConditionCodingKeyCenterLatitude";
static NSString *const LongitudeKey = @"kCircularGeographicConditionCodingKeyCenterLongitude";
static NSString *const RadiusKey = @"kCircularGeographicConditionCodingKeyRadius";
static NSString *const UUIDKey = @"kCLBeaconIdentityConstraintUUID";
static NSString *const MajorKey = @"kCLBeaconIdentityConstraintMajor";
static NSString *const MinorKey = @"kCLBeaconIdentityConstraintMinor";

@implementation CLCircularGeographicCondition

@synthesize center = _center, radius = _radius;

- (instancetype)initWithCenter:(CLLocationCoordinate2D)center radius:(CLLocationDistance)radius {
    // The headers keep programs from calling -init.
    if ((self = [(NSObject *)self init])) {
        _center = center;
        _radius = radius;
    }
    return self;
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    return [self initWithCenter:CLLocationCoordinate2DMake([coder decodeDoubleForKey:LatitudeKey], [coder decodeDoubleForKey:LongitudeKey])
                         radius:[coder decodeDoubleForKey:RadiusKey]];
}

- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeDouble:_center.latitude forKey:LatitudeKey];
    [coder encodeDouble:_center.longitude forKey:LongitudeKey];
    [coder encodeDouble:_radius forKey:RadiusKey];
}

+ (BOOL)supportsSecureCoding { return YES; }

- (BOOL)isEqual:(id)object {
    if (![object isKindOfClass:[CLCircularGeographicCondition class]]) return NO;
    CLCircularGeographicCondition *other = object;
    return _center.latitude == other.center.latitude && _center.longitude == other.center.longitude && _radius == other.radius;
}

- (NSUInteger)hash { return @(_center.latitude).hash ^ @(_center.longitude).hash * 31 ^ @(_radius).hash * 961; }

- (NSString *)description {
    return [NSString stringWithFormat:@"CLCircularGeographicCondition(center:<%+.8f, %+.8f>, radius: %.2fm)",
                                      _center.latitude, _center.longitude, _radius];
}

@end

@implementation CLBeaconIdentityCondition

@synthesize UUID = _UUID, major = _major, minor = _minor;

- (instancetype)initWithUUID:(NSUUID *)uuid optionalMajor:(NSNumber *)major optionalMinor:(NSNumber *)minor {
    if ((self = [(NSObject *)self init])) {
        _UUID = [uuid copy];
        _major = [major copy];
        _minor = [minor copy];
    }
    return self;
}

- (instancetype)initWithUUID:(NSUUID *)uuid { return [self initWithUUID:uuid optionalMajor:nil optionalMinor:nil]; }

- (instancetype)initWithUUID:(NSUUID *)uuid major:(CLBeaconMajorValue)major {
    return [self initWithUUID:uuid optionalMajor:@(major) optionalMinor:nil];
}

- (instancetype)initWithUUID:(NSUUID *)uuid major:(CLBeaconMajorValue)major minor:(CLBeaconMinorValue)minor {
    return [self initWithUUID:uuid optionalMajor:@(major) optionalMinor:@(minor)];
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    return [self initWithUUID:[coder decodeObjectOfClass:[NSUUID class] forKey:UUIDKey]
                optionalMajor:[coder decodeObjectOfClass:[NSNumber class] forKey:MajorKey]
                optionalMinor:[coder decodeObjectOfClass:[NSNumber class] forKey:MinorKey]];
}

- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeObject:_UUID forKey:UUIDKey];
    [coder encodeObject:_major forKey:MajorKey];
    [coder encodeObject:_minor forKey:MinorKey];
}

+ (BOOL)supportsSecureCoding { return YES; }

static BOOL IsSame(id a, id b) { return a == b || [a isEqual:b]; }

- (BOOL)isEqual:(id)object {
    if (![object isKindOfClass:[CLBeaconIdentityCondition class]]) return NO;
    CLBeaconIdentityCondition *other = object;
    return IsSame(_UUID, other.UUID) && IsSame(_major, other.major) && IsSame(_minor, other.minor);
}

- (NSUInteger)hash { return _UUID.hash ^ _major.hash * 31 ^ _minor.hash * 961; }

- (NSString *)description {
    return [NSString stringWithFormat:@"CLBeaconIdentityCondition (uuid:%@, major:%@, minor:%@)", _UUID.UUIDString, _major, _minor];
}

@end

@implementation CLBeaconIdentityConstraint
@end
