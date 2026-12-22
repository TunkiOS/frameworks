#pragma once
#include <os/availability.h>
#include <CoreMediaIO/CMIOHardwareObject.h>

typedef CMIOObjectID CMIOControlID;

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kCMIOControlClassID = 'actl',
    kCMIOBooleanControlClassID = 'togl',
    kCMIOSelectorControlClassID = 'slct',
    kCMIOFeatureControlClassID = 'ftct'
};

enum {
    kCMIOJackControlClassID = 'jack',
    kCMIODirectionControlClassID = 'dire'
};

enum {
    kCMIODataSourceControlClassID = 'dsrc',
    kCMIODataDestinationControlClassID = 'dest'
};

enum {
    kCMIOBlackLevelControlClassID = 'bklv',
    kCMIOWhiteLevelControlClassID = 'whlv',
    kCMIOHueControlClassID = 'hue ',
    kCMIOSaturationControlClassID = 'satu',
    kCMIOContrastControlClassID = 'ctst',
    kCMIOSharpnessControlClassID = 'shrp',
    kCMIOBrightnessControlClassID = 'brit',
    kCMIOGainControlClassID = 'gain',
    kCMIOIrisControlClassID = 'iris',
    kCMIOShutterControlClassID = 'shtr',
    kCMIOExposureControlClassID = 'xpsr',
    kCMIOWhiteBalanceUControlClassID = 'whbu',
    kCMIOWhiteBalanceVControlClassID = 'whbv',
    kCMIOWhiteBalanceControlClassID = 'whbl',
    kCMIOGammaControlClassID = 'gmma',
    kCMIOTemperatureControlClassID = 'temp',
    kCMIOZoomControlClassID = 'zoom',
    kCMIOFocusControlClassID = 'fcus',
    kCMIOPanControlClassID = 'pan ',
    kCMIOTiltControlClassID = 'tilt',
    kCMIOOpticalFilterClassID = 'opft',
    kCMIOBacklightCompensationControlClassID = 'bklt',
    kCMIOPowerLineFrequencyControlClassID = 'pwfq',
    kCMIONoiseReductionControlClassID = 's2nr',
    kCMIOPanTiltAbsoluteControlClassID = 'ptab',
    kCMIOPanTiltRelativeControlClassID = 'ptrl',
    kCMIOZoomRelativeControlClassID = 'zomr',
    kCMIORollAbsoluteControlClassID = 'rola'
};

enum {
    kCMIOControlPropertyScope = 'cscp',
    kCMIOControlPropertyElement = 'celm',
    kCMIOControlPropertyVariant = 'cvar'
};

enum {
    kCMIOBooleanControlPropertyValue = 'bcvl'
};

enum {
    kCMIOSelectorControlPropertyCurrentItem = 'scci',
    kCMIOSelectorControlPropertyAvailableItems = 'scai',
    kCMIOSelectorControlPropertyItemName = 'scin',
    kCMIOSelectorControlPropertyAvailableItemNames = 'scan'
};

enum {
    kCMIOFeatureControlPropertyOnOff = 'fcoo',
    kCMIOFeatureControlPropertyAutomaticManual = 'fcam',
    kCMIOFeatureControlPropertyAbsoluteNative = 'fcna',
    kCMIOFeatureControlPropertyTune = 'fctn',
    kCMIOFeatureControlPropertyNativeValue = 'fcnv',
    kCMIOFeatureControlPropertyAbsoluteValue = 'fcav',
    kCMIOFeatureControlPropertyNativeRange = 'fcnr',
    kCMIOFeatureControlPropertyAbsoluteRange = 'fcar',
    kCMIOFeatureControlPropertyConvertNativeToAbsolute = 'fn2a',
    kCMIOFeatureControlPropertyConvertAbsoluteToNative = 'fa2n',
    kCMIOFeatureControlPropertyAbsoluteUnitName = 'fcun',
    kCMIOFeatureControlPropertyNativeData = 'fcnd',
    kCMIOFeatureControlPropertyNativeDataRange = 'fcdr'
};

enum {
    kCMIOExposureControlPropertyRegionOfInterest = 'eroi',
    kCMIOExposureControlPropertyLockThreshold = 'elck',
    kCMIOExposureControlPropertyUnlockThreshold = 'eulk',
    kCMIOExposureControlPropertyTarget = 'etgt',
    kCMIOExposureControlPropertyConvergenceSpeed = 'ecsp',
    kCMIOExposureControlPropertyStability = 'esty',
    kCMIOExposureControlPropertyStable = 'estb',
    kCMIOExposureControlPropertyIntegrationTime = 'eint',
    kCMIOExposureControlPropertyMaximumGain = 'emax'
};

#ifdef __cplusplus
}
#endif
