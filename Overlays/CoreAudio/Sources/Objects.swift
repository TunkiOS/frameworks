import Foundation

// The audio hardware's API is macOS's alone.
#if os(macOS)

// The audio hardware's objects as classes, each property a selector of
// AudioHardware.h read or written with AudioObjectGetPropertyData and
// AudioObjectSetPropertyData.

/// The class of the object `id` is, by the Core Audio class it reports.
func audioObject(_ id: AudioObjectID) -> AudioHardwareObject {
    if id == kAudioObjectSystemObject {
        return AudioHardwareSystem.shared
    }
    let properties = Properties(id: id)
    let classID = (try? properties.get(global(kAudioObjectPropertyClass), AudioClassID(0))) ?? 0
    let baseClassID = (try? properties.get(global(kAudioObjectPropertyBaseClass), AudioClassID(0))) ?? 0
    switch classID {
    /// The k audio aggregate device class id case.
    case kAudioAggregateDeviceClassID: return AudioHardwareAggregateDevice(id: id)
    /// The k audio device class id case.
    case kAudioDeviceClassID, kAudioEndPointDeviceClassID, kAudioEndPointClassID, kAudioSubDeviceClassID: return AudioHardwareDevice(id: id)
    /// The k audio clock device class id case.
    case kAudioClockDeviceClassID: return AudioHardwareClock(id: id)
    /// The k audio box class id case.
    case kAudioBoxClassID: return AudioHardwareBox(id: id)
    /// The k audio plug in class id case.
    case kAudioPlugInClassID, kAudioTransportManagerClassID: return AudioHardwarePlugin(id: id)
    /// The k audio stream class id case.
    case kAudioStreamClassID: return AudioHardwareStream(id: id)
    /// The k audio process class id case.
    case kAudioProcessClassID: return AudioHardwareProcess(id: id)
    /// The k audio tap class id case.
    case kAudioTapClassID, kAudioSubTapClassID: return AudioHardwareTap(id: id)
    default: break
    }
    switch baseClassID {
    /// The k audio device class id case.
    case kAudioDeviceClassID, kAudioAggregateDeviceClassID: return AudioHardwareDevice(id: id)
    /// The k audio plug in class id case.
    case kAudioPlugInClassID: return AudioHardwarePlugin(id: id)
    /// The k audio object class id case.
    case kAudioObjectClassID where classID == kAudioControlClassID: return AudioHardwareControl(id: id)
    default: break
    }
    // Controls have many classes, each derived from a control class.
    if baseClassID == kAudioControlClassID || [kAudioLevelControlClassID, kAudioBooleanControlClassID, kAudioSelectorControlClassID,
                                               kAudioSliderControlClassID, kAudioStereoPanControlClassID].contains(baseClassID) {
        return AudioHardwareControl(id: id)
    }
    return AudioHardwareObject(id: id)
}

func makeDevice(_ id: AudioObjectID) -> AudioHardwareDevice {
    audioObject(id) as? AudioHardwareDevice ?? AudioHardwareDevice(id: id)
}

func makeClock(_ id: AudioObjectID) -> AudioHardwareClock {
    audioObject(id) as? AudioHardwareClock ?? AudioHardwareClock(id: id)
}

/// A system translation of a UID to an object, nil for none.
private func system(_ selector: AudioObjectPropertySelector, _ uid: String) throws -> AudioObjectID? {
    try Properties(id: AudioObjectID(kAudioObjectSystemObject)).translate(global(selector), uid)
}

/// The clock or device of a UID.
func clockOrDevice(uid: String) throws -> AudioHardwareClock? {
    if let id = try system(kAudioHardwarePropertyTranslateUIDToDevice, uid) {
        return makeDevice(id)
    }
    return try system(kAudioHardwarePropertyTranslateUIDToClockDevice, uid).map(makeClock)
}

/// A listener block registered for an address on a queue.
private struct Listener {
    let address: AudioObjectPropertyAddress
    let queue: DispatchQueue?
    let block: AudioObjectPropertyListenerBlock
}

/// A node of the audio hardware tree, identified by its object ID, with the properties every object has.
open class AudioHardwareObject: @unchecked Sendable {
    /// The object ID this object stands for.
    public final let id: AudioObjectID

    var properties: Properties { Properties(id: id) }

    private let lock = NSLock()
    private var storedDelegates: [any PropertyListenerDelegate] = []
    private var listeners: [Listener] = []

    /// Who's told of changes to the properties listened for.
    public var delegates: [any PropertyListenerDelegate] {
        get { lock.withLock { storedDelegates } }
        set(newDelegates) { lock.withLock { storedDelegates = newDelegates } }
    }

    /// The object's base class ID.
    open var baseClassID: AudioClassID {
        get throws { try properties.get(global(kAudioObjectPropertyBaseClass), AudioClassID(0)) }
    }

    /// The object's class ID.
    open var classID: AudioClassID {
        get throws { try properties.get(global(kAudioObjectPropertyClass), AudioClassID(0)) }
    }

    /// The object's owner.
    open var owner: AudioHardwareObject? {
        get throws {
            let owner = try properties.get(global(kAudioObjectPropertyOwner), AudioObjectID(kAudioObjectUnknown))
            return owner == kAudioObjectUnknown ? nil : audioObject(owner)
        }
    }

    /// The object's name.
    open var name: String {
        get throws { try properties.string(global(kAudioObjectPropertyName)) }
    }

    /// The object's model name.
    open var modelName: String {
        get throws { try properties.string(global(kAudioObjectPropertyModelName)) }
    }

    /// The object's manufacturer.
    open var manufacturer: String {
        get throws { try properties.string(global(kAudioObjectPropertyManufacturer)) }
    }

    /// The object's owned objects.
    open var ownedObjects: [AudioHardwareObject] {
        get throws { try properties.ids(global(kAudioObjectPropertyOwnedObjects)).map(audioObject) }
    }

    /// Whether the object is identifying.
    open var isIdentifying: Bool {
        get throws { try properties.bool(global(kAudioObjectPropertyIdentify)) }
    }

    /// The object's serial number.
    open var serialNumber: String {
        get throws { try properties.string(global(kAudioObjectPropertySerialNumber)) }
    }

    /// The object's firmware version.
    open var firmwareVersion: String {
        get throws { try properties.string(global(kAudioObjectPropertyFirmwareVersion)) }
    }

    /// The object's creator bundle ID.
    open var creatorBundleID: String {
        get throws { try properties.string(global(kAudioObjectPropertyCreator)) }
    }

    /// Sets the name.
    open func setName(_ name: String) throws {
        try properties.setObject(global(kAudioObjectPropertyName), name as CFString)
    }

    /// Sets whether the object is identifying.
    open func setIsIdentifying(_ isIdentifying: Bool) throws {
        try properties.setBool(global(kAudioObjectPropertyIdentify), isIdentifying)
    }

    /// Sets the creator bundle ID.
    open func setCreatorBundleID(_ ID: String) throws {
        try properties.setObject(global(kAudioObjectPropertyCreator), ID as CFString)
    }

    /// Creates a value from the arguments given.
    public init(id: AudioObjectID) {
        self.id = id
    }

    /// Whether the object has the property.
    open func hasProperty(address: AudioObjectPropertyAddress) -> Bool {
        properties.has(address)
    }

    /// Whether the property can be set.
    open func isPropertySettable(address: AudioObjectPropertyAddress) throws -> Bool {
        var address = address
        var settable: DarwinBoolean = false
        try check(AudioObjectIsPropertySettable(id, &address, &settable))
        return settable.boolValue
    }

    /// The size in bytes of the property's data.
    open func propertyDataSize(address: AudioObjectPropertyAddress, qualifier: Data? = nil) throws -> Int {
        try properties.size(address, qualifier: qualifier)
    }

    /// The raw bytes of the property.
    open func propertyData(address: AudioObjectPropertyAddress, qualifier: Data? = nil) throws -> Data {
        try properties.data(address, qualifier: qualifier)
    }

    /// Sets the property data.
    open func setPropertyData(address: AudioObjectPropertyAddress, qualifier: Data? = nil, data: Data) throws {
        try properties.setData(address, qualifier: qualifier, data)
    }

    /// Sets the property and reads back what it then is, the device having
    /// applied it (the value it took may differ from the one asked for).
    open func setPropertyData(address: AudioObjectPropertyAddress, qualifier: Data? = nil, data: inout Data) async throws {
        try properties.setData(address, qualifier: qualifier, data)
        if let current = try? properties.data(address, qualifier: qualifier) {
            data = current
        }
    }

    /// Tells the delegates of changes to these properties, on `dispatchQueue`
    /// (Core Audio's own thread when nil).
    open func addListener(forProperties properties: [AudioObjectPropertyAddress], dispatchQueue: dispatch_queue_t? = nil) throws {
        for address in properties {
            let block: AudioObjectPropertyListenerBlock = { [weak self] count, addresses in
                guard let self else { return }
                let changed = Array(UnsafeBufferPointer(start: addresses, count: Int(count)))
                for delegate in self.delegates {
                    delegate.propertiesChanged(properties: changed)
                }
            }
            var address = address
            try check(AudioObjectAddPropertyListenerBlock(id, &address, dispatchQueue, block))
            lock.withLock { listeners.append(Listener(address: address, queue: dispatchQueue, block: block)) }
        }
    }

    /// Stops telling the delegates about changes to the properties.
    open func removeListener(forProperties properties: [AudioObjectPropertyAddress], dispatchQueue: dispatch_queue_t? = nil) throws {
        for address in properties {
            let removed: [Listener] = lock.withLock {
                let matching = listeners.filter { $0.address == address && $0.queue === dispatchQueue }
                listeners.removeAll { $0.address == address && $0.queue === dispatchQueue }
                return matching
            }
            for listener in removed {
                var address = address
                try check(AudioObjectRemovePropertyListenerBlock(id, &address, dispatchQueue, listener.block))
            }
        }
    }

    deinit {
        for listener in listeners {
            var address = listener.address
            AudioObjectRemovePropertyListenerBlock(id, &address, listener.queue, listener.block)
        }
    }
}

@_inheritsConvenienceInitializers
@available(macOS 15.0, *)
/// The system object, root of the audio hardware tree, from which devices and other objects are found.
open class AudioHardwareSystem: AudioHardwareObject, @unchecked Sendable {
    /// The one system object.
    public static let shared = AudioHardwareSystem(id: AudioObjectID(kAudioObjectSystemObject))

    /// The system's devices.
    open var devices: [AudioHardwareDevice] {
        get throws { try properties.ids(global(kAudioHardwarePropertyDevices)).map(makeDevice) }
    }

    /// The system's plugins.
    open var plugins: [AudioHardwarePlugin] {
        get throws { try properties.ids(global(kAudioHardwarePropertyPlugInList)).map(AudioHardwarePlugin.init) }
    }

    /// The system's boxes.
    open var boxes: [AudioHardwareBox] {
        get throws { try properties.ids(global(kAudioHardwarePropertyBoxList)).map(AudioHardwareBox.init) }
    }

    /// The system's clocks.
    open var clocks: [AudioHardwareClock] {
        get throws { try properties.ids(global(kAudioHardwarePropertyClockDeviceList)).map(makeClock) }
    }

    /// The object IDs of the processes tapped.
    open var processes: [AudioHardwareProcess] {
        get throws { try properties.ids(global(kAudioHardwarePropertyProcessObjectList)).map(AudioHardwareProcess.init) }
    }

    /// The system's taps.
    open var taps: [AudioHardwareTap] {
        get throws { try properties.ids(global(kAudioHardwarePropertyTapList)).map(AudioHardwareTap.init) }
    }

    private func defaultDevice(_ selector: AudioObjectPropertySelector) throws -> AudioHardwareDevice? {
        let id = try properties.get(global(selector), AudioObjectID(kAudioObjectUnknown))
        return id == kAudioObjectUnknown ? nil : makeDevice(id)
    }

    /// The system's default input device.
    open var defaultInputDevice: AudioHardwareDevice? {
        get throws { try defaultDevice(kAudioHardwarePropertyDefaultInputDevice) }
    }

    /// The system's default output device.
    open var defaultOutputDevice: AudioHardwareDevice? {
        get throws { try defaultDevice(kAudioHardwarePropertyDefaultOutputDevice) }
    }

    /// The system's default sound effects device.
    open var defaultSoundEffectsDevice: AudioHardwareDevice? {
        get throws { try defaultDevice(kAudioHardwarePropertyDefaultSystemOutputDevice) }
    }

    /// Whether the system should mix stereo to mono.
    open var shouldMixStereoToMono: Bool {
        get throws { try properties.bool(global(kAudioHardwarePropertyMixStereoToMono)) }
    }

    /// Whether the system is initializing or exiting.
    open var isInitializingOrExiting: Bool {
        get throws { try properties.bool(global(kAudioHardwarePropertyIsInitingOrExiting)) }
    }

    /// Whether the system is process input muted.
    open var isProcessInputMuted: Bool {
        get throws { try properties.bool(global(kAudioHardwarePropertyProcessInputMute)) }
    }

    /// Whether the system allows sleeping.
    open var allowsSleeping: Bool {
        get throws { try properties.bool(global(kAudioHardwarePropertySleepingIsAllowed)) }
    }

    /// Whether the system allows unloading.
    open var allowsUnloading: Bool {
        get throws { try properties.bool(global(kAudioHardwarePropertyUnloadingIsAllowed)) }
    }

    /// Whether the system allows hog mode.
    open var allowsHogMode: Bool {
        get throws { try properties.bool(global(kAudioHardwarePropertyHogModeIsAllowed)) }
    }

    /// The system's power hint.
    open var powerHint: AudioHardwarePowerHint {
        get throws {
            let value = try properties.get(global(kAudioHardwarePropertyPowerHint), UInt32(0))
            return AudioHardwarePowerHint(rawValue: value) ?? .none
        }
    }

    /// Sets the default input device.
    open func setDefaultInputDevice(_ device: AudioHardwareDevice) throws {
        try properties.set(global(kAudioHardwarePropertyDefaultInputDevice), device.id)
    }

    /// Sets the default output device.
    open func setDefaultOutputDevice(_ device: AudioHardwareDevice) throws {
        try properties.set(global(kAudioHardwarePropertyDefaultOutputDevice), device.id)
    }

    /// Sets the default sound effects device.
    open func setDefaultSoundEffectsDevice(_ device: AudioHardwareDevice) throws {
        try properties.set(global(kAudioHardwarePropertyDefaultSystemOutputDevice), device.id)
    }

    /// Sets the should mix stereo to mono.
    open func setShouldMixStereoToMono(_ doMix: Bool) throws {
        try properties.setBool(global(kAudioHardwarePropertyMixStereoToMono), doMix)
    }

    /// Sets whether the object is process input muted.
    open func setIsProcessInputMuted(_ muted: Bool) throws {
        try properties.setBool(global(kAudioHardwarePropertyProcessInputMute), muted)
    }

    /// Sets the allows sleeping.
    open func setAllowsSleeping(_ allowed: Bool) throws {
        try properties.setBool(global(kAudioHardwarePropertySleepingIsAllowed), allowed)
    }

    /// Sets the allows unloading.
    open func setAllowsUnloading(_ allowed: Bool) throws {
        try properties.setBool(global(kAudioHardwarePropertyUnloadingIsAllowed), allowed)
    }

    /// Sets the allows hog mode.
    open func setAllowsHogMode(_ allowed: Bool) throws {
        try properties.setBool(global(kAudioHardwarePropertyHogModeIsAllowed), allowed)
    }

    /// Sets the power hint.
    open func setPowerHint(_ hint: AudioHardwarePowerHint) throws {
        try properties.set(global(kAudioHardwarePropertyPowerHint), hint.rawValue)
    }

    /// Asks the system to unload the audio hardware.
    open func unload() throws {
        try check(AudioHardwareUnload())
    }

    /// Creates the aggregate device.
    open func makeAggregateDevice(description: [String: Any]) throws -> AudioHardwareAggregateDevice? {
        var id = AudioObjectID(kAudioObjectUnknown)
        try check(AudioHardwareCreateAggregateDevice(description as CFDictionary, &id))
        return id == kAudioObjectUnknown ? nil : AudioHardwareAggregateDevice(id: id)
    }

    /// Removes the aggregate device.
    open func destroyAggregateDevice(_ device: AudioHardwareAggregateDevice) throws {
        try check(AudioHardwareDestroyAggregateDevice(device.id))
    }

    /// Creates the process tap.
    open func makeProcessTap(description: CATapDescription) throws -> AudioHardwareTap? {
        var id = AudioObjectID(kAudioObjectUnknown)
        try check(AudioHardwareCreateProcessTap(description, &id))
        return id == kAudioObjectUnknown ? nil : AudioHardwareTap(id: id)
    }

    /// Removes the process tap.
    open func destroyProcessTap(_ tap: AudioHardwareTap) throws {
        try check(AudioHardwareDestroyProcessTap(tap.id))
    }

    /// The device that has the given identifier, nil when there is none.
    open func device(forUID UID: String) throws -> AudioHardwareDevice? {
        try properties.translate(global(kAudioHardwarePropertyTranslateUIDToDevice), UID).map(makeDevice)
    }

    /// The clock that has the given identifier, nil when there is none.
    open func clock(forUID UID: String) throws -> AudioHardwareClock? {
        try properties.translate(global(kAudioHardwarePropertyTranslateUIDToClockDevice), UID).map(makeClock)
    }

    /// The box that has the given identifier, nil when there is none.
    open func box(forUID UID: String) throws -> AudioHardwareBox? {
        try properties.translate(global(kAudioHardwarePropertyTranslateUIDToBox), UID).map(AudioHardwareBox.init)
    }

    /// The tap that has the given identifier, nil when there is none.
    open func tap(forUID UID: String) throws -> AudioHardwareTap? {
        try properties.translate(global(kAudioHardwarePropertyTranslateUIDToTap), UID).map(AudioHardwareTap.init)
    }

    /// The plugin that has the given identifier, nil when there is none.
    open func plugin(forBundleID ID: String) throws -> AudioHardwarePlugin? {
        try properties.translate(global(kAudioHardwarePropertyTranslateBundleIDToPlugIn), ID).map(AudioHardwarePlugin.init)
    }

    /// The process that has the given identifier, nil when there is none.
    open func process(for PID: pid_t) throws -> AudioHardwareProcess? {
        let id = try properties.get(global(kAudioHardwarePropertyTranslatePIDToProcessObject), qualifier: qualifier(PID), AudioObjectID(kAudioObjectUnknown))
        return id == kAudioObjectUnknown ? nil : AudioHardwareProcess(id: id)
    }

    /// Wraps the system with this object ID.
    public override init(id: AudioObjectID) {
        super.init(id: id)
    }
}

@_inheritsConvenienceInitializers
@available(macOS 15.0, *)
/// One direction of audio on a device, with its formats.
open class AudioHardwareStream: AudioHardwareObject, @unchecked Sendable {
    /// Whether the stream is active.
    open var isActive: Bool {
        get throws { try properties.bool(global(kAudioStreamPropertyIsActive)) }
    }

    /// The stream's direction.
    open var direction: AudioHardwareDirection {
        get throws { AudioHardwareDirection(rawValue: try properties.get(global(kAudioStreamPropertyDirection), UInt32(0))) ?? .output }
    }

    /// The stream's terminal type.
    open var terminalType: UInt32 {
        get throws { try properties.get(global(kAudioStreamPropertyTerminalType), UInt32(0)) }
    }

    /// The stream's starting channel.
    open var startingChannel: Int {
        get throws { try properties.int(global(kAudioStreamPropertyStartingChannel)) }
    }

    /// The stream's latency.
    open var latency: Int {
        get throws { try properties.int(global(kAudioStreamPropertyLatency)) }
    }

    /// The stream's virtual format.
    open var virtualFormat: AudioStreamBasicDescription {
        get throws { try properties.get(global(kAudioStreamPropertyVirtualFormat), AudioStreamBasicDescription()) }
    }

    /// The stream's available virtual formats.
    open var availableVirtualFormats: [AudioStreamRangedDescription] {
        get throws { try properties.array(global(kAudioStreamPropertyAvailableVirtualFormats), of: AudioStreamRangedDescription.self) }
    }

    /// The stream's physical format.
    open var physicalFormat: AudioStreamBasicDescription {
        get throws { try properties.get(global(kAudioStreamPropertyPhysicalFormat), AudioStreamBasicDescription()) }
    }

    /// The stream's available physical formats.
    open var availablePhysicalFormats: [AudioStreamRangedDescription] {
        get throws { try properties.array(global(kAudioStreamPropertyAvailablePhysicalFormats), of: AudioStreamRangedDescription.self) }
    }

    /// Sets whether the object is active.
    open func setIsActive(_ active: Bool) throws {
        try properties.setBool(global(kAudioStreamPropertyIsActive), active)
    }

    /// Sets the virtual format.
    open func setVirtualFormat(_ format: AudioStreamBasicDescription) throws {
        try properties.set(global(kAudioStreamPropertyVirtualFormat), format)
    }

    /// Sets the physical format.
    open func setPhysicalFormat(_ format: AudioStreamBasicDescription) throws {
        try properties.set(global(kAudioStreamPropertyPhysicalFormat), format)
    }

    /// Wraps the stream with this object ID.
    public override init(id: AudioObjectID) {
        super.init(id: id)
    }
}

@_inheritsConvenienceInitializers
@available(macOS 15.0, *)
/// A process known to the audio system.
open class AudioHardwareProcess: AudioHardwareObject, @unchecked Sendable {
    /// The process ID.
    open var pid: pid_t {
        get throws { try properties.get(global(kAudioProcessPropertyPID), pid_t(0)) }
    }

    /// The process's bundle ID.
    open var bundleID: String? {
        get throws { try properties.object(global(kAudioProcessPropertyBundleID)) as? String }
    }

    /// The process's devices.
    open var devices: [AudioHardwareDevice] {
        get throws { try properties.ids(global(kAudioProcessPropertyDevices)).map(makeDevice) }
    }

    /// Whether the process is running.
    open var isRunning: Bool {
        get throws { try properties.bool(global(kAudioProcessPropertyIsRunning)) }
    }

    /// Whether the process is running input.
    open var isRunningInput: Bool {
        get throws { try properties.bool(global(kAudioProcessPropertyIsRunningInput)) }
    }

    /// Whether the process is running output.
    open var isRunningOutput: Bool {
        get throws { try properties.bool(global(kAudioProcessPropertyIsRunningOutput)) }
    }

    /// Wraps the process with this object ID.
    public override init(id: AudioObjectID) {
        super.init(id: id)
    }
}

@_inheritsConvenienceInitializers
@available(macOS 15.0, *)
/// A box, a grouping of devices that is enabled or disabled as a whole.
open class AudioHardwareBox: AudioHardwareObject, @unchecked Sendable {
    /// The unique identifier string.
    open var uid: String {
        get throws { try properties.string(global(kAudioBoxPropertyBoxUID)) }
    }

    /// The box's transport type.
    open var transportType: UInt32 {
        get throws { try properties.get(global(kAudioBoxPropertyTransportType), UInt32(0)) }
    }

    /// Whether the box has audio.
    open var hasAudio: Bool {
        get throws { try properties.bool(global(kAudioBoxPropertyHasAudio)) }
    }

    /// Whether the box has video.
    open var hasVideo: Bool {
        get throws { try properties.bool(global(kAudioBoxPropertyHasVideo)) }
    }

    /// Whether the box has midi.
    open var hasMIDI: Bool {
        get throws { try properties.bool(global(kAudioBoxPropertyHasMIDI)) }
    }

    /// Whether the box is protected.
    open var isProtected: Bool {
        get throws { try properties.bool(global(kAudioBoxPropertyIsProtected)) }
    }

    /// Whether the box is acquired: its devices are in use.
    open var enabled: Bool {
        get throws { try properties.bool(global(kAudioBoxPropertyAcquired)) }
    }

    /// The box's devices.
    open var devices: [AudioHardwareDevice] {
        get throws { try properties.ids(global(kAudioBoxPropertyDeviceList)).map(makeDevice) }
    }

    /// The box's clocks.
    open var clocks: [AudioHardwareClock] {
        get throws { try properties.ids(global(kAudioBoxPropertyClockDeviceList)).map(makeClock) }
    }

    /// Enables the box.
    open func enable() throws {
        try properties.setBool(global(kAudioBoxPropertyAcquired), true)
    }

    /// Disables the box.
    open func disable() throws {
        try properties.setBool(global(kAudioBoxPropertyAcquired), false)
    }

    /// Wraps the box with this object ID.
    public override init(id: AudioObjectID) {
        super.init(id: id)
    }
}

@_inheritsConvenienceInitializers
@available(macOS 15.0, *)
/// A control on a device, such as a volume, a switch or a selector.
open class AudioHardwareControl: AudioHardwareObject, @unchecked Sendable {
    /// The control's scope.
    open var scope: AudioObjectPropertyScope {
        get throws { try properties.get(global(kAudioControlPropertyScope), AudioObjectPropertyScope(0)) }
    }

    /// The control's element.
    open var element: AudioObjectPropertyElement {
        get throws { try properties.get(global(kAudioControlPropertyElement), AudioObjectPropertyElement(0)) }
    }

    /// The control's slider value.
    open var sliderValue: UInt32 {
        get throws { try properties.get(global(kAudioSliderControlPropertyValue), UInt32(0)) }
    }

    /// The control's slider range.
    open var sliderRange: [UInt32] {
        get throws { try properties.array(global(kAudioSliderControlPropertyRange), of: UInt32.self) }
    }

    /// The control's volume scalar value.
    open var volumeScalarValue: Float {
        get throws { try properties.get(global(kAudioLevelControlPropertyScalarValue), Float32(0)) }
    }

    /// The control's volume decibel value.
    open var volumeDecibelValue: Float {
        get throws { try properties.get(global(kAudioLevelControlPropertyDecibelValue), Float32(0)) }
    }

    /// The control's volume decibel range.
    open var volumeDecibelRange: AudioValueRange {
        get throws { try properties.get(global(kAudioLevelControlPropertyDecibelRange), AudioValueRange()) }
    }

    /// Whether the control is boolean value.
    open var booleanValue: Bool {
        get throws { try properties.bool(global(kAudioBooleanControlPropertyValue)) }
    }

    /// The control's selected items.
    open var selectedItems: [UInt32] {
        get throws { try properties.array(global(kAudioSelectorControlPropertyCurrentItem), of: UInt32.self) }
    }

    /// The control's available items.
    open var availableItems: [UInt32] {
        get throws { try properties.array(global(kAudioSelectorControlPropertyAvailableItems), of: UInt32.self) }
    }

    /// The control's stereo pan value.
    open var stereoPanValue: Float {
        get throws { try properties.get(global(kAudioStereoPanControlPropertyValue), Float32(0)) }
    }

    /// The control's stereo pan channels.
    open var stereoPanChannels: [UInt32] {
        get throws { try properties.array(global(kAudioStereoPanControlPropertyPanningChannels), of: UInt32.self) }
    }

    /// Sets the slider value.
    open func setSliderValue(_ value: UInt32) throws {
        try properties.set(global(kAudioSliderControlPropertyValue), value)
    }

    /// Sets the volume scalar value.
    open func setVolumeScalarValue(_ value: Float) throws {
        try properties.set(global(kAudioLevelControlPropertyScalarValue), Float32(value))
    }

    /// Sets the volume decibel value.
    open func setVolumeDecibelValue(_ value: Float) throws {
        try properties.set(global(kAudioLevelControlPropertyDecibelValue), Float32(value))
    }

    /// Sets the boolean value.
    open func setBooleanValue(_ value: Bool) throws {
        try properties.setBool(global(kAudioBooleanControlPropertyValue), value)
    }

    /// Sets the selected items.
    open func setSelectedItems(_ items: [UInt32]) throws {
        try properties.setArray(global(kAudioSelectorControlPropertyCurrentItem), items)
    }

    /// Sets the stereo pan value.
    open func setStereoPanValue(_ value: Float) throws {
        try properties.set(global(kAudioStereoPanControlPropertyValue), Float32(value))
    }

    /// Converts a scalar volume to decibels.
    open func convertToDecibels(fromScalar scalar: Float) throws -> Float {
        try properties.get(global(kAudioLevelControlPropertyConvertScalarToDecibels), Float32(scalar))
    }

    /// Converts decibels to a scalar volume.
    open func convertToScalar(fromDecibels decibels: Float) throws -> Float {
        try properties.get(global(kAudioLevelControlPropertyConvertDecibelsToScalar), Float32(decibels))
    }

    /// The name of a selector item.
    open func selectorItemName(fromID ID: UInt32) throws -> String {
        try properties.string(global(kAudioSelectorControlPropertyItemName), qualifier: qualifier(ID))
    }

    /// The kind of a selector item.
    open func selectorItemKind(fromID ID: UInt32) throws -> UInt32 {
        try properties.get(global(kAudioSelectorControlPropertyItemKind), qualifier: qualifier(ID), UInt32(0))
    }

    /// Wraps the control with this object ID.
    public override init(id: AudioObjectID) {
        super.init(id: id)
    }
}

@_inheritsConvenienceInitializers
@available(macOS 15.0, *)
/// A clock device, a source of time with a sample rate.
open class AudioHardwareClock: AudioHardwareObject, @unchecked Sendable {
    /// A device's UID is a device property; a clock device's its own.
    open var uid: String {
        get throws {
            try properties.string(global(self is AudioHardwareDevice ? kAudioDevicePropertyDeviceUID : kAudioClockDevicePropertyDeviceUID))
        }
    }

    /// The clock's transport type.
    open var transportType: UInt32 {
        get throws { try properties.get(global(kAudioDevicePropertyTransportType), UInt32(0)) }
    }

    /// The clock's clock domain.
    open var clockDomain: UInt32 {
        get throws { try properties.get(global(kAudioDevicePropertyClockDomain), UInt32(0)) }
    }

    /// Whether the clock is alive.
    open var isAlive: Bool {
        get throws { try properties.bool(global(kAudioDevicePropertyDeviceIsAlive)) }
    }

    /// Whether the clock is running.
    open var isRunning: Bool {
        get throws { try properties.bool(global(kAudioDevicePropertyDeviceIsRunning)) }
    }

    /// The clock's input latency.
    open var inputLatency: Int {
        get throws { try properties.int(input(kAudioDevicePropertyLatency)) }
    }

    /// The clock's output latency.
    open var outputLatency: Int {
        get throws { try properties.int(output(kAudioDevicePropertyLatency)) }
    }

    /// The clock's controls.
    open var controls: [AudioHardwareControl] {
        get throws { try properties.ids(global(kAudioObjectPropertyControlList)).map(AudioHardwareControl.init) }
    }

    /// The clock's nominal sample rate.
    open var nominalSampleRate: Double {
        get throws { try properties.get(global(kAudioDevicePropertyNominalSampleRate), Float64(0)) }
    }

    /// The clock's available nominal sample rates.
    open var availableNominalSampleRates: [AudioValueRange] {
        get throws { try properties.array(global(kAudioDevicePropertyAvailableNominalSampleRates), of: AudioValueRange.self) }
    }

    /// Sets the nominal sample rate.
    open func setNominalSampleRate(_ sampleRate: Double) throws {
        try properties.set(global(kAudioDevicePropertyNominalSampleRate), Float64(sampleRate))
    }

    /// Wraps the clock with this object ID.
    public override init(id: AudioObjectID) {
        super.init(id: id)
    }
}

@_inheritsConvenienceInitializers
@available(macOS 15.0, *)
/// An audio device, a clock that also has streams, buffers and I/O.
open class AudioHardwareDevice: AudioHardwareClock, @unchecked Sendable {
    /// The device's configuration application.
    open var configurationApplication: String {
        get throws { try properties.string(global(kAudioDevicePropertyConfigurationApplication)) }
    }

    /// The device's model uid.
    open var modelUID: String {
        get throws { try properties.string(global(kAudioDevicePropertyModelUID)) }
    }

    /// The device's related devices.
    open var relatedDevices: [AudioHardwareDevice] {
        get throws { try properties.ids(global(kAudioDevicePropertyRelatedDevices)).map(makeDevice) }
    }

    /// Whether the device can be default input device.
    open var canBeDefaultInputDevice: Bool {
        get throws { try properties.bool(input(kAudioDevicePropertyDeviceCanBeDefaultDevice)) }
    }

    /// Whether the device can be default output device.
    open var canBeDefaultOutputDevice: Bool {
        get throws { try properties.bool(output(kAudioDevicePropertyDeviceCanBeDefaultDevice)) }
    }

    /// Whether the device can be default sound effects device.
    open var canBeDefaultSoundEffectsDevice: Bool {
        get throws { try properties.bool(output(kAudioDevicePropertyDeviceCanBeDefaultSystemDevice)) }
    }

    /// The device's streams.
    open var streams: [AudioHardwareStream] {
        get throws { try properties.ids(global(kAudioDevicePropertyStreams)).map(AudioHardwareStream.init) }
    }

    /// The device's input safety offset.
    open var inputSafetyOffset: Int {
        get throws { try properties.int(input(kAudioDevicePropertySafetyOffset)) }
    }

    /// The device's output safety offset.
    open var outputSafetyOffset: Int {
        get throws { try properties.int(output(kAudioDevicePropertySafetyOffset)) }
    }

    /// The device's icon.
    open var icon: URL? {
        get throws { try properties.object(global(kAudioDevicePropertyIcon)).map { $0 as! CFURL as URL } }
    }

    /// Whether the device is hidden.
    open var isHidden: Bool {
        get throws { try properties.bool(global(kAudioDevicePropertyIsHidden)) }
    }

    /// The device's preferred input channels for stereo.
    open var preferredInputChannelsForStereo: [UInt32] {
        get throws { try properties.array(input(kAudioDevicePropertyPreferredChannelsForStereo), of: UInt32.self) }
    }

    /// The device's preferred output channels for stereo.
    open var preferredOutputChannelsForStereo: [UInt32] {
        get throws { try properties.array(output(kAudioDevicePropertyPreferredChannelsForStereo), of: UInt32.self) }
    }

    /// Whether the device is running in a process.
    open var isRunningInAProcess: Bool {
        get throws { try properties.bool(global(kAudioDevicePropertyDeviceIsRunningSomewhere)) }
    }

    /// The process that has exclusive use of the device, or -1 for none.
    open var hogModePID: pid_t {
        get throws { try properties.get(global(kAudioDevicePropertyHogMode), pid_t(-1)) }
    }

    /// The device's buffer frame size.
    open var bufferFrameSize: Int {
        get throws { try properties.int(global(kAudioDevicePropertyBufferFrameSize)) }
    }

    /// The device's buffer frame size range.
    open var bufferFrameSizeRange: AudioValueRange {
        get throws { try properties.get(global(kAudioDevicePropertyBufferFrameSizeRange), AudioValueRange()) }
    }

    /// Whether the device implements variable buffer sizes; their largest
    /// is the property's value.
    open var usesVariableBufferFrameSizes: Bool {
        get throws {
            let address = global(kAudioDevicePropertyUsesVariableBufferFrameSizes)
            guard properties.has(address) else { return false }
            return try properties.get(address, UInt32(0)) != 0
        }
    }

    /// The device's largest variable buffer frame size.
    open var largestVariableBufferFrameSize: Int {
        get throws { try properties.int(global(kAudioDevicePropertyUsesVariableBufferFrameSizes)) }
    }

    /// The device's io cycle usage.
    open var ioCycleUsage: Float {
        get throws { try properties.get(global(kAudioDevicePropertyIOCycleUsage), Float32(0)) }
    }

    /// The buffers of the device's stream configuration in a scope.
    private func streamConfiguration(_ address: AudioObjectPropertyAddress) throws -> [AudioBuffer] {
        var data = try properties.data(address)
        return data.withUnsafeMutableBytes { bytes in
            guard bytes.count >= MemoryLayout<UInt32>.size else { return [] }
            let list = UnsafeMutableAudioBufferListPointer(bytes.baseAddress!.assumingMemoryBound(to: AudioBufferList.self))
            return Array(list)
        }
    }

    /// The device's input stream configuration.
    open var inputStreamConfiguration: [AudioBuffer] {
        get throws { try streamConfiguration(input(kAudioDevicePropertyStreamConfiguration)) }
    }

    /// The device's output stream configuration.
    open var outputStreamConfiguration: [AudioBuffer] {
        get throws { try streamConfiguration(output(kAudioDevicePropertyStreamConfiguration)) }
    }

    /// The device's actual sample rate.
    open var actualSampleRate: Double {
        get throws { try properties.get(global(kAudioDevicePropertyActualSampleRate), Float64(0)) }
    }

    /// The clock device the device runs from, by its UID; the device itself
    /// when it names none.
    open var clock: AudioHardwareClock {
        get throws {
            let uid = (try? properties.object(global(kAudioDevicePropertyClockDevice))) as? String ?? ""
            if !uid.isEmpty, let clock = try clockOrDevice(uid: uid) {
                return clock
            }
            return self
        }
    }

    /// The device's workgroup.
    open var workgroup: WorkGroup {
        get throws {
            guard let group = try properties.object(global(kAudioDevicePropertyIOThreadOSWorkgroup)) as? WorkGroup else {
                throw AudioHardwareError(OSStatus(kAudioHardwareUnspecifiedError))
            }
            return group
        }
    }

    /// Whether the device is process input muted.
    open var isProcessInputMuted: Bool {
        get throws { try properties.bool(input(kAudioDevicePropertyProcessMute)) }
    }

    /// Whether the device is process output muted.
    open var isProcessOutputMuted: Bool {
        get throws { try properties.bool(output(kAudioDevicePropertyProcessMute)) }
    }

    /// The device's current time.
    open var currentTime: AudioTimeStamp {
        get throws {
            var time = AudioTimeStamp()
            try check(AudioDeviceGetCurrentTime(id, &time))
            return time
        }
    }

    /// Sets the preferred input channels for stereo.
    open func setPreferredInputChannelsForStereo(_ channels: [UInt32]) throws {
        try properties.setData(input(kAudioDevicePropertyPreferredChannelsForStereo), channels.withUnsafeBytes { Data($0) })
    }

    /// Sets the preferred output channels for stereo.
    open func setPreferredOutputChannelsForStereo(_ channels: [UInt32]) throws {
        try properties.setData(output(kAudioDevicePropertyPreferredChannelsForStereo), channels.withUnsafeBytes { Data($0) })
    }

    /// Sets the buffer frame size.
    open func setBufferFrameSize(_ size: Int) throws {
        try properties.set(global(kAudioDevicePropertyBufferFrameSize), UInt32(size))
    }

    /// Sets the io cycle usage.
    open func setIOCycleUsage(_ usage: Float) throws {
        try properties.set(global(kAudioDevicePropertyIOCycleUsage), Float32(usage))
    }

    /// Sets the clock.
    open func setClock(_ clock: AudioHardwareClock) throws {
        try properties.setObject(global(kAudioDevicePropertyClockDevice), try clock.uid as CFString)
    }

    /// Sets whether the object is process input muted.
    open func setIsProcessInputMuted(_ muted: Bool) throws {
        try properties.setBool(input(kAudioDevicePropertyProcessMute), muted)
    }

    /// Sets whether the object is process output muted.
    open func setIsProcessOutputMuted(_ muted: Bool) throws {
        try properties.setBool(output(kAudioDevicePropertyProcessMute), muted)
    }

    /// Takes hog mode when no process has it, else gives it up; returns the
    /// process that has it after (-1 for none).
    open func toggleHogMode() throws -> pid_t {
        let address = global(kAudioDevicePropertyHogMode)
        let current = try properties.get(address, pid_t(-1))
        try properties.set(address, current == getpid() ? pid_t(-1) : getpid())
        return try properties.get(address, pid_t(-1))
    }

    /// Converts a time stamp to the device's other time representations.
    open func translateTime(_ timestamp: AudioTimeStamp) throws -> AudioTimeStamp {
        var time = timestamp
        var translated = AudioTimeStamp()
        translated.mFlags = [.sampleTimeValid, .hostTimeValid, .rateScalarValid]
        try check(AudioDeviceTranslateTime(id, &time, &translated))
        return translated
    }

    /// The nearest time at which the device can start for the time given.
    open func nearestStartTime(atTime timestamp: AudioTimeStamp, withFlags flags: UInt32 = 0) throws -> AudioTimeStamp {
        var time = timestamp
        try check(AudioDeviceGetNearestStartTime(id, &time, flags))
        return time
    }

    /// Starts the device, calling the I/O procedure if one is given.
    open func start(IOProcID: AudioDeviceIOProcID? = nil) throws {
        try check(AudioDeviceStart(id, IOProcID))
    }

    /// Starts the device, calling the I/O procedure if one is given.
    open func start(at time: AudioTimeStamp, flags: UInt32 = 0, IOProcID: AudioDeviceIOProcID? = nil) throws -> AudioTimeStamp? {
        var start = time
        try check(AudioDeviceStartAtTime(id, IOProcID, &start, flags))
        return start
    }

    /// Stops the device, or the I/O procedure given.
    open func stop(IOProcID: AudioDeviceIOProcID? = nil) throws {
        try check(AudioDeviceStop(id, IOProcID))
    }

    /// Wraps the device with this object ID.
    public override init(id: AudioObjectID) {
        super.init(id: id)
    }
}

@_inheritsConvenienceInitializers
@available(macOS 15.0, *)
/// A driver plug-in and the objects it supplies.
open class AudioHardwarePlugin: AudioHardwareObject, @unchecked Sendable {
    /// The plug-in's bundle ID.
    open var bundleID: String {
        get throws { try properties.string(global(kAudioPlugInPropertyBundleID)) }
    }

    /// The plug-in's devices.
    open var devices: [AudioHardwareDevice] {
        get throws { try properties.ids(global(kAudioPlugInPropertyDeviceList)).map(makeDevice) }
    }

    /// The plug-in's boxes.
    open var boxes: [AudioHardwareBox] {
        get throws { try properties.ids(global(kAudioPlugInPropertyBoxList)).map(AudioHardwareBox.init) }
    }

    /// The plug-in's clocks.
    open var clocks: [AudioHardwareClock] {
        get throws { try properties.ids(global(kAudioPlugInPropertyClockDeviceList)).map(makeClock) }
    }

    /// The device that has the given identifier, nil when there is none.
    open func device(forUID UID: String) throws -> AudioHardwareDevice? {
        try properties.translate(global(kAudioPlugInPropertyTranslateUIDToDevice), UID).map(makeDevice)
    }

    /// The box that has the given identifier, nil when there is none.
    open func box(forUID UID: String) throws -> AudioHardwareBox? {
        try properties.translate(global(kAudioPlugInPropertyTranslateUIDToBox), UID).map(AudioHardwareBox.init)
    }

    /// The clock that has the given identifier, nil when there is none.
    open func clock(forUID UID: String) throws -> AudioHardwareClock? {
        try properties.translate(global(kAudioPlugInPropertyTranslateUIDToClockDevice), UID).map(makeClock)
    }

    /// Wraps the plug-in with this object ID.
    public override init(id: AudioObjectID) {
        super.init(id: id)
    }
}

@_inheritsConvenienceInitializers
@available(macOS 15.0, *)
/// A device made by combining other devices and taps.
open class AudioHardwareAggregateDevice: AudioHardwareDevice, @unchecked Sendable {
    /// The UIDs a property lists, as a CFArray of CFStrings.
    private func uids(_ selector: AudioObjectPropertySelector) throws -> [String] {
        (try properties.object(global(selector)) as? [String]) ?? []
    }

    /// The aggregate device's subdevices.
    open var subdevices: [AudioHardwareClock] {
        get throws { try uids(kAudioAggregateDevicePropertyFullSubDeviceList).compactMap { try clockOrDevice(uid: $0) } }
    }

    /// The aggregate device's active subdevices.
    open var activeSubdevices: [AudioHardwareClock] {
        get throws { try properties.ids(global(kAudioAggregateDevicePropertyActiveSubDeviceList)).map(makeClock) }
    }

    /// The aggregate device's subtaps.
    open var subtaps: [AudioHardwareTap] {
        get throws { try uids(kAudioAggregateDevicePropertyTapList).compactMap { try AudioHardwareSystem.shared.tap(forUID: $0) } }
    }

    /// The aggregate device's active subtaps.
    open var activeSubtaps: [AudioHardwareTap] {
        get throws { try properties.ids(global(kAudioAggregateDevicePropertySubTapList)).map(AudioHardwareTap.init) }
    }

    /// The clock device the aggregate runs from, else its main subdevice.
    open var clockSource: AudioHardwareObject? {
        get throws {
            for selector in [kAudioAggregateDevicePropertyClockDevice, kAudioAggregateDevicePropertyMainSubDevice] {
                if let uid = (try? properties.object(global(selector))) as? String, !uid.isEmpty,
                   let source = try clockOrDevice(uid: uid) {
                    return source
                }
            }
            return nil
        }
    }

    /// The aggregate device's composition.
    open var composition: [String: Any] {
        get throws { (try properties.object(global(kAudioAggregateDevicePropertyComposition)) as? [String: Any]) ?? [:] }
    }

    /// Sets the subdevices.
    open func setSubdevices(_ devices: [AudioHardwareClock]) throws {
        try properties.setObject(global(kAudioAggregateDevicePropertyFullSubDeviceList), try devices.map { try $0.uid } as CFArray)
    }

    /// Sets the subtaps.
    open func setSubtaps(_ taps: [AudioHardwareTap]) throws {
        try properties.setObject(global(kAudioAggregateDevicePropertyTapList), try taps.map { try $0.uid } as CFArray)
    }

    /// A clock device becomes the aggregate's clock; a device its main
    /// subdevice.
    open func setClockSource(_ object: AudioHardwareObject) throws {
        if let device = object as? AudioHardwareDevice {
            try properties.setObject(global(kAudioAggregateDevicePropertyMainSubDevice), try device.uid as CFString)
        } else if let clock = object as? AudioHardwareClock {
            try properties.setObject(global(kAudioAggregateDevicePropertyClockDevice), try clock.uid as CFString)
        } else {
            throw AudioHardwareError(OSStatus(kAudioHardwareIllegalOperationError))
        }
    }

    /// Sets the composition.
    open func setComposition(_ composition: [String: Any]) throws {
        try properties.setObject(global(kAudioAggregateDevicePropertyComposition), composition as CFDictionary)
    }

    /// Wraps the aggregate device with this object ID.
    public override init(id: AudioObjectID) {
        super.init(id: id)
    }
}

@_inheritsConvenienceInitializers
@available(macOS 15.0, *)
/// A tap on the audio of processes.
open class AudioHardwareTap: AudioHardwareObject, @unchecked Sendable {
    /// The unique identifier string.
    open var uid: String {
        get throws { try properties.string(global(kAudioTapPropertyUID)) }
    }

    /// The tap's description.
    open var description: CATapDescription {
        get throws {
            guard let description = try properties.object(global(kAudioTapPropertyDescription)) as? CATapDescription else {
                throw AudioHardwareError(OSStatus(kAudioHardwareUnspecifiedError))
            }
            return description
        }
    }

    /// The tap's format.
    open var format: AudioStreamBasicDescription {
        get throws { try properties.get(global(kAudioTapPropertyFormat), AudioStreamBasicDescription()) }
    }

    /// Sets the description.
    open func setDescription(_ description: CATapDescription) throws {
        try properties.setObject(global(kAudioTapPropertyDescription), description)
    }

    /// Wraps the tap with this object ID.
    public override init(id: AudioObjectID) {
        super.init(id: id)
    }
}

extension AudioHardwareDirection: Equatable {}
extension AudioHardwareDirection: Hashable {}
extension AudioHardwareDirection: RawRepresentable {}

#endif
