#import <QuartzCore/CALayer.h>
#import <QuartzCore/CAMediaTiming.h>

NS_ASSUME_NONNULL_BEGIN

/// A source of one kind of particle for an emitter layer. Each value comes
/// with a range, the most a particle may differ from it, or a speed, how
/// fast it changes during the particle's life. The cell keeps the values;
/// no particles are made.
API_AVAILABLE(macos(10.6), ios(5.0), macCatalyst(13.1))
@interface CAEmitterCell : NSObject <NSSecureCoding, CAMediaTiming>
{
@private
  void *_attr[2];
  void *_state;
  uint32_t _flags;
}

/// Makes a cell from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder;

/// Makes a cell with default values.
+ (instancetype)emitterCell NS_SWIFT_NAME(emitterCell());
/// The value a key has before it is set, for the keys that have one; nil for the rest.
+ (nullable id)defaultValueForKey:(NSString *)key;
/// Whether a value has been set on this cell, and so belongs in an archive of it.
- (BOOL)shouldArchiveValueForKey:(NSString *)key;

/// A name for finding the cell.
@property (nullable, copy) NSString *name;
/// Whether the cell makes particles; yes at first.
@property (getter=isEnabled) BOOL enabled;
/// How many particles are made each second.
@property float birthRate;
/// How many seconds a particle lives.
@property float lifetime;
/// The most a particle's lifetime may differ from the cell's.
@property float lifetimeRange;
/// The latitude of the direction particles leave in, in radians.
@property CGFloat emissionLatitude;
/// The longitude of the direction particles leave in, in radians.
@property CGFloat emissionLongitude;
/// The angle of the cone around that direction in which particles leave, in radians.
@property CGFloat emissionRange;
/// The speed particles leave at.
@property CGFloat velocity;
/// The most a particle's speed may differ from the cell's.
@property CGFloat velocityRange;
/// The acceleration along the x axis.
@property CGFloat xAcceleration;
/// The acceleration along the y axis.
@property CGFloat yAcceleration;
/// The acceleration along the z axis.
@property CGFloat zAcceleration;
/// A multiplier for the size of the particles; 1 at first.
@property CGFloat scale;
/// The most a particle's scale may differ from the cell's.
@property CGFloat scaleRange;
/// How fast a particle's scale changes each second.
@property CGFloat scaleSpeed;
/// How fast particles turn, in radians a second.
@property CGFloat spin;
/// The most a particle's spin may differ from the cell's.
@property CGFloat spinRange;
/// The color particles are multiplied by; opaque white at first.
@property (nullable) CGColorRef color;
/// The most a particle's red component may differ from the cell's color.
@property float redRange;
/// The most a particle's green component may differ from the cell's color.
@property float greenRange;
/// The most a particle's blue component may differ from the cell's color.
@property float blueRange;
/// The most a particle's alpha may differ from the cell's color.
@property float alphaRange;
/// How fast the red component changes each second.
@property float redSpeed;
/// How fast the green component changes each second.
@property float greenSpeed;
/// How fast the blue component changes each second.
@property float blueSpeed;
/// How fast alpha changes each second.
@property float alphaSpeed;
/// The image each particle shows.
@property (nullable, strong) id contents;
/// The part of the contents shown, in unit coordinates.
@property CGRect contentsRect;
/// The pixels of the contents per point; 1 at first.
@property CGFloat contentsScale;
/// The filter used when particles are drawn smaller; linear at first.
@property (copy) NSString *minificationFilter;
/// The filter used when particles are drawn larger; linear at first.
@property (copy) NSString *magnificationFilter;
/// A bias applied to the minification filter's choice of detail.
@property float minificationFilterBias;
/// Cells whose particles are made by each particle of this one.
@property (nullable, copy) NSArray<CAEmitterCell *> *emitterCells;
/// A dictionary of values for the cell's properties.
@property (nullable, copy) NSDictionary *style;

@end

NS_ASSUME_NONNULL_END
