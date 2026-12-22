#import <Foundation/Foundation.h>
#import <AppKit/NSArrayController.h>
#import <AppKit/AppKitPlaceholderTypes.h>

NS_ASSUME_NONNULL_BEGIN

/// One entry of a dictionary controller's dictionary, as the controller
/// arranges it: changing its key or value changes the dictionary.
API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(macCatalyst)
@interface NSDictionaryControllerKeyValuePair : NSObject
- (instancetype)init NS_UNAVAILABLE;
/// The entry's key; setting it moves the value to the new key.
@property (nullable, copy) NSString *key;
/// The entry's value; setting it stores the value under the key.
@property (nullable, strong) id value;
/// The name shown for the key: the controller's localized name for it, or the key.
@property (nullable, copy) NSString *localizedKey;
/// Whether the key is one of the controller's included keys.
@property (readonly, getter=isExplicitlyIncluded) BOOL explicitlyIncluded;
@end

/// A controller of a dictionary, arranged as key-value pairs: the
/// dictionary's entries, with included keys always shown and excluded keys
/// never shown.
API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(macCatalyst)
@interface NSDictionaryController : NSArrayController
/// A new pair with no key or value, linked to the controller.
- (NSDictionaryControllerKeyValuePair *)newObject;
/// The key a new entry gets; "key" unless set.
@property (copy) NSString *initialKey;
/// The value a new entry gets; "value" unless set.
@property (strong) id initialValue;
/// Keys that always have a pair, present in the dictionary or not.
@property (copy) NSArray<NSString *> *includedKeys;
/// Keys that never have a pair.
@property (copy) NSArray<NSString *> *excludedKeys;
/// The names shown for keys, by key.
@property (copy) NSDictionary<NSString *, NSString *> *localizedKeyDictionary;
/// The strings table names for keys are looked up in, or nil.
@property (nullable, copy) NSString *localizedKeyTable;
@end

NS_ASSUME_NONNULL_END
