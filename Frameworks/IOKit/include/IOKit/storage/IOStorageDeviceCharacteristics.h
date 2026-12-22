#pragma once
#include <os/availability.h>
#include <TargetConditionals.h>
#include <IOKit/storage/IOStorageProtocolCharacteristics.h>

#define kIOPropertyDeviceCharacteristicsKey "Device Characteristics"
#define kIOPropertyVendorNameKey "Vendor Name"
#define kIOPropertyProductNameKey "Product Name"
#define kIOPropertyProductRevisionLevelKey "Product Revision Level"
#define kIOPropertyProductSerialNumberKey "Serial Number"
#define kIOPropertySupportedCDFeaturesKey "CD Features"
#define kIOPropertySupportedDVDFeaturesKey "DVD Features"
#define kIOPropertySupportedBDFeaturesKey "BD Features"
#define kIOPropertyRigidDiskGeometryKey "Rigid Disk Geometry"
#define kIOPropertySectorCountPerTrackKey "Sector Count per Track"
#define kIOPropertyHeadCountKey "Head Count"
#define kIOPropertyCylinderCountKey "Cylinder Count"
#define kIOPropertyBytesPerPhysicalSectorKey "Bytes per Physical Sector"
#define kIOPropertyPhysicalBlockSizeKey "Physical Block Size"
#define kIOPropertyLogicalBlockSizeKey "Logical Block Size"
#define kIOPropertyTargetDiskModeKey "Target Disk Mode"
#define kIOPropertyInvalidStartupDiskKey "Invalid Startup Disk"
#define kIOPropertyMediumTypeKey "Medium Type"
#define kIOPropertyMediumTypeRotationalKey "Rotational"
#define kIOPropertyMediumTypeSolidStateKey "Solid State"
#define kIOPropertyMediumRotationRateKey "Rotation Rate"
