#import <Foundation/Foundation.h>
#import <iPod/iPod.h>

#define HIDDEN __attribute__((visibility("hidden")))

/// Whether a disk is an iPod, by what it says of itself.
extern HIDDEN BOOL PodIsPod(NSString *vendor, NSString *model);
/// The number for a serial number.
extern HIDDEN uint64_t PodNumberOfSerial(NSString *serial);

/// A copy of the switches that are kept for an iPod, in an object.
extern HIDDEN id PodPreferencesCreate(uint64_t identifier) NS_RETURNS_RETAINED;
extern HIDDEN void PodPreferencesKeep(id preferences, uint64_t identifier);
/// The value for a key, or -1 if there is none.
extern HIDDEN int PodPreferencesGet(id preferences, NSInteger key);
extern HIDDEN void PodPreferencesSet(id preferences, NSInteger key, uint8_t value);
