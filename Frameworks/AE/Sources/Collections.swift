import AEPrivate

// Lists, records and the parameters and attributes of events.

/// Makes an empty list or an empty record. Data that every item would start with is not factored out here.
@_cdecl("AECreateList")
public func createList(_ factoring: UnsafeRawPointer?, _ factoredSize: Int, _ isRecord: UInt8, _ result: UnsafeMutableRawPointer?) -> Int16 {
    Desc.write(isRecord != 0 ? .emptyRecord : .emptyList, to: result)
    return 0
}

/// How many items a list, a record or an event has.
@_cdecl("AECountItems")
public func countItems(_ list: UnsafeRawPointer?, _ count: UnsafeMutablePointer<Int>?) -> Int16 {
    guard let value = Desc.read(list), let count else { return Failure.parameter.rawValue }
    return status { () throws(Failure) in count.pointee = try value.count() }
}

/// Puts data into a list: at the end for place 0 or the place after the last, else in place of the item there.
@_cdecl("AEPutPtr")
public func putPointer(_ list: UnsafeMutableRawPointer?, _ index: Int, _ type: UInt32, _ data: UnsafeRawPointer?, _ size: Int) -> Int16 {
    guard let bytes = Desc.bytes(data, size) else { return Failure.parameter.rawValue }
    return Desc.change(list) { (value: inout Descriptor) throws(Failure) in try value.put(try Flattening.descriptor(type: type, bytes: bytes), at: index) }
}

/// Puts a descriptor into a list, as data is put.
@_cdecl("AEPutDesc")
public func putDescriptor(_ list: UnsafeMutableRawPointer?, _ index: Int, _ descriptor: UnsafeRawPointer?) -> Int16 {
    guard let item = Desc.read(descriptor) else { return Failure.parameter.rawValue }
    return Desc.change(list) { (value: inout Descriptor) throws(Failure) in try value.put(item, at: index) }
}

/// Hands out a value's type, its data as far as there is room, and the data's whole size.
private func deliverData(_ value: Descriptor, _ type: UnsafeMutablePointer<UInt32>?, _ data: UnsafeMutableRawPointer?, _ maximumSize: Int, _ actualSize: UnsafeMutablePointer<Int>?) {
    let bytes = Flattening.data(of: value)
    type?.pointee = value.type
    actualSize?.pointee = bytes.count
    Desc.copy(bytes, to: data, limit: maximumSize)
}

private func item(_ list: UnsafeRawPointer?, _ index: Int, as desired: UInt32, _ keyword: UnsafeMutablePointer<UInt32>?) -> Result<Descriptor, Failure> {
    guard let value = Desc.read(list) else { return .failure(.parameter) }
    do {
        let field = try value.item(at: index)
        keyword?.pointee = field.key
        return convert(field.value, to: desired)
    } catch {
        return .failure(error)
    }
}

/// The data of the item at a place, counted from 1, as a type, with its keyword.
@_cdecl("AEGetNthPtr")
public func getNthPointer(_ list: UnsafeRawPointer?, _ index: Int, _ desired: UInt32, _ keyword: UnsafeMutablePointer<UInt32>?, _ type: UnsafeMutablePointer<UInt32>?, _ data: UnsafeMutableRawPointer?, _ maximumSize: Int, _ actualSize: UnsafeMutablePointer<Int>?) -> Int16 {
    switch item(list, index, as: desired, keyword) {
    case .success(let value):
        deliverData(value, type, data, maximumSize, actualSize)
        return 0
    case .failure(let failure):
        return failure.rawValue
    }
}

/// The item at a place, counted from 1, as a descriptor of a type, with its keyword.
@_cdecl("AEGetNthDesc")
public func getNthDescriptor(_ list: UnsafeRawPointer?, _ index: Int, _ desired: UInt32, _ keyword: UnsafeMutablePointer<UInt32>?, _ result: UnsafeMutableRawPointer?) -> Int16 {
    deliver(item(list, index, as: desired, keyword), to: result)
}

/// The type and the size of the item at a place.
@_cdecl("AESizeOfNthItem")
public func sizeOfNthItem(_ list: UnsafeRawPointer?, _ index: Int, _ type: UnsafeMutablePointer<UInt32>?, _ size: UnsafeMutablePointer<Int>?) -> Int16 {
    switch item(list, index, as: Code.wildcard, nil) {
    case .success(let value):
        deliverData(value, type, nil, 0, size)
        return 0
    case .failure(let failure):
        return failure.rawValue
    }
}

/// Takes the item at a place out of a list.
@_cdecl("AEDeleteItem")
public func deleteItem(_ list: UnsafeMutableRawPointer?, _ index: Int) -> Int16 {
    Desc.change(list) { (value: inout Descriptor) throws(Failure) in try value.remove(at: index) }
}

// MARK: Arrays

private let dataArray: Int8 = 0, packedArray: Int8 = 1, descriptorArray: Int8 = 3, keyedArray: Int8 = 4

/// Fills a list from an array: of data items of one type and size, of descriptors, or of descriptors with keywords.
@_cdecl("AEPutArray")
public func putArray(_ list: UnsafeMutableRawPointer?, _ arrayType: Int8, _ array: UnsafeRawPointer?, _ itemType: UInt32, _ itemSize: Int, _ itemCount: Int) -> Int16 {
    guard let array, itemCount >= 0, itemSize >= 0 else { return Failure.parameter.rawValue }
    return Desc.change(list) { (value: inout Descriptor) throws(Failure) in
        switch arrayType {
        case dataArray, packedArray:
            guard case .list = value.content else { throw .wrongDataType }
            let items = (0..<itemCount).map { Descriptor(type: itemType, bytes: Desc.bytes(array + $0 * itemSize, itemSize) ?? []) }
            value.content = .list(items)
        case descriptorArray:
            guard case .list = value.content else { throw .wrongDataType }
            value.content = .list((0..<itemCount).compactMap { Desc.read(array + $0 * Desc.size) })
        case keyedArray:
            guard value.isRecord else { throw .wrongDataType }
            for index in 0..<itemCount {
                let entry = array + index * (4 + Desc.size)
                guard let item = Desc.read(entry + 4) else { continue }
                try value.set(item, forKey: entry.loadUnaligned(as: UInt32.self))
            }
        default:
            throw .parameter
        }
    }
}

/// Copies a list's items into an array of the same kinds, as many as there is room for, and says what they are.
///
/// Written from the documentation: the system answered a parameter error to every call it was tried with on
/// macOS 27.0, so what it does is not known.
@_cdecl("AEGetArray")
public func getArray(_ list: UnsafeRawPointer?, _ arrayType: Int8, _ array: UnsafeMutableRawPointer?, _ maximumSize: Int, _ itemType: UnsafeMutablePointer<UInt32>?, _ itemSize: UnsafeMutablePointer<Int>?, _ itemCount: UnsafeMutablePointer<Int>?) -> Int16 {
    guard let value = Desc.read(list), let array, maximumSize >= 0 else { return Failure.parameter.rawValue }
    return status { () throws(Failure) in
        let count = try value.count()
        var copied = 0
        switch arrayType {
        case dataArray, packedArray:
            guard count > 0 else { break }
            let first = try value.item(at: 1).value
            let size = Flattening.data(of: first).count
            itemType?.pointee = first.type
            itemSize?.pointee = size
            while copied < count, (copied + 1) * size <= maximumSize {
                Desc.copy(Flattening.data(of: try value.item(at: copied + 1).value), to: array + copied * size, limit: size)
                copied += 1
            }
        case descriptorArray:
            while copied < count, (copied + 1) * Desc.size <= maximumSize {
                Desc.write(try value.item(at: copied + 1).value, to: array + copied * Desc.size)
                copied += 1
            }
        case keyedArray:
            let stride = 4 + Desc.size
            while copied < count, (copied + 1) * stride <= maximumSize {
                let field = try value.item(at: copied + 1)
                (array + copied * stride).storeBytes(of: field.key, as: UInt32.self)
                Desc.write(field.value, to: array + copied * stride + 4)
                copied += 1
            }
        default:
            throw .parameter
        }
        itemCount?.pointee = copied
    }
}

// MARK: By keyword

/// Puts data under a keyword of a record or among an event's parameters.
@_cdecl("AEPutParamPtr")
public func putParameterPointer(_ record: UnsafeMutableRawPointer?, _ keyword: UInt32, _ type: UInt32, _ data: UnsafeRawPointer?, _ size: Int) -> Int16 {
    guard let bytes = Desc.bytes(data, size) else { return Failure.parameter.rawValue }
    return Desc.change(record) { (value: inout Descriptor) throws(Failure) in try value.set(try Flattening.descriptor(type: type, bytes: bytes), forKey: keyword) }
}

/// Puts a descriptor under a keyword of a record or among an event's parameters.
@_cdecl("AEPutParamDesc")
public func putParameterDescriptor(_ record: UnsafeMutableRawPointer?, _ keyword: UInt32, _ descriptor: UnsafeRawPointer?) -> Int16 {
    guard let item = Desc.read(descriptor) else { return Failure.parameter.rawValue }
    return Desc.change(record) { (value: inout Descriptor) throws(Failure) in try value.set(item, forKey: keyword) }
}

private func parameter(_ record: UnsafeRawPointer?, _ keyword: UInt32, as desired: UInt32, attribute: Bool = false) -> Result<Descriptor, Failure> {
    guard let value = Desc.read(record) else { return .failure(.parameter) }
    do {
        return convert(attribute ? try value.attribute(forKey: keyword) : try value.value(forKey: keyword), to: desired)
    } catch {
        return .failure(error)
    }
}

private func deliverData(_ found: Result<Descriptor, Failure>, _ type: UnsafeMutablePointer<UInt32>?, _ data: UnsafeMutableRawPointer?, _ maximumSize: Int, _ actualSize: UnsafeMutablePointer<Int>?) -> Int16 {
    switch found {
    case .success(let value):
        deliverData(value, type, data, maximumSize, actualSize)
        return 0
    case .failure(let failure):
        return failure.rawValue
    }
}

/// The data under a keyword, as a type.
@_cdecl("AEGetParamPtr")
public func getParameterPointer(_ record: UnsafeRawPointer?, _ keyword: UInt32, _ desired: UInt32, _ type: UnsafeMutablePointer<UInt32>?, _ data: UnsafeMutableRawPointer?, _ maximumSize: Int, _ actualSize: UnsafeMutablePointer<Int>?) -> Int16 {
    deliverData(parameter(record, keyword, as: desired), type, data, maximumSize, actualSize)
}

/// The descriptor under a keyword, as a type.
@_cdecl("AEGetParamDesc")
public func getParameterDescriptor(_ record: UnsafeRawPointer?, _ keyword: UInt32, _ desired: UInt32, _ result: UnsafeMutableRawPointer?) -> Int16 {
    deliver(parameter(record, keyword, as: desired), to: result)
}

/// The type and the size of what is under a keyword.
@_cdecl("AESizeOfParam")
public func sizeOfParameter(_ record: UnsafeRawPointer?, _ keyword: UInt32, _ type: UnsafeMutablePointer<UInt32>?, _ size: UnsafeMutablePointer<Int>?) -> Int16 {
    deliverData(parameter(record, keyword, as: Code.wildcard), type, nil, 0, size)
}

/// Takes what is under a keyword out.
@_cdecl("AEDeleteParam")
public func deleteParameter(_ record: UnsafeMutableRawPointer?, _ keyword: UInt32) -> Int16 {
    Desc.change(record) { (value: inout Descriptor) throws(Failure) in try value.removeValue(forKey: keyword) }
}

// MARK: Attributes

/// Puts data under a keyword among an event's attributes.
@_cdecl("AEPutAttributePtr")
public func putAttributePointer(_ event: UnsafeMutableRawPointer?, _ keyword: UInt32, _ type: UInt32, _ data: UnsafeRawPointer?, _ size: Int) -> Int16 {
    guard let bytes = Desc.bytes(data, size) else { return Failure.parameter.rawValue }
    return Desc.change(event) { (value: inout Descriptor) throws(Failure) in try value.setAttribute(try Flattening.descriptor(type: type, bytes: bytes), forKey: keyword) }
}

/// Puts a descriptor under a keyword among an event's attributes.
@_cdecl("AEPutAttributeDesc")
public func putAttributeDescriptor(_ event: UnsafeMutableRawPointer?, _ keyword: UInt32, _ descriptor: UnsafeRawPointer?) -> Int16 {
    guard let item = Desc.read(descriptor) else { return Failure.parameter.rawValue }
    return Desc.change(event) { (value: inout Descriptor) throws(Failure) in try value.setAttribute(item, forKey: keyword) }
}

/// The data of an attribute, as a type.
@_cdecl("AEGetAttributePtr")
public func getAttributePointer(_ event: UnsafeRawPointer?, _ keyword: UInt32, _ desired: UInt32, _ type: UnsafeMutablePointer<UInt32>?, _ data: UnsafeMutableRawPointer?, _ maximumSize: Int, _ actualSize: UnsafeMutablePointer<Int>?) -> Int16 {
    deliverData(parameter(event, keyword, as: desired, attribute: true), type, data, maximumSize, actualSize)
}

/// An attribute as a descriptor of a type.
@_cdecl("AEGetAttributeDesc")
public func getAttributeDescriptor(_ event: UnsafeRawPointer?, _ keyword: UInt32, _ desired: UInt32, _ result: UnsafeMutableRawPointer?) -> Int16 {
    deliver(parameter(event, keyword, as: desired, attribute: true), to: result)
}

/// The type and the size of an attribute.
@_cdecl("AESizeOfAttribute")
public func sizeOfAttribute(_ event: UnsafeRawPointer?, _ keyword: UInt32, _ type: UnsafeMutablePointer<UInt32>?, _ size: UnsafeMutablePointer<Int>?) -> Int16 {
    deliverData(parameter(event, keyword, as: Code.wildcard, attribute: true), type, nil, 0, size)
}
