// The constants IOUSBHost exports, with the values the installed library holds.
// Written by Scripts/scaffold-framework.py.
#import <IOUSBHost/IOUSBHost.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"IOKit\"");

const NSTimeInterval IOUSBHostDefaultControlCompletionTimeout = 5;
IOUSBHostDevicePropertyKey _Nonnull IOUSBHostDevicePropertyKeyContainerID = @"kUSBContainerID";
IOUSBHostDevicePropertyKey _Nonnull IOUSBHostDevicePropertyKeyCurrentConfiguration = @"kUSBCurrentConfiguration";
IOUSBHostDevicePropertyKey _Nonnull IOUSBHostDevicePropertyKeySerialNumberString = @"kUSBSerialNumberString";
IOUSBHostDevicePropertyKey _Nonnull IOUSBHostDevicePropertyKeyVendorString = @"kUSBVendorString";
const NSErrorDomain _Nonnull IOUSBHostErrorDomain = @"IOUSBHostErrorDomain";
IOUSBHostInterfacePropertyKey _Nonnull IOUSBHostInterfacePropertyKeyAlternateSetting = @"bAlternateSetting";
IOUSBHostMatchingPropertyKey _Nonnull IOUSBHostMatchingPropertyKeyConfigurationValue = @"bConfigurationValue";
IOUSBHostMatchingPropertyKey _Nonnull IOUSBHostMatchingPropertyKeyDeviceClass = @"bDeviceClass";
IOUSBHostMatchingPropertyKey _Nonnull IOUSBHostMatchingPropertyKeyDeviceProtocol = @"bDeviceProtocol";
IOUSBHostMatchingPropertyKey _Nonnull IOUSBHostMatchingPropertyKeyDeviceReleaseNumber = @"bcdDevice";
IOUSBHostMatchingPropertyKey _Nonnull IOUSBHostMatchingPropertyKeyDeviceSubClass = @"bDeviceSubClass";
IOUSBHostMatchingPropertyKey _Nonnull IOUSBHostMatchingPropertyKeyInterfaceClass = @"bInterfaceClass";
IOUSBHostMatchingPropertyKey _Nonnull IOUSBHostMatchingPropertyKeyInterfaceNumber = @"bInterfaceNumber";
IOUSBHostMatchingPropertyKey _Nonnull IOUSBHostMatchingPropertyKeyInterfaceProtocol = @"bInterfaceProtocol";
IOUSBHostMatchingPropertyKey _Nonnull IOUSBHostMatchingPropertyKeyInterfaceSubClass = @"bInterfaceSubClass";
IOUSBHostMatchingPropertyKey _Nonnull IOUSBHostMatchingPropertyKeyProductID = @"idProduct";
IOUSBHostMatchingPropertyKey _Nonnull IOUSBHostMatchingPropertyKeyProductIDArray = @"idProductArray";
IOUSBHostMatchingPropertyKey _Nonnull IOUSBHostMatchingPropertyKeyProductIDMask = @"idProductMask";
IOUSBHostMatchingPropertyKey _Nonnull IOUSBHostMatchingPropertyKeySpeed = @"USBSpeed";
IOUSBHostMatchingPropertyKey _Nonnull IOUSBHostMatchingPropertyKeyVendorID = @"idVendor";
IOUSBHostPropertyKey _Nonnull IOUSBHostPropertyKeyLocationID = @"locationID";
double IOUSBHostVersionNumber = 1;
const unsigned char IOUSBHostVersionString[];
