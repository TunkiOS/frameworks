import Foundation
import OpenALPrivate

// The functions of MacOSX_OALExtensions.h. They are not exported: a program gets them from alGetProcAddress.

private let engine = Engine.shared

private let setQuality: @convention(c) (Int32) -> Void = { value in engine.locked { $0.quality = value } }
private let getQuality: @convention(c) () -> Int32 = { engine.locked { $0.quality } }
private let setChannelCount: @convention(c) (Int32) -> Void = { value in engine.locked { $0.channelCount = value } }
private let getChannelCount: @convention(c) () -> Int32 = { engine.locked { $0.channelCount } }
private let setBusses: @convention(c) (Int32) -> Void = { value in engine.locked { $0.busses = value } }
private let getBusses: @convention(c) () -> Int32 = { engine.locked { $0.busses } }
/// The rate of contexts made from now on.
private let setRate: @convention(c) (Double) -> Void = { value in
    engine.locked { if (8000...192_000).contains(value) { $0.rate = value } }
}
private let getRate: @convention(c) () -> Double = { engine.locked { $0.context?.scene.rate ?? $0.rate } }

private let setSourceQuality: @convention(c) (UInt32, Int32) -> Void = { name, value in
    act { context in
        _ = try context.scene.source(name)
        context.qualities[name] = value
    }
}
private let getSourceQuality: @convention(c) (UInt32) -> Int32 = { name in
    engine.runInContext(or: 0) { context in
        _ = try context.scene.source(name)
        return context.qualities[name] ?? 0
    }
}

/// Gives a buffer sound that the program keeps for as long. It is copied all the same.
private let fillStatic: @convention(c) (Int32, Int32, UnsafeRawPointer?, Int32, Int32) -> Void = { name, format, data, size, rate in
    fillBuffer(UInt32(bitPattern: name), format, data, size, rate)
}

/// Has a function called when a source changes state, finishes a buffer or loops. It is called on the thread that
/// makes the sound, or on the one that changed the source.
private let addNotice: @convention(c) (UInt32, UInt32, Notice?, UnsafeMutableRawPointer?) -> Int32 = { name, event, notice, data in
    engine.locked { engine in
        guard let context = engine.context else { return SoundError.invalidOperation.rawValue }
        guard (try? context.scene.source(name)) != nil else { return SoundError.invalidName.rawValue }
        guard let notice, let seen = context.count(name, event) else { return SoundError.invalidValue.rawValue }
        context.watches.append(.init(source: name, event: event, notice: notice, data: data, seen: seen))
        return 0
    }
}
private let removeNotice: @convention(c) (UInt32, UInt32, Notice?, UnsafeMutableRawPointer?) -> Void = { name, event, notice, data in
    act { context in
        context.watches.removeAll {
            $0.source == name && $0.event == event && $0.data == data
                && unsafeBitCast($0.notice, to: UInt.self) == notice.map { unsafeBitCast($0, to: UInt.self) }
        }
    }
}

private struct FunctionTable: @unchecked Sendable { let functions: [String: UnsafeMutableRawPointer] }

private let table = FunctionTable(functions: [
    "alcMacOSXRenderingQuality": unsafeBitCast(setQuality, to: UnsafeMutableRawPointer.self),
    "alcMacOSXGetRenderingQuality": unsafeBitCast(getQuality, to: UnsafeMutableRawPointer.self),
    "alMacOSXRenderChannelCount": unsafeBitCast(setChannelCount, to: UnsafeMutableRawPointer.self),
    "alMacOSXGetRenderChannelCount": unsafeBitCast(getChannelCount, to: UnsafeMutableRawPointer.self),
    "alcMacOSXMixerMaxiumumBusses": unsafeBitCast(setBusses, to: UnsafeMutableRawPointer.self),
    "alcMacOSXGetMixerMaxiumumBusses": unsafeBitCast(getBusses, to: UnsafeMutableRawPointer.self),
    "alcMacOSXMixerOutputRate": unsafeBitCast(setRate, to: UnsafeMutableRawPointer.self),
    "alcMacOSXGetMixerOutputRate": unsafeBitCast(getRate, to: UnsafeMutableRawPointer.self),
    "alSourceRenderingQuality": unsafeBitCast(setSourceQuality, to: UnsafeMutableRawPointer.self),
    "alSourceGetRenderingQuality": unsafeBitCast(getSourceQuality, to: UnsafeMutableRawPointer.self),
    "alBufferDataStatic": unsafeBitCast(fillStatic, to: UnsafeMutableRawPointer.self),
    "alSourceAddNotification": unsafeBitCast(addNotice, to: UnsafeMutableRawPointer.self),
    "alSourceRemoveNotification": unsafeBitCast(removeNotice, to: UnsafeMutableRawPointer.self),
])

/// A function of an extension, or one that this library exports. Those of alut.h aren't given, as on the system.
func function(_ name: String) -> UnsafeMutableRawPointer? {
    if let found = table.functions[name] { return found }
    guard name.hasPrefix("al"), !name.hasPrefix("alut") else { return nil }
    // The library this very function is in, whatever others with these names are loaded.
    var info = Dl_info()
    guard dladdr(#dsohandle, &info) != 0, let path = info.dli_fname, let library = dlopen(path, RTLD_LAZY | RTLD_NOLOAD) else { return nil }
    defer { dlclose(library) }
    return dlsym(library, name)
}
