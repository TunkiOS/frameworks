#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// A filter a layer applies, as the system keeps it for its materials: a
/// name and its inputs, set by key ("inputRadius" for a "gaussianBlur",
/// "inputAmount" for a "colorSaturate"). Not part of the public SDK.
@interface CAFilter : NSObject <NSCopying>

/// Makes a filter of a kind.
+ (CAFilter *)filterWithType:(NSString *)type NS_SWIFT_NAME(filter(type:));
/// Makes a filter of a kind.
+ (CAFilter *)filterWithName:(NSString *)name NS_SWIFT_NAME(filter(name:));
/// The kinds of filter there are; none are listed here.
+ (NSArray<NSString *> *)filterTypes;

/// The kind of filter.
@property (readonly, copy) NSString *type;
/// The name of the filter, which is its kind until set.
@property (copy) NSString *name;
/// Whether the filter applies.
@property (getter=isEnabled) BOOL enabled;

/// Gives inputs the values they start with; none have defaults here.
- (void)setDefaults;

@end

NS_ASSUME_NONNULL_END
