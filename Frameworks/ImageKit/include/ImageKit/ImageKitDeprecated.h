#pragma once
#include <os/availability.h>
#include <AvailabilityMacros.h>
#include <ImageKit/ImageKitBase.h>
#ifdef __OBJC__

@class NSString;
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__
extern NSString *const IKPictureTakerShowAddressBookPicture __attribute__((deprecated("No longer supported.")));
#else
API_UNAVAILABLE(ios) extern int *const IKPictureTakerShowAddressBookPicture __attribute__((deprecated("No longer supported.")));
#endif
#ifdef __OBJC__
extern NSString *const IKPictureTakerShowEmptyPicture __attribute__((deprecated("No longer supported.")));
#else
API_UNAVAILABLE(ios) extern int *const IKPictureTakerShowEmptyPicture __attribute__((deprecated("No longer supported.")));
#endif
#ifdef __OBJC__
extern NSString *const IKPictureTakerCropAreaSizeKey __attribute__((deprecated("No longer supported.")));
#else
API_UNAVAILABLE(ios) extern int *const IKPictureTakerCropAreaSizeKey __attribute__((deprecated("No longer supported.")));
#endif

#ifdef __cplusplus
}
#endif
