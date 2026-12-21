#import <Foundation/Foundation.h>
#import <AppKit/NSController.h>
#import <AppKit/AppKitPlaceholderTypes.h>

NS_ASSUME_NONNULL_BEGIN

/// A controller of user defaults: views bind to "values.<key>", and the
/// initial values stand in for keys the defaults do not have.
@interface NSUserDefaultsController : NSController

/// The controller of the standard user defaults.
@property (class, readonly, strong) NSUserDefaultsController *sharedUserDefaultsController;
/// Makes a controller of the defaults (the standard ones for nil), with the initial values.
- (instancetype)initWithDefaults:(nullable NSUserDefaults *)defaults initialValues:(nullable NSDictionary<NSString *, id> *)initialValues NS_DESIGNATED_INITIALIZER;
/// Makes a controller of the standard defaults from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// The defaults read and written.
@property (readonly, strong) NSUserDefaults *defaults;
/// The values used for keys the defaults do not have.
@property (nullable, copy) NSDictionary<NSString *, id> *initialValues;
/// Whether changes go to the defaults at once.
@property BOOL appliesImmediately;
/// Whether changes are waiting to be saved.
@property (readonly) BOOL hasUnappliedChanges;
/// The object whose keys are the defaults' values.
@property (readonly, strong) id values;
/// Throws away the changes not yet saved.
- (void)revert:(nullable id)sender;
/// Writes the changes to the defaults.
- (void)save:(nullable id)sender;
/// Puts every key back to its initial value.
- (void)revertToInitialValues:(nullable id)sender;

@end

NS_ASSUME_NONNULL_END
