import CoreFoundation
import CoreGraphicsPrivate
import Foundation

final class NativeDataProvider: NSObject {
    let storage: DataProviderStorage
    let info: UnsafeMutableRawPointer?
    @objc(_cfTypeID) func cfTypeID() -> UInt { NativeGraphicsTypeID.dataProvider }

    init(storage: DataProviderStorage, info: UnsafeMutableRawPointer?) {
        self.storage = storage
        self.info = info
    }
}

func dataProvider(_ handle: OpaquePointer?) -> NativeDataProvider? {
    handle.map { Unmanaged<NativeDataProvider>.fromOpaque(UnsafeRawPointer($0)).takeUnretainedValue() }
}

private func makeProvider(_ storage: DataProviderStorage, info: UnsafeMutableRawPointer? = nil) -> OpaquePointer {
    OpaquePointer(Unmanaged.passRetained(NativeDataProvider(storage: storage, info: info)).toOpaque())
}

@c(CGDataProviderGetTypeID)
public func dataProviderTypeID() -> UInt {
    NativeGraphicsTypeID.dataProvider
}

@c(CGDataProviderCreateWithData)
public func makeDataProvider(_ info: UnsafeMutableRawPointer?, _ bytes: UnsafeRawPointer?, _ count: Int,
                             _ release: (@convention(c) (UnsafeMutableRawPointer?, UnsafeRawPointer, Int) -> Void)?) -> OpaquePointer? {
    guard count >= 0, let bytes else { return nil }
    return makeProvider(DataProviderStorage(read: { Data(bytes: bytes, count: count) }, release: {
        release?(info, bytes, count)
    }), info: info)
}

@c(CGDataProviderCreateWithCFData)
public func makeCFDataProvider(_ data: UnsafeRawPointer?) -> OpaquePointer? {
    guard let data else { return nil }
    let value = Unmanaged<CFData>.fromOpaque(data).takeUnretainedValue()
    let bytes = value as Data
    return makeProvider(DataProviderStorage(read: { bytes }))
}

@c(CGDataProviderCreateWithURL)
public func makeURLProvider(_ url: UnsafeRawPointer?) -> OpaquePointer? {
    guard let url else { return nil }
    let value = Unmanaged<CFURL>.fromOpaque(url).takeUnretainedValue() as URL
    guard value.isFileURL, let bytes = try? Data(contentsOf: value) else { return nil }
    return makeProvider(DataProviderStorage(read: { bytes }))
}

@c(CGDataProviderCreateWithFilename)
public func makeFilenameProvider(_ filename: UnsafePointer<CChar>?) -> OpaquePointer? {
    guard let filename, let bytes = try? Data(contentsOf: URL(fileURLWithPath: String(cString: filename))) else { return nil }
    return makeProvider(DataProviderStorage(read: { bytes }))
}

@c(CGDataProviderCreateSequential)
public func makeSequentialProvider(_ info: UnsafeMutableRawPointer?, _ callbacks: UnsafePointer<CGDataProviderSequentialCallbacks>?) -> OpaquePointer? {
    guard let callbacks = callbacks?.pointee, callbacks.version == 0, let getBytes = callbacks.getBytes else { return nil }
    var previous: Data?
    let storage = DataProviderStorage(read: {
        if let previous {
            guard let rewind = callbacks.rewind else { return previous }
            rewind(info)
        }
        var data = Data()
        var chunk = [UInt8](repeating: 0, count: 65536)
        while true {
            let count = chunk.withUnsafeMutableBytes { getBytes(info, $0.baseAddress!, $0.count) }
            guard count >= 0, count <= chunk.count else { return nil }
            if count == 0 { break }
            data.append(contentsOf: chunk.prefix(count))
        }
        previous = data
        return data
    }, release: { callbacks.releaseInfo?(info) })
    return makeProvider(storage, info: info)
}

@c(CGDataProviderCreateDirect)
public func makeDirectProvider(_ info: UnsafeMutableRawPointer?, _ size: Int64, _ callbacks: UnsafePointer<CGDataProviderDirectCallbacks>?) -> OpaquePointer? {
    guard let callbacks = callbacks?.pointee, callbacks.version == 0,
          let count = Int(exactly: size), count >= 0,
          callbacks.getBytePointer != nil || callbacks.getBytesAtPosition != nil else { return nil }
    let storage = DataProviderStorage(read: {
        if let pointer = callbacks.getBytePointer?(info) {
            let bytes = Data(bytes: pointer, count: count)
            callbacks.releaseBytePointer?(info, pointer)
            return bytes
        }
        guard let getBytes = callbacks.getBytesAtPosition else { return nil }
        var result = Data(count: count)
        let completed = result.withUnsafeMutableBytes { buffer in
            var position = 0
            while position < count {
                guard let base = buffer.baseAddress else { return false }
                let amount = getBytes(info, base.advanced(by: position), Int64(position), count - position)
                guard amount > 0, amount <= count - position else { return false }
                position += amount
            }
            return true
        }
        return completed ? result : nil
    }, release: { callbacks.releaseInfo?(info) })
    return makeProvider(storage, info: info)
}

@c(CGDataProviderRetain)
public func retainProvider(_ provider: OpaquePointer?) -> OpaquePointer? {
    if let provider { _ = Unmanaged<NativeDataProvider>.fromOpaque(UnsafeRawPointer(provider)).retain() }
    return provider
}

@c(CGDataProviderRelease)
public func releaseProvider(_ provider: OpaquePointer?) {
    if let provider { Unmanaged<NativeDataProvider>.fromOpaque(UnsafeRawPointer(provider)).release() }
}

@c(CGDataProviderCopyData)
public func copyProviderData(_ provider: OpaquePointer?) -> UnsafeMutableRawPointer? {
    dataProvider(provider)?.storage.data().map { Unmanaged.passRetained($0 as CFData).toOpaque() }
}

@c(CGDataProviderGetInfo)
public func providerInfo(_ provider: OpaquePointer?) -> UnsafeMutableRawPointer? { dataProvider(provider)?.info }
