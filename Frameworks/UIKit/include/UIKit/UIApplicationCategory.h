#import <Foundation/Foundation.h>
#import <UIKit/UIApplication.h>

NS_ASSUME_NONNULL_BEGIN

/// A kind of app the user can pick a default of.
typedef NS_ENUM(NSInteger, UIApplicationCategory) {
    /// The default web browser.
    UIApplicationCategoryWebBrowser = 1
} API_AVAILABLE(ios(18.2)) API_UNAVAILABLE(macCatalyst, visionos, watchos, tvos) NS_SWIFT_NAME(UIApplication.Category);

/// Whether the app is the user's default of a category.
typedef NS_ENUM(NSInteger, UIApplicationCategoryDefaultStatus) {
    /// The system cannot say.
    UIApplicationCategoryDefaultStatusUnavailable,
    /// The app is the default.
    UIApplicationCategoryDefaultStatusIsDefault,
    /// Another app is the default.
    UIApplicationCategoryDefaultStatusNotDefault
} API_AVAILABLE(ios(18.2)) API_UNAVAILABLE(macCatalyst, visionos, watchos, tvos) NS_SWIFT_NAME(UIApplication.CategoryDefaultStatus);

/// The domain of the errors asking for a default status gives.
extern NSErrorDomain const UIApplicationCategoryDefaultErrorDomain API_AVAILABLE(ios(18.2)) API_UNAVAILABLE(macCatalyst, visionos, watchos, tvos) NS_SWIFT_NONISOLATED;

/// Why asking for a default status failed.
typedef NS_ERROR_ENUM(UIApplicationCategoryDefaultErrorDomain, UIApplicationCategoryDefaultErrorCode) {
    /// The app asked too often.
    UIApplicationCategoryDefaultErrorRateLimited = 1,
} API_AVAILABLE(ios(18.2)) API_UNAVAILABLE(macCatalyst, visionos, watchos, tvos) NS_SWIFT_NAME(UIApplication.CategoryDefaultError);

/// The error key of the date after which the app may ask again.
extern NSErrorUserInfoKey const UIApplicationCategoryDefaultRetryAvailabilityDateErrorKey NS_SWIFT_NONISOLATED NS_REFINED_FOR_SWIFT API_AVAILABLE(ios(18.2)) API_UNAVAILABLE(macCatalyst, visionos, watchos, tvos);
/// The error key of the date of the last status given.
extern NSErrorUserInfoKey const UIApplicationCategoryDefaultStatusLastProvidedDateErrorKey NS_SWIFT_NONISOLATED NS_REFINED_FOR_SWIFT API_AVAILABLE(ios(18.2)) API_UNAVAILABLE(macCatalyst, visionos, watchos, tvos);

/// Asking whether the app is a default.
@interface UIApplication (UIApplicationCategoryDefault)
/// Whether the app is the user's default of a category; unavailable here, as
/// no default apps are recorded, with no error.
- (UIApplicationCategoryDefaultStatus)defaultStatusForCategory:(UIApplicationCategory)category error:(NSError **)error NS_REFINED_FOR_SWIFT API_AVAILABLE(ios(18.2)) API_UNAVAILABLE(macCatalyst, visionos, watchos, tvos);
@end

NS_ASSUME_NONNULL_END
