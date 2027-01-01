import AEPrivate
#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(Musl)
import Musl
#endif

// Building descriptors from text. The functions that take their arguments one after another are in Variadic.m,
// which hands the list of arguments on as a pointer; the arguments are taken off it by the functions below,
// which are C because only C can read such a list.

@_silgen_name("AEArgumentInt32") private func argumentInt32(_ list: UnsafeMutableRawPointer) -> Int32
@_silgen_name("AEArgumentInt64") private func argumentInt64(_ list: UnsafeMutableRawPointer) -> Int64
@_silgen_name("AEArgumentLong") private func argumentLong(_ list: UnsafeMutableRawPointer) -> Int
@_silgen_name("AEArgumentDouble") private func argumentDouble(_ list: UnsafeMutableRawPointer) -> Double
@_silgen_name("AEArgumentPointer") private func argumentPointer(_ list: UnsafeMutableRawPointer) -> UnsafeRawPointer?

private struct ListArguments: BuildArguments {
    let list: UnsafeMutableRawPointer

    mutating func nextDescriptor() -> Descriptor? { Desc.read(argumentPointer(list)) }
    mutating func nextInt32() -> Int32 { argumentInt32(list) }
    mutating func nextInt64() -> Int64 { argumentInt64(list) }
    mutating func nextDouble() -> Double { argumentDouble(list) }

    mutating func nextText() -> [UInt8]? {
        guard let pointer = argumentPointer(list) else { return nil }
        return Desc.bytes(pointer, strlen(pointer.assumingMemoryBound(to: CChar.self)))
    }

    mutating func nextBytes() -> [UInt8]? {
        let length = argumentLong(list)
        return Desc.bytes(argumentPointer(list), length)
    }
}

/// Stores why building failed, in the structure of an error code and a position, and answers the failure's number.
private func report(_ error: BuildError?, _ place: UnsafeMutableRawPointer?) -> Int32 {
    place?.storeBytes(of: error?.code?.rawValue ?? 0, as: UInt32.self)
    place?.storeBytes(of: UInt32(error?.position ?? 0), toByteOffset: 4, as: UInt32.self)
    return Int32(error?.failure.rawValue ?? 0)
}

private func text(_ source: UnsafePointer<CChar>?) -> [UInt8] {
    source.map { Array(UnsafeRawBufferPointer(start: $0, count: strlen($0))) } ?? []
}

@_cdecl("AEBuildDescriptorFromList")
func buildDescriptor(_ result: UnsafeMutableRawPointer?, _ error: UnsafeMutableRawPointer?, _ source: UnsafePointer<CChar>?, _ list: UnsafeMutableRawPointer) -> Int32 {
    var arguments = ListArguments(list: list)
    do {
        Desc.write(try Builder.descriptor(from: text(source), arguments: &arguments), to: result)
        return report(nil, error)
    } catch let failure {
        Desc.clear(result)
        return report(failure, error)
    }
}

@_cdecl("AEBuildParametersFromList")
func buildParameters(_ event: UnsafeMutableRawPointer?, _ error: UnsafeMutableRawPointer?, _ source: UnsafePointer<CChar>?, _ list: UnsafeMutableRawPointer) -> Int32 {
    var arguments = ListArguments(list: list)
    do {
        let built = try Builder.parameters(from: text(source), arguments: &arguments)
        _ = report(nil, error)
        return Int32(Desc.change(event) { (value: inout Descriptor) throws(Failure) in
            for field in built.fields { try value.set(field.value, forKey: field.key) }
            for key in built.optional { try value.markOptional(key) }
        })
    } catch let failure {
        return report(failure, error)
    }
}

@_cdecl("AEBuildAppleEventFromList")
func buildAppleEvent(_ eventClass: UInt32, _ eventID: UInt32, _ addressType: UInt32, _ addressData: UnsafeRawPointer?, _ addressLength: Int, _ returnID: Int16, _ transactionID: Int32, _ result: UnsafeMutableRawPointer?, _ error: UnsafeMutableRawPointer?, _ source: UnsafePointer<CChar>?, _ list: UnsafeMutableRawPointer) -> Int32 {
    guard let address = Desc.bytes(addressData, addressLength) else { return Int32(Failure.parameter.rawValue) }
    let event = Descriptor.event(
        eventClass: eventClass, eventID: eventID, target: Descriptor(type: addressType, bytes: address),
        returnID: returnID == -1 ? nextReturnID() : returnID, transactionID: transactionID, sender: getpid())
    Desc.write(event, to: result)
    let built = buildParameters(result, error, source, list)
    if built != 0 { Desc.dispose(result) }
    return built
}
