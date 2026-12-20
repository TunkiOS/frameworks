#import <CoreFoundation/CoreFoundation.h>
#import <CoreMIDI/MIDIServices.h>

// The keys of object properties. Each constant is the string the system uses
// as the key in a property list returned by MIDIObjectGetProperties.

const CFStringRef kMIDIPropertyAdvanceScheduleTimeMuSec = CFSTR("scheduleAheadMuSec");
const CFStringRef kMIDIPropertyAssociatedEndpoint = CFSTR("associated endpoint");
const CFStringRef kMIDIPropertyCanRoute = CFSTR("can route");
const CFStringRef kMIDIPropertyConnectionUniqueID = CFSTR("connUniqueID");
const CFStringRef kMIDIPropertyDeviceID = CFSTR("deviceID");
const CFStringRef kMIDIPropertyDisplayName = CFSTR("displayName");
const CFStringRef kMIDIPropertyDriverDeviceEditorApp = CFSTR("editorApp");
const CFStringRef kMIDIPropertyDriverOwner = CFSTR("driver");
const CFStringRef kMIDIPropertyDriverVersion = CFSTR("driverVersion");
const CFStringRef kMIDIPropertyFactoryPatchNameFile = CFSTR("factoryPatchFile");
const CFStringRef kMIDIPropertyImage = CFSTR("image");
const CFStringRef kMIDIPropertyIsBroadcast = CFSTR("broadcast");
const CFStringRef kMIDIPropertyIsDrumMachine = CFSTR("is drum machine");
const CFStringRef kMIDIPropertyIsEffectUnit = CFSTR("is effect unit");
const CFStringRef kMIDIPropertyIsEmbeddedEntity = CFSTR("embedded");
const CFStringRef kMIDIPropertyIsMixer = CFSTR("is mixer");
const CFStringRef kMIDIPropertyIsSampler = CFSTR("is sampler");
const CFStringRef kMIDIPropertyManufacturer = CFSTR("manufacturer");
const CFStringRef kMIDIPropertyMaxReceiveChannels = CFSTR("max receive channels");
const CFStringRef kMIDIPropertyMaxSysExSpeed = CFSTR("maxSysExSpeed");
const CFStringRef kMIDIPropertyMaxTransmitChannels = CFSTR("max transmit channels");
const CFStringRef kMIDIPropertyModel = CFSTR("model");
const CFStringRef kMIDIPropertyName = CFSTR("name");
const CFStringRef kMIDIPropertyNameConfiguration = CFSTR("nameConfiguration");
const CFStringRef kMIDIPropertyNameConfigurationDictionary = CFSTR("nameConfigurationDictionary");
const CFStringRef kMIDIPropertyOffline = CFSTR("offline");
const CFStringRef kMIDIPropertyPanDisruptsStereo = CFSTR("pan disrupts stereo");
const CFStringRef kMIDIPropertyPrivate = CFSTR("private");
const CFStringRef kMIDIPropertyProtocolID = CFSTR("protocol");
const CFStringRef kMIDIPropertyReceiveChannels = CFSTR("receiveChannels");
const CFStringRef kMIDIPropertyReceivesBankSelectLSB = CFSTR("receives bank select LSB");
const CFStringRef kMIDIPropertyReceivesBankSelectMSB = CFSTR("receives bank select MSB");
const CFStringRef kMIDIPropertyReceivesClock = CFSTR("receives clock");
const CFStringRef kMIDIPropertyReceivesMTC = CFSTR("receives MTC");
const CFStringRef kMIDIPropertyReceivesNotes = CFSTR("receives notes");
const CFStringRef kMIDIPropertyReceivesProgramChanges = CFSTR("receives program changes");
const CFStringRef kMIDIPropertySingleRealtimeEntity = CFSTR("single realtime entity");
const CFStringRef kMIDIPropertySupportsGeneralMIDI = CFSTR("supports General MIDI");
const CFStringRef kMIDIPropertySupportsMMC = CFSTR("supports MMC");
const CFStringRef kMIDIPropertySupportsShowControl = CFSTR("supports MSC");
const CFStringRef kMIDIPropertyTransmitChannels = CFSTR("transmitChannels");
const CFStringRef kMIDIPropertyTransmitsBankSelectLSB = CFSTR("transmits bank select LSB");
const CFStringRef kMIDIPropertyTransmitsBankSelectMSB = CFSTR("transmits bank select MSB");
const CFStringRef kMIDIPropertyTransmitsClock = CFSTR("transmits clock");
const CFStringRef kMIDIPropertyTransmitsMTC = CFSTR("transmits MTC");
const CFStringRef kMIDIPropertyTransmitsNotes = CFSTR("transmits notes");
const CFStringRef kMIDIPropertyTransmitsProgramChanges = CFSTR("transmits program changes");
const CFStringRef kMIDIPropertyUMPActiveGroupBitmap = CFSTR("active group bitmap");
const CFStringRef kMIDIPropertyUMPCanTransmitGroupless = CFSTR("ump endpoint");
const CFStringRef kMIDIPropertyUniqueID = CFSTR("uniqueID");
const CFStringRef kMIDIPropertyUserPatchNameFile = CFSTR("userPatchFile");
