#import <UIKit/UIKit.h>

// The factory and the archive reader are written here: Swift sees a class
// factory as an initializer, and an initializer in a category cannot be
// written in Swift.
@implementation UITraitCollection (UIBarTraitsCoding)

+ (UITraitCollection *)traitCollectionWithTabAccessoryEnvironment:(UITabAccessoryEnvironment)tabAccessoryEnvironment {
    return [UITraitCollection traitCollectionWithTraits:^(id<UIMutableTraits> traits) {
        [traits setNSIntegerValue:tabAccessoryEnvironment forTrait:[UITraitTabAccessoryEnvironment class]];
    }];
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    self = [self init];
    [self _compatReadFromCoder:coder];
    return self;
}

@end
