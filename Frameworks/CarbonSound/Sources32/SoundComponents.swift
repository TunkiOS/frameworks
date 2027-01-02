// Sound.h's calls to sound components: the Apple Mixer a sound output device
// component opens, and the calls the Sound Manager and components make on
// one another through a component instance. There is no Component Manager
// instance of a sound component here (the engine mixes and plays by itself),
// so no instance a program passes is one: each SoundComponent call answers
// badComponentInstance, and the mixer, which can't be opened, answers
// invalidComponentID, the result the reference lists for closing it. What a
// call would give back is cleared first.
#if !canImport(Darwin) && !_pointerBitWidth(_64)

/// badComponentInstance, as a ComponentResult.
private let badInstance = Int(Int32(bitPattern: 0x8000_8001))
/// invalidComponentID.
private let invalidComponent: Int16 = -3000

/// OpenMixerSoundComponent: there is no Apple Mixer component to open and connect an output device to.
@c(OpenMixerSoundComponent)
public func openMixerSoundComponent(_ outputDescription: UnsafeMutableRawPointer?, _ outputFlags: Int,
                                    _ mixerComponent: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int16 {
    mixerComponent?.pointee = nil
    return invalidComponent
}

/// CloseMixerSoundComponent: nothing given is an instance of the mixer.
@c(CloseMixerSoundComponent)
public func closeMixerSoundComponent(_ instance: UnsafeMutableRawPointer?) -> Int16 { invalidComponent }

/// SoundComponentInitOutputDevice: badComponentInstance.
@c(SoundComponentInitOutputDevice)
public func soundComponentInitOutputDevice(_ instance: UnsafeMutableRawPointer?, _ actions: Int) -> Int { badInstance }

/// SoundComponentSetSource: badComponentInstance.
@c(SoundComponentSetSource)
public func soundComponentSetSource(_ instance: UnsafeMutableRawPointer?, _ sourceID: UnsafeMutableRawPointer?,
                                    _ source: UnsafeMutableRawPointer?) -> Int { badInstance }

/// SoundComponentGetSource: badComponentInstance, with no source given back.
@c(SoundComponentGetSource)
public func soundComponentGetSource(_ instance: UnsafeMutableRawPointer?, _ sourceID: UnsafeMutableRawPointer?,
                                    _ source: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int {
    source?.pointee = nil
    return badInstance
}

/// SoundComponentGetSourceData: badComponentInstance, with no data given back.
@c(SoundComponentGetSourceData)
public func soundComponentGetSourceData(_ instance: UnsafeMutableRawPointer?,
                                        _ sourceData: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int {
    sourceData?.pointee = nil
    return badInstance
}

/// SoundComponentSetOutput: badComponentInstance, with no format given back.
@c(SoundComponentSetOutput)
public func soundComponentSetOutput(_ instance: UnsafeMutableRawPointer?, _ requested: UnsafeMutableRawPointer?,
                                    _ actual: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int {
    actual?.pointee = nil
    return badInstance
}

/// SoundComponentAddSource: badComponentInstance, with no source ID given back.
@c(SoundComponentAddSource)
public func soundComponentAddSource(_ instance: UnsafeMutableRawPointer?, _ sourceID: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int {
    sourceID?.pointee = nil
    return badInstance
}

/// SoundComponentRemoveSource: badComponentInstance.
@c(SoundComponentRemoveSource)
public func soundComponentRemoveSource(_ instance: UnsafeMutableRawPointer?, _ sourceID: UnsafeMutableRawPointer?) -> Int { badInstance }

/// SoundComponentGetInfo: badComponentInstance. What the information would go in is left alone, as its size
/// depends on the selector.
@c(SoundComponentGetInfo)
public func soundComponentGetInfo(_ instance: UnsafeMutableRawPointer?, _ sourceID: UnsafeMutableRawPointer?, _ selector: UInt32,
                                  _ information: UnsafeMutableRawPointer?) -> Int { badInstance }

/// SoundComponentSetInfo: badComponentInstance.
@c(SoundComponentSetInfo)
public func soundComponentSetInfo(_ instance: UnsafeMutableRawPointer?, _ sourceID: UnsafeMutableRawPointer?, _ selector: UInt32,
                                  _ information: UnsafeMutableRawPointer?) -> Int { badInstance }

/// SoundComponentStartSource: badComponentInstance.
@c(SoundComponentStartSource)
public func soundComponentStartSource(_ instance: UnsafeMutableRawPointer?, _ count: Int16, _ sources: UnsafeMutableRawPointer?) -> Int {
    badInstance
}

/// SoundComponentStopSource: badComponentInstance.
@c(SoundComponentStopSource)
public func soundComponentStopSource(_ instance: UnsafeMutableRawPointer?, _ count: Int16, _ sources: UnsafeMutableRawPointer?) -> Int {
    badInstance
}

/// SoundComponentPauseSource: badComponentInstance.
@c(SoundComponentPauseSource)
public func soundComponentPauseSource(_ instance: UnsafeMutableRawPointer?, _ count: Int16, _ sources: UnsafeMutableRawPointer?) -> Int {
    badInstance
}

/// SoundComponentPlaySourceBuffer: badComponentInstance.
@c(SoundComponentPlaySourceBuffer)
public func soundComponentPlaySourceBuffer(_ instance: UnsafeMutableRawPointer?, _ sourceID: UnsafeMutableRawPointer?,
                                           _ parameters: UnsafeMutableRawPointer?, _ actions: Int) -> Int { badInstance }
#endif
