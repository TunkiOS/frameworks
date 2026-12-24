// Written for this project: Apple publishes no header for this class. The names and types are those the Objective-C runtime
// lists on macOS 27.0.
#import <RunningBoardServices/RBSAttribute.h>

NS_ASSUME_NONNULL_BEGIN

/// An attribute that a name stands for, within a domain of such names that the system defines. Two are equal when their
/// domains, names and source environments are.
__attribute__((visibility("default")))
@interface RBSDomainAttribute : RBSAttribute

/// An attribute of a domain.
+ (instancetype)attributeWithDomain:(nullable NSString *)domain name:(nullable NSString *)name NS_SWIFT_NAME(attribute(domain:name:));
/// An attribute of a domain that only holds for a part of the process that asks.
+ (instancetype)attributeWithDomain:(nullable NSString *)domain name:(nullable NSString *)name sourceEnvironment:(nullable NSString *)sourceEnvironment
    NS_SWIFT_NAME(attribute(domain:name:sourceEnvironment:));

/// The domain that defines the name.
@property (nonatomic, copy, nullable) NSString *domain;
/// The name within the domain.
@property (nonatomic, copy, nullable) NSString *name;
/// The part of the asking process for which the attribute holds.
@property (nonatomic, copy, nullable) NSString *sourceEnvironment;
/// The domain and the name with a period between them. An attribute with a domain and no name raises an exception.
@property (nonatomic, readonly, copy, nullable) NSString *fullyQualifiedName;

@end

NS_ASSUME_NONNULL_END
