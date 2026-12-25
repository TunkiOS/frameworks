import AEPrivate

// Object specifiers: making them, the accessors that find objects, and resolving a specifier to a token.

nonisolated(unsafe) private var accessors = (application: HandlerTable(), system: HandlerTable())
nonisolated(unsafe) private var disposeTokenCallback: UnsafeRawPointer?
nonisolated(unsafe) private var otherCallbacks: [UnsafeRawPointer?] = []

/// Gets the functions for object specifiers ready. There is nothing to get ready.
@_cdecl("AEObjectInit")
public func objectInit() -> Int16 { 0 }

private func disposeInputs(_ dispose: UInt8, _ inputs: UnsafeMutableRawPointer?...) {
    guard dispose != 0 else { return }
    for input in inputs { Desc.dispose(input) }
}

/// Makes an object specifier from the class wanted, what holds the object, and the key that picks it.
// QUIRK: asked to dispose of its inputs, the function lets go of the key and leaves the container's structure
// as it was, where the functions for ranges, comparisons and logical terms let go of everything they are given.
// Observed on macOS 27.0. Pinned by TestObjects in Tests/main.m.
@_cdecl("CreateObjSpecifier")
public func createObjectSpecifier(_ desiredClass: UInt32, _ container: UnsafeMutableRawPointer?, _ keyForm: UInt32, _ keyData: UnsafeMutableRawPointer?, _ dispose: UInt8, _ result: UnsafeMutableRawPointer?) -> Int16 {
    guard let from = Desc.read(container), let key = Desc.read(keyData) else { return Failure.parameter.rawValue }
    Desc.write(Specifier.object(desiredClass: desiredClass, container: from, keyForm: keyForm, keyData: key), to: result)
    disposeInputs(dispose, keyData)
    return 0
}

/// Makes the descriptor for a place counted from the start or, below zero, from the end.
@_cdecl("CreateOffsetDescriptor")
public func createOffsetDescriptor(_ offset: Int, _ result: UnsafeMutableRawPointer?) -> Int16 {
    Desc.write(.int32(Int32(truncatingIfNeeded: offset)), to: result)
    return 0
}

/// Makes the descriptor for a range between two objects.
@_cdecl("CreateRangeDescriptor")
public func createRangeDescriptor(_ start: UnsafeMutableRawPointer?, _ stop: UnsafeMutableRawPointer?, _ dispose: UInt8, _ result: UnsafeMutableRawPointer?) -> Int16 {
    guard let first = Desc.read(start), let last = Desc.read(stop) else { return Failure.parameter.rawValue }
    Desc.write(Specifier.range(start: first, stop: last), to: result)
    disposeInputs(dispose, start, stop)
    return 0
}

/// Makes the descriptor for a comparison of two operands.
@_cdecl("CreateCompDescriptor")
public func createComparisonDescriptor(_ comparison: UInt32, _ first: UnsafeMutableRawPointer?, _ second: UnsafeMutableRawPointer?, _ dispose: UInt8, _ result: UnsafeMutableRawPointer?) -> Int16 {
    guard let one = Desc.read(first), let other = Desc.read(second) else { return Failure.parameter.rawValue }
    Desc.write(Specifier.comparison(operator: comparison, one, other), to: result)
    disposeInputs(dispose, first, second)
    return 0
}

/// Makes the descriptor for terms joined by a logical operator.
@_cdecl("CreateLogicalDescriptor")
public func createLogicalDescriptor(_ terms: UnsafeMutableRawPointer?, _ logic: UInt32, _ dispose: UInt8, _ result: UnsafeMutableRawPointer?) -> Int16 {
    guard let list = Desc.read(terms) else { return Failure.parameter.rawValue }
    Desc.write(Specifier.logical(operator: logic, terms: list), to: result)
    disposeInputs(dispose, terms)
    return 0
}

/// Installs the function that finds objects of a class in containers whose tokens have a type.
@_cdecl("AEInstallObjectAccessor")
public func installObjectAccessor(_ desiredClass: UInt32, _ containerType: UInt32, _ accessor: UnsafeRawPointer?, _ context: UnsafeMutableRawPointer?, _ isSystem: UInt8) -> Int16 {
    let entry = HandlerEntry(handler: UInt(bitPattern: accessor), context: UInt(bitPattern: context))
    handlerLock.with {
        if isSystem != 0 { accessors.system.install(entry, first: desiredClass, second: containerType) } else { accessors.application.install(entry, first: desiredClass, second: containerType) }
    }
    return 0
}

/// The accessor installed for exactly a class and a type of container.
@_cdecl("AEGetObjectAccessor")
public func getObjectAccessor(_ desiredClass: UInt32, _ containerType: UInt32, _ accessor: UnsafeMutablePointer<UnsafeRawPointer?>?, _ context: UnsafeMutablePointer<UnsafeMutableRawPointer?>?, _ isSystem: UInt8) -> Int16 {
    let found = handlerLock.with { (isSystem != 0 ? accessors.system : accessors.application).entry(first: desiredClass, second: containerType) }
    guard let found else { return Failure.accessorNotFound.rawValue }
    accessor?.pointee = UnsafeRawPointer(bitPattern: found.handler)
    context?.pointee = UnsafeMutableRawPointer(bitPattern: found.context)
    return 0
}

/// Removes the accessor installed for a class and a type of container.
@_cdecl("AERemoveObjectAccessor")
public func removeObjectAccessor(_ desiredClass: UInt32, _ containerType: UInt32, _ accessor: UnsafeRawPointer?, _ isSystem: UInt8) -> Int16 {
    let removed = handlerLock.with {
        isSystem != 0
            ? accessors.system.remove(first: desiredClass, second: containerType, handler: UInt(bitPattern: accessor))
            : accessors.application.remove(first: desiredClass, second: containerType, handler: UInt(bitPattern: accessor))
    }
    return removed ? 0 : Failure.accessorNotFound.rawValue
}

private typealias Accessor = @convention(c) (UInt32, UnsafeRawPointer?, UInt32, UInt32, UnsafeRawPointer?, UnsafeMutableRawPointer?, UnsafeMutableRawPointer?) -> Int16

/// Asks the accessor for a class and the type of a container's token for a token. The answer is the accessor's
/// own number where it fails.
private func access(_ request: Specifier.Request) -> (status: Int16, token: Descriptor) {
    let entry = handlerLock.with {
        accessors.application.lookup(first: request.desiredClass, second: request.container.type)
            ?? accessors.system.lookup(first: request.desiredClass, second: request.container.type)
    }
    guard let entry, let function = UnsafeRawPointer(bitPattern: entry.handler) else { return (Failure.accessorNotFound.rawValue, .null) }
    let called = Desc.withTemporary(.null) { token in
        Desc.withTemporary(request.container) { container in
            Desc.withTemporary(request.keyData) { key in
                unsafeBitCast(function, to: Accessor.self)(
                    request.desiredClass, UnsafeRawPointer(container), request.containerClass, request.keyForm, UnsafeRawPointer(key), token,
                    UnsafeMutableRawPointer(bitPattern: entry.context))
            }.result
        }.result
    }
    return (called.result, called.value)
}

/// Resolves an object specifier to a token, asking an accessor for each object on the way in.
@_cdecl("AEResolve")
public func resolve(_ specifier: UnsafeRawPointer?, _ flags: Int16, _ token: UnsafeMutableRawPointer?) -> Int16 {
    guard let value = Desc.read(specifier) else { return Failure.parameter.rawValue }
    var accessorStatus: Int16 = 0
    do {
        let found = try Specifier.resolve(value) { (request: Specifier.Request) throws(Failure) -> Descriptor in
            let answer = access(request)
            guard answer.status == 0 else {
                accessorStatus = answer.status
                throw Failure.accessorNotFound
            }
            return answer.token
        }
        Desc.write(found, to: token)
        return 0
    } catch {
        Desc.clear(token)
        return accessorStatus != 0 ? accessorStatus : error.rawValue
    }
}

/// Asks the accessor for a class and a container's token for the token of an object.
@_cdecl("AECallObjectAccessor")
public func callObjectAccessor(_ desiredClass: UInt32, _ container: UnsafeRawPointer?, _ containerClass: UInt32, _ keyForm: UInt32, _ keyData: UnsafeRawPointer?, _ token: UnsafeMutableRawPointer?) -> Int16 {
    guard let from = Desc.read(container), let key = Desc.read(keyData) else { return Failure.parameter.rawValue }
    let answer = access(Specifier.Request(desiredClass: desiredClass, container: from, containerClass: containerClass, keyForm: keyForm, keyData: key))
    if answer.status == 0 { Desc.write(answer.token, to: token) } else { Desc.clear(token) }
    return answer.status
}

/// Keeps the functions an application has for comparing, counting and marking objects and for letting go of
/// tokens. Only the last kind is called here.
@_cdecl("AESetObjectCallbacks")
public func setObjectCallbacks(_ compare: UnsafeRawPointer?, _ count: UnsafeRawPointer?, _ disposeToken: UnsafeRawPointer?, _ getMarkToken: UnsafeRawPointer?, _ mark: UnsafeRawPointer?, _ adjustMarks: UnsafeRawPointer?, _ getErrorDescriptor: UnsafeRawPointer?) -> Int16 {
    handlerLock.with {
        disposeTokenCallback = disposeToken
        otherCallbacks = [compare, count, getMarkToken, mark, adjustMarks, getErrorDescriptor]
    }
    return 0
}

/// Lets go of a token: through the application's function for that, and as a descriptor where there is none or
/// it says that it did not handle the token.
@_cdecl("AEDisposeToken")
public func disposeToken(_ token: UnsafeMutableRawPointer?) -> Int16 {
    if let callback = handlerLock.with({ disposeTokenCallback }) {
        let answer = unsafeBitCast(callback, to: (@convention(c) (UnsafeMutableRawPointer?) -> Int16).self)(token)
        if answer != Failure.eventNotHandled.rawValue { return answer }
    }
    Desc.dispose(token)
    return 0
}
