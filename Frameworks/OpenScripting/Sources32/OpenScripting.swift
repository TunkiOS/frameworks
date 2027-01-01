// The Open Scripting Architecture's calls in the 32-bit OpenScripting on
// Linux, where there is no scripting component: none can be opened, so no
// component instance a program passes is one, and each call that takes one
// answers badComponentInstance. What a call would give back is cleared first,
// for a program that reads it without looking at the result: a script ID to
// kOSANullScript, a descriptor to the null descriptor, a reference to none.
#if !canImport(Darwin) && !_pointerBitWidth(_64)

/// badComponentInstance.
private let badInstance = Int(Int32(bitPattern: 0x8000_8001))

/// Makes a descriptor the null one: typeNull, with no data.
private func clearDescriptor(_ descriptor: UnsafeMutableRawPointer?) {
    descriptor?.storeBytes(of: 0x6E75_6C6C, as: UInt32.self)
    descriptor?.storeBytes(of: 0, toByteOffset: 4, as: UInt.self)
}

/// OSALoad: badComponentInstance, with nothing given back.
@c(OSALoad)
public func osaLoad(_ scriptingComponent: UnsafeMutableRawPointer?, _ scriptData: UnsafeRawPointer?,
        _ modeFlags: Int, _ resultingScriptID: UnsafeMutableRawPointer?) -> Int {
    resultingScriptID?.storeBytes(of: 0, as: UInt32.self)
    return badInstance
}

/// OSAStore: badComponentInstance, with nothing given back.
@c(OSAStore)
public func osaStore(_ scriptingComponent: UnsafeMutableRawPointer?, _ scriptID: UInt32,
        _ desiredType: UInt32, _ modeFlags: Int, _ resultingScriptData: UnsafeMutableRawPointer?) -> Int {
    clearDescriptor(resultingScriptData)
    return badInstance
}

/// OSAExecute: badComponentInstance, with nothing given back.
@c(OSAExecute)
public func osaExecute(_ scriptingComponent: UnsafeMutableRawPointer?, _ compiledScriptID: UInt32,
        _ contextID: UInt32, _ modeFlags: Int, _ resultingScriptValueID: UnsafeMutableRawPointer?) -> Int {
    resultingScriptValueID?.storeBytes(of: 0, as: UInt32.self)
    return badInstance
}

/// OSADisplay: badComponentInstance, with nothing given back.
@c(OSADisplay)
public func osaDisplay(_ scriptingComponent: UnsafeMutableRawPointer?, _ scriptValueID: UInt32,
        _ desiredType: UInt32, _ modeFlags: Int, _ resultingText: UnsafeMutableRawPointer?) -> Int {
    clearDescriptor(resultingText)
    return badInstance
}

/// OSAScriptError: badComponentInstance, with nothing given back.
@c(OSAScriptError)
public func osaScriptError(_ scriptingComponent: UnsafeMutableRawPointer?, _ selector: UInt32,
        _ desiredType: UInt32, _ resultingErrorDescription: UnsafeMutableRawPointer?) -> Int {
    clearDescriptor(resultingErrorDescription)
    return badInstance
}

/// OSADispose: badComponentInstance.
@c(OSADispose)
public func osaDispose(_ scriptingComponent: UnsafeMutableRawPointer?, _ scriptID: UInt32) -> Int { badInstance }

/// OSASetScriptInfo: badComponentInstance.
@c(OSASetScriptInfo)
public func osaSetScriptInfo(_ scriptingComponent: UnsafeMutableRawPointer?, _ scriptID: UInt32, _ selector: UInt32, _ value: Int) -> Int { badInstance }

/// OSAGetScriptInfo: badComponentInstance, with nothing given back.
@c(OSAGetScriptInfo)
public func osaGetScriptInfo(_ scriptingComponent: UnsafeMutableRawPointer?, _ scriptID: UInt32,
        _ selector: UInt32, _ result: UnsafeMutableRawPointer?) -> Int {
    result?.storeBytes(of: 0, as: UInt32.self)
    return badInstance
}

/// OSASetActiveProc: badComponentInstance.
@c(OSASetActiveProc)
public func osaSetActiveProc(_ scriptingComponent: UnsafeMutableRawPointer?, _ activeProc: UnsafeMutableRawPointer?, _ refCon: Int) -> Int { badInstance }

/// OSAGetActiveProc: badComponentInstance.
@c(OSAGetActiveProc)
public func osaGetActiveProc(_ scriptingComponent: UnsafeMutableRawPointer?,
        _ activeProc: UnsafeMutableRawPointer?, _ refCon: UnsafeMutableRawPointer?) -> Int { badInstance }

/// OSAScriptingComponentName: badComponentInstance, with nothing given back.
@c(OSAScriptingComponentName)
public func osaScriptingComponentName(_ scriptingComponent: UnsafeMutableRawPointer?,
        _ resultingScriptingComponentName: UnsafeMutableRawPointer?) -> Int {
    clearDescriptor(resultingScriptingComponentName)
    return badInstance
}

/// OSACompile: badComponentInstance.
@c(OSACompile)
public func osaCompile(_ scriptingComponent: UnsafeMutableRawPointer?, _ sourceData: UnsafeRawPointer?,
        _ modeFlags: Int, _ previousAndResultingScriptID: UnsafeMutableRawPointer?) -> Int { badInstance }

/// OSACopyID: badComponentInstance, with nothing given back.
@c(OSACopyID)
public func osaCopyID(_ scriptingComponent: UnsafeMutableRawPointer?, _ fromID: UInt32, _ toID: UnsafeMutableRawPointer?) -> Int {
    toID?.storeBytes(of: 0, as: UInt32.self)
    return badInstance
}

/// OSAGetSource: badComponentInstance, with nothing given back.
@c(OSAGetSource)
public func osaGetSource(_ scriptingComponent: UnsafeMutableRawPointer?, _ scriptID: UInt32,
        _ desiredType: UInt32, _ resultingSourceData: UnsafeMutableRawPointer?) -> Int {
    clearDescriptor(resultingSourceData)
    return badInstance
}

/// OSACoerceFromDesc: badComponentInstance, with nothing given back.
@c(OSACoerceFromDesc)
public func osaCoerceFromDesc(_ scriptingComponent: UnsafeMutableRawPointer?, _ scriptData: UnsafeRawPointer?,
        _ modeFlags: Int, _ resultingScriptID: UnsafeMutableRawPointer?) -> Int {
    resultingScriptID?.storeBytes(of: 0, as: UInt32.self)
    return badInstance
}

/// OSACoerceToDesc: badComponentInstance, with nothing given back.
@c(OSACoerceToDesc)
public func osaCoerceToDesc(_ scriptingComponent: UnsafeMutableRawPointer?, _ scriptID: UInt32,
        _ desiredType: UInt32, _ modeFlags: Int, _ result: UnsafeMutableRawPointer?) -> Int {
    clearDescriptor(result)
    return badInstance
}

/// OSASetSendProc: badComponentInstance.
@c(OSASetSendProc)
public func osaSetSendProc(_ scriptingComponent: UnsafeMutableRawPointer?, _ sendProc: UnsafeMutableRawPointer?, _ refCon: Int) -> Int { badInstance }

/// OSAGetSendProc: badComponentInstance.
@c(OSAGetSendProc)
public func osaGetSendProc(_ scriptingComponent: UnsafeMutableRawPointer?,
        _ sendProc: UnsafeMutableRawPointer?, _ refCon: UnsafeMutableRawPointer?) -> Int { badInstance }

/// OSASetCreateProc: badComponentInstance.
@c(OSASetCreateProc)
public func osaSetCreateProc(_ scriptingComponent: UnsafeMutableRawPointer?, _ createProc: UnsafeMutableRawPointer?, _ refCon: Int) -> Int { badInstance }

/// OSAGetCreateProc: badComponentInstance.
@c(OSAGetCreateProc)
public func osaGetCreateProc(_ scriptingComponent: UnsafeMutableRawPointer?,
        _ createProc: UnsafeMutableRawPointer?, _ refCon: UnsafeMutableRawPointer?) -> Int { badInstance }

/// OSASetDefaultTarget: badComponentInstance.
@c(OSASetDefaultTarget)
public func osaSetDefaultTarget(_ scriptingComponent: UnsafeMutableRawPointer?, _ target: UnsafeRawPointer?) -> Int { badInstance }

/// OSAStartRecording: badComponentInstance.
@c(OSAStartRecording)
public func osaStartRecording(_ scriptingComponent: UnsafeMutableRawPointer?, _ compiledScriptToModifyID: UnsafeMutableRawPointer?) -> Int { badInstance }

/// OSAStopRecording: badComponentInstance.
@c(OSAStopRecording)
public func osaStopRecording(_ scriptingComponent: UnsafeMutableRawPointer?, _ compiledScriptID: UInt32) -> Int { badInstance }

/// OSALoadExecute: badComponentInstance, with nothing given back.
@c(OSALoadExecute)
public func osaLoadExecute(_ scriptingComponent: UnsafeMutableRawPointer?, _ scriptData: UnsafeRawPointer?,
        _ contextID: UInt32, _ modeFlags: Int, _ resultingScriptValueID: UnsafeMutableRawPointer?) -> Int {
    resultingScriptValueID?.storeBytes(of: 0, as: UInt32.self)
    return badInstance
}

/// OSACompileExecute: badComponentInstance, with nothing given back.
@c(OSACompileExecute)
public func osaCompileExecute(_ scriptingComponent: UnsafeMutableRawPointer?, _ sourceData: UnsafeRawPointer?,
        _ contextID: UInt32, _ modeFlags: Int, _ resultingScriptValueID: UnsafeMutableRawPointer?) -> Int {
    resultingScriptValueID?.storeBytes(of: 0, as: UInt32.self)
    return badInstance
}

/// OSADoScript: badComponentInstance, with nothing given back.
@c(OSADoScript)
public func osaDoScript(_ scriptingComponent: UnsafeMutableRawPointer?, _ sourceData: UnsafeRawPointer?, _ contextID: UInt32,
        _ desiredType: UInt32, _ modeFlags: Int, _ resultingText: UnsafeMutableRawPointer?) -> Int {
    clearDescriptor(resultingText)
    return badInstance
}

/// OSASetCurrentDialect: badComponentInstance.
@c(OSASetCurrentDialect)
public func osaSetCurrentDialect(_ scriptingComponent: UnsafeMutableRawPointer?, _ dialectCode: Int16) -> Int { badInstance }

/// OSAGetCurrentDialect: badComponentInstance, with nothing given back.
@c(OSAGetCurrentDialect)
public func osaGetCurrentDialect(_ scriptingComponent: UnsafeMutableRawPointer?, _ resultingDialectCode: UnsafeMutableRawPointer?) -> Int {
    resultingDialectCode?.storeBytes(of: 0, as: Int16.self)
    return badInstance
}

/// OSAAvailableDialects: badComponentInstance, with nothing given back.
@c(OSAAvailableDialects)
public func osaAvailableDialects(_ scriptingComponent: UnsafeMutableRawPointer?, _ resultingDialectInfoList: UnsafeMutableRawPointer?) -> Int {
    clearDescriptor(resultingDialectInfoList)
    return badInstance
}

/// OSAGetDialectInfo: badComponentInstance, with nothing given back.
@c(OSAGetDialectInfo)
public func osaGetDialectInfo(_ scriptingComponent: UnsafeMutableRawPointer?, _ dialectCode: Int16,
        _ selector: UInt32, _ resultingDialectInfo: UnsafeMutableRawPointer?) -> Int {
    clearDescriptor(resultingDialectInfo)
    return badInstance
}

/// OSAAvailableDialectCodeList: badComponentInstance, with nothing given back.
@c(OSAAvailableDialectCodeList)
public func osaAvailableDialectCodeList(_ scriptingComponent: UnsafeMutableRawPointer?, _ resultingDialectCodeList: UnsafeMutableRawPointer?) -> Int {
    clearDescriptor(resultingDialectCodeList)
    return badInstance
}

/// OSASetResumeDispatchProc: badComponentInstance.
@c(OSASetResumeDispatchProc)
public func osaSetResumeDispatchProc(_ scriptingComponent: UnsafeMutableRawPointer?,
        _ resumeDispatchProc: UnsafeMutableRawPointer?, _ refCon: Int) -> Int { badInstance }

/// OSAGetResumeDispatchProc: badComponentInstance.
@c(OSAGetResumeDispatchProc)
public func osaGetResumeDispatchProc(_ scriptingComponent: UnsafeMutableRawPointer?,
        _ resumeDispatchProc: UnsafeMutableRawPointer?, _ refCon: UnsafeMutableRawPointer?) -> Int { badInstance }

/// OSAExecuteEvent: badComponentInstance, with nothing given back.
@c(OSAExecuteEvent)
public func osaExecuteEvent(_ scriptingComponent: UnsafeMutableRawPointer?, _ theAppleEvent: UnsafeRawPointer?,
        _ contextID: UInt32, _ modeFlags: Int, _ resultingScriptValueID: UnsafeMutableRawPointer?) -> Int {
    resultingScriptValueID?.storeBytes(of: 0, as: UInt32.self)
    return badInstance
}

/// OSADoEvent: badComponentInstance, with nothing given back.
@c(OSADoEvent)
public func osaDoEvent(_ scriptingComponent: UnsafeMutableRawPointer?, _ theAppleEvent: UnsafeRawPointer?,
        _ contextID: UInt32, _ modeFlags: Int, _ reply: UnsafeMutableRawPointer?) -> Int {
    clearDescriptor(reply)
    return badInstance
}

/// OSAMakeContext: badComponentInstance, with nothing given back.
@c(OSAMakeContext)
public func osaMakeContext(_ scriptingComponent: UnsafeMutableRawPointer?, _ contextName: UnsafeRawPointer?,
        _ parentContext: UInt32, _ resultingContextID: UnsafeMutableRawPointer?) -> Int {
    resultingContextID?.storeBytes(of: 0, as: UInt32.self)
    return badInstance
}

/// OSADebuggerCreateSession: badComponentInstance, with nothing given back.
@c(OSADebuggerCreateSession)
public func osaDebuggerCreateSession(_ scriptingComponent: UnsafeMutableRawPointer?, _ inScript: UInt32,
        _ inContext: UInt32, _ outSession: UnsafeMutableRawPointer?) -> Int {
    outSession?.storeBytes(of: 0, as: UInt32.self)
    return badInstance
}

/// OSADebuggerGetSessionState: badComponentInstance, with nothing given back.
@c(OSADebuggerGetSessionState)
public func osaDebuggerGetSessionState(_ scriptingComponent: UnsafeMutableRawPointer?,
        _ inSession: UnsafeMutableRawPointer?, _ outState: UnsafeMutableRawPointer?) -> Int {
    clearDescriptor(outState)
    return badInstance
}

/// OSADebuggerSessionStep: badComponentInstance.
@c(OSADebuggerSessionStep)
public func osaDebuggerSessionStep(_ scriptingComponent: UnsafeMutableRawPointer?, _ inSession: UnsafeMutableRawPointer?, _ inKind: UInt32) -> Int { badInstance }

/// OSADebuggerDisposeSession: badComponentInstance.
@c(OSADebuggerDisposeSession)
public func osaDebuggerDisposeSession(_ scriptingComponent: UnsafeMutableRawPointer?, _ inSession: UnsafeMutableRawPointer?) -> Int { badInstance }

/// OSADebuggerGetStatementRanges: badComponentInstance, with nothing given back.
@c(OSADebuggerGetStatementRanges)
public func osaDebuggerGetStatementRanges(_ scriptingComponent: UnsafeMutableRawPointer?,
        _ inSession: UnsafeMutableRawPointer?, _ outStatementRangeArray: UnsafeMutableRawPointer?) -> Int {
    clearDescriptor(outStatementRangeArray)
    return badInstance
}

/// OSADebuggerGetBreakpoint: badComponentInstance, with nothing given back.
@c(OSADebuggerGetBreakpoint)
public func osaDebuggerGetBreakpoint(_ scriptingComponent: UnsafeMutableRawPointer?, _ inSession: UnsafeMutableRawPointer?,
        _ inSrcOffset: UInt32, _ outBreakpoint: UnsafeMutableRawPointer?) -> Int {
    outBreakpoint?.storeBytes(of: 0, as: UInt32.self)
    return badInstance
}

/// OSADebuggerSetBreakpoint: badComponentInstance.
@c(OSADebuggerSetBreakpoint)
public func osaDebuggerSetBreakpoint(_ scriptingComponent: UnsafeMutableRawPointer?, _ inSession: UnsafeMutableRawPointer?,
        _ inSrcOffset: UInt32, _ inBreakpoint: UInt32) -> Int { badInstance }

/// OSADebuggerGetDefaultBreakpoint: badComponentInstance, with nothing given back.
@c(OSADebuggerGetDefaultBreakpoint)
public func osaDebuggerGetDefaultBreakpoint(_ scriptingComponent: UnsafeMutableRawPointer?,
        _ inSession: UnsafeMutableRawPointer?, _ outBreakpoint: UnsafeMutableRawPointer?) -> Int {
    outBreakpoint?.storeBytes(of: 0, as: UInt32.self)
    return badInstance
}

/// OSADebuggerGetCurrentCallFrame: badComponentInstance, with nothing given back.
@c(OSADebuggerGetCurrentCallFrame)
public func osaDebuggerGetCurrentCallFrame(_ scriptingComponent: UnsafeMutableRawPointer?,
        _ inSession: UnsafeMutableRawPointer?, _ outCallFrame: UnsafeMutableRawPointer?) -> Int {
    outCallFrame?.storeBytes(of: 0, as: UInt32.self)
    return badInstance
}

/// OSADebuggerGetCallFrameState: badComponentInstance, with nothing given back.
@c(OSADebuggerGetCallFrameState)
public func osaDebuggerGetCallFrameState(_ scriptingComponent: UnsafeMutableRawPointer?,
        _ inCallFrame: UnsafeMutableRawPointer?, _ outState: UnsafeMutableRawPointer?) -> Int {
    clearDescriptor(outState)
    return badInstance
}

/// OSADebuggerGetVariable: badComponentInstance, with nothing given back.
@c(OSADebuggerGetVariable)
public func osaDebuggerGetVariable(_ scriptingComponent: UnsafeMutableRawPointer?, _ inCallFrame: UnsafeMutableRawPointer?,
        _ inVariableName: UnsafeRawPointer?, _ outVariable: UnsafeMutableRawPointer?) -> Int {
    outVariable?.storeBytes(of: 0, as: UInt32.self)
    return badInstance
}

/// OSADebuggerSetVariable: badComponentInstance.
@c(OSADebuggerSetVariable)
public func osaDebuggerSetVariable(_ scriptingComponent: UnsafeMutableRawPointer?, _ inCallFrame: UnsafeMutableRawPointer?,
        _ inVariableName: UnsafeRawPointer?, _ inVariable: UInt32) -> Int { badInstance }

/// OSADebuggerGetPreviousCallFrame: badComponentInstance, with nothing given back.
@c(OSADebuggerGetPreviousCallFrame)
public func osaDebuggerGetPreviousCallFrame(_ scriptingComponent: UnsafeMutableRawPointer?,
        _ inCurrentFrame: UnsafeMutableRawPointer?, _ outPrevFrame: UnsafeMutableRawPointer?) -> Int {
    outPrevFrame?.storeBytes(of: 0, as: UInt32.self)
    return badInstance
}

/// OSADebuggerDisposeCallFrame: badComponentInstance.
@c(OSADebuggerDisposeCallFrame)
public func osaDebuggerDisposeCallFrame(_ scriptingComponent: UnsafeMutableRawPointer?, _ inCallFrame: UnsafeMutableRawPointer?) -> Int { badInstance }

/// OSALoadFile: badComponentInstance, with nothing given back.
@c(OSALoadFile)
public func osaLoadFile(_ scriptingComponent: UnsafeMutableRawPointer?, _ scriptFile: UnsafeRawPointer?,
        _ storable: UnsafeMutableRawPointer?, _ modeFlags: Int, _ resultingScriptID: UnsafeMutableRawPointer?) -> Int {
    resultingScriptID?.storeBytes(of: 0, as: UInt32.self)
    return badInstance
}

/// OSAStoreFile: badComponentInstance.
@c(OSAStoreFile)
public func osaStoreFile(_ scriptingComponent: UnsafeMutableRawPointer?, _ scriptID: UInt32,
        _ desiredType: UInt32, _ modeFlags: Int, _ scriptFile: UnsafeRawPointer?) -> Int { badInstance }

/// OSALoadExecuteFile: badComponentInstance, with nothing given back.
@c(OSALoadExecuteFile)
public func osaLoadExecuteFile(_ scriptingComponent: UnsafeMutableRawPointer?, _ scriptFile: UnsafeRawPointer?,
        _ contextID: UInt32, _ modeFlags: Int, _ resultingScriptValueID: UnsafeMutableRawPointer?) -> Int {
    resultingScriptValueID?.storeBytes(of: 0, as: UInt32.self)
    return badInstance
}

/// OSADoScriptFile: badComponentInstance, with nothing given back.
@c(OSADoScriptFile)
public func osaDoScriptFile(_ scriptingComponent: UnsafeMutableRawPointer?, _ scriptFile: UnsafeRawPointer?, _ contextID: UInt32,
        _ desiredType: UInt32, _ modeFlags: Int, _ resultingText: UnsafeMutableRawPointer?) -> Int {
    clearDescriptor(resultingText)
    return badInstance
}

/// OSAGetDefaultScriptingComponent: badComponentInstance.
@c(OSAGetDefaultScriptingComponent)
public func osaGetDefaultScriptingComponent(_ genericScriptingComponent: UnsafeMutableRawPointer?,
        _ scriptingSubType: UnsafeMutableRawPointer?) -> Int { badInstance }

/// OSASetDefaultScriptingComponent: badComponentInstance.
@c(OSASetDefaultScriptingComponent)
public func osaSetDefaultScriptingComponent(_ genericScriptingComponent: UnsafeMutableRawPointer?, _ scriptingSubType: UInt32) -> Int { badInstance }

/// OSAGetScriptingComponent: badComponentInstance, with nothing given back.
@c(OSAGetScriptingComponent)
public func osaGetScriptingComponent(_ genericScriptingComponent: UnsafeMutableRawPointer?,
        _ scriptingSubType: UInt32, _ scriptingInstance: UnsafeMutableRawPointer?) -> Int {
    scriptingInstance?.storeBytes(of: 0, as: UInt32.self)
    return badInstance
}

/// OSAGetScriptingComponentFromStored: badComponentInstance.
@c(OSAGetScriptingComponentFromStored)
public func osaGetScriptingComponentFromStored(_ genericScriptingComponent: UnsafeMutableRawPointer?,
        _ scriptData: UnsafeRawPointer?, _ scriptingSubType: UnsafeMutableRawPointer?) -> Int { badInstance }

/// OSAGenericToRealID: badComponentInstance, with nothing given back.
@c(OSAGenericToRealID)
public func osaGenericToRealID(_ genericScriptingComponent: UnsafeMutableRawPointer?,
        _ theScriptID: UnsafeMutableRawPointer?, _ theExactComponent: UnsafeMutableRawPointer?) -> Int {
    theExactComponent?.storeBytes(of: 0, as: UInt32.self)
    return badInstance
}

/// OSARealToGenericID: badComponentInstance.
@c(OSARealToGenericID)
public func osaRealToGenericID(_ genericScriptingComponent: UnsafeMutableRawPointer?,
        _ theScriptID: UnsafeMutableRawPointer?, _ theExactComponent: UnsafeMutableRawPointer?) -> Int { badInstance }

/// ASInit: badComponentInstance.
@c(ASInit)
public func asInit(_ scriptingComponent: UnsafeMutableRawPointer?, _ modeFlags: Int, _ minStackSize: Int, _ preferredStackSize: Int,
        _ maxStackSize: Int, _ minHeapSize: Int, _ preferredHeapSize: Int, _ maxHeapSize: Int) -> Int { badInstance }

/// ASSetSourceStyles: badComponentInstance.
@c(ASSetSourceStyles)
public func asSetSourceStyles(_ scriptingComponent: UnsafeMutableRawPointer?, _ sourceStyles: UnsafeMutableRawPointer?) -> Int { badInstance }

/// ASGetSourceStyles: badComponentInstance, with nothing given back.
@c(ASGetSourceStyles)
public func asGetSourceStyles(_ scriptingComponent: UnsafeMutableRawPointer?, _ resultingSourceStyles: UnsafeMutableRawPointer?) -> Int {
    resultingSourceStyles?.storeBytes(of: 0, as: UInt32.self)
    return badInstance
}

/// ASGetSourceStyleNames: badComponentInstance, with nothing given back.
@c(ASGetSourceStyleNames)
public func asGetSourceStyleNames(_ scriptingComponent: UnsafeMutableRawPointer?,
        _ modeFlags: Int, _ resultingSourceStyleNamesList: UnsafeMutableRawPointer?) -> Int {
    clearDescriptor(resultingSourceStyleNamesList)
    return badInstance
}

/// OSASetProperty: badComponentInstance.
@c(OSASetProperty)
public func osaSetProperty(_ scriptingComponent: UnsafeMutableRawPointer?, _ modeFlags: Int,
        _ contextID: UInt32, _ variableName: UnsafeRawPointer?, _ scriptValueID: UInt32) -> Int { badInstance }

/// OSAGetProperty: badComponentInstance, with nothing given back.
@c(OSAGetProperty)
public func osaGetProperty(_ scriptingComponent: UnsafeMutableRawPointer?, _ modeFlags: Int,
        _ contextID: UInt32, _ variableName: UnsafeRawPointer?, _ resultingScriptValueID: UnsafeMutableRawPointer?) -> Int {
    resultingScriptValueID?.storeBytes(of: 0, as: UInt32.self)
    return badInstance
}

/// OSAGetPropertyNames: badComponentInstance, with nothing given back.
@c(OSAGetPropertyNames)
public func osaGetPropertyNames(_ scriptingComponent: UnsafeMutableRawPointer?, _ modeFlags: Int,
        _ contextID: UInt32, _ resultingPropertyNames: UnsafeMutableRawPointer?) -> Int {
    clearDescriptor(resultingPropertyNames)
    return badInstance
}

/// OSASetHandler: badComponentInstance.
@c(OSASetHandler)
public func osaSetHandler(_ scriptingComponent: UnsafeMutableRawPointer?, _ modeFlags: Int,
        _ contextID: UInt32, _ handlerName: UnsafeRawPointer?, _ compiledScriptID: UInt32) -> Int { badInstance }

/// OSAGetHandler: badComponentInstance, with nothing given back.
@c(OSAGetHandler)
public func osaGetHandler(_ scriptingComponent: UnsafeMutableRawPointer?, _ modeFlags: Int,
        _ contextID: UInt32, _ handlerName: UnsafeRawPointer?, _ resultingCompiledScriptID: UnsafeMutableRawPointer?) -> Int {
    resultingCompiledScriptID?.storeBytes(of: 0, as: UInt32.self)
    return badInstance
}

/// OSAGetHandlerNames: badComponentInstance, with nothing given back.
@c(OSAGetHandlerNames)
public func osaGetHandlerNames(_ scriptingComponent: UnsafeMutableRawPointer?, _ modeFlags: Int,
        _ contextID: UInt32, _ resultingHandlerNames: UnsafeMutableRawPointer?) -> Int {
    clearDescriptor(resultingHandlerNames)
    return badInstance
}

/// OSAGetAppTerminology: badComponentInstance, with nothing given back.
@c(OSAGetAppTerminology)
public func osaGetAppTerminology(_ scriptingComponent: UnsafeMutableRawPointer?, _ modeFlags: Int, _ fileSpec: UnsafeMutableRawPointer?,
        _ terminologyID: Int16, _ didLaunch: UnsafeMutableRawPointer?, _ terminologyList: UnsafeMutableRawPointer?) -> Int {
    clearDescriptor(terminologyList)
    return badInstance
}

/// OSAGetSysTerminology: badComponentInstance, with nothing given back.
@c(OSAGetSysTerminology)
public func osaGetSysTerminology(_ scriptingComponent: UnsafeMutableRawPointer?, _ modeFlags: Int,
        _ terminologyID: Int16, _ terminologyList: UnsafeMutableRawPointer?) -> Int {
    clearDescriptor(terminologyList)
    return badInstance
}

/// ASSetProperty: badComponentInstance.
@c(ASSetProperty)
public func asSetProperty(_ scriptingComponent: UnsafeMutableRawPointer?, _ contextID: UInt32,
        _ variableName: UnsafeRawPointer?, _ scriptValueID: UInt32) -> Int { badInstance }

/// ASGetProperty: badComponentInstance, with nothing given back.
@c(ASGetProperty)
public func asGetProperty(_ scriptingComponent: UnsafeMutableRawPointer?, _ contextID: UInt32,
        _ variableName: UnsafeRawPointer?, _ resultingScriptValueID: UnsafeMutableRawPointer?) -> Int {
    resultingScriptValueID?.storeBytes(of: 0, as: UInt32.self)
    return badInstance
}

/// ASSetHandler: badComponentInstance.
@c(ASSetHandler)
public func asSetHandler(_ scriptingComponent: UnsafeMutableRawPointer?, _ contextID: UInt32,
        _ handlerName: UnsafeRawPointer?, _ compiledScriptID: UInt32) -> Int { badInstance }

/// ASGetHandler: badComponentInstance, with nothing given back.
@c(ASGetHandler)
public func asGetHandler(_ scriptingComponent: UnsafeMutableRawPointer?, _ contextID: UInt32,
        _ handlerName: UnsafeRawPointer?, _ resultingCompiledScriptID: UnsafeMutableRawPointer?) -> Int {
    resultingCompiledScriptID?.storeBytes(of: 0, as: UInt32.self)
    return badInstance
}

/// ASGetAppTerminology: badComponentInstance, with nothing given back.
@c(ASGetAppTerminology)
public func asGetAppTerminology(_ scriptingComponent: UnsafeMutableRawPointer?, _ fileSpec: UnsafeMutableRawPointer?,
        _ terminologID: Int16, _ didLaunch: UnsafeMutableRawPointer?, _ terminologyList: UnsafeMutableRawPointer?) -> Int {
    clearDescriptor(terminologyList)
    return badInstance
}

// MARK: Universal procedure pointers, each of which is its procedure

/// An active procedure: the program's reference value.
private typealias Active = @convention(c) (Int) -> Int16
/// A create procedure: an event's class and ID, its target, return ID and transaction, where to make it, and the reference value.
private typealias CreateAppleEvent = @convention(c) (UInt32, UInt32, UnsafeRawPointer?, Int16, Int, UnsafeMutableRawPointer?, Int) -> Int16
/// A send procedure: an event and its reply, the mode, priority and timeout, the idle and filter procedures, and the reference value.
private typealias Send = @convention(c) (UnsafeRawPointer?, UnsafeMutableRawPointer?, Int32, Int16, Int, UnsafeMutableRawPointer?,
                                         UnsafeMutableRawPointer?, Int) -> Int16
/// paramErr, for a procedure pointer that is none.
private let parameterError: Int16 = -50

/// NewOSAActiveUPP: the procedure itself.
@c(NewOSAActiveUPP)
public func newOSAActiveUPP(_ userRoutine: UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer? { userRoutine }

/// NewOSACreateAppleEventUPP: the procedure itself.
@c(NewOSACreateAppleEventUPP)
public func newOSACreateAppleEventUPP(_ userRoutine: UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer? { userRoutine }

/// NewOSASendUPP: the procedure itself.
@c(NewOSASendUPP)
public func newOSASendUPP(_ userRoutine: UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer? { userRoutine }

/// DisposeOSAActiveUPP: nothing to free.
@c(DisposeOSAActiveUPP)
public func disposeOSAActiveUPP(_ userUPP: UnsafeMutableRawPointer?) {}

/// DisposeOSACreateAppleEventUPP: nothing to free.
@c(DisposeOSACreateAppleEventUPP)
public func disposeOSACreateAppleEventUPP(_ userUPP: UnsafeMutableRawPointer?) {}

/// DisposeOSASendUPP: nothing to free.
@c(DisposeOSASendUPP)
public func disposeOSASendUPP(_ userUPP: UnsafeMutableRawPointer?) {}

/// InvokeOSAActiveUPP: calls the procedure and gives its result; paramErr with none.
@c(InvokeOSAActiveUPP)
public func invokeOSAActiveUPP(_ refCon: Int, _ userUPP: UnsafeMutableRawPointer?) -> Int16 {
    userUPP.map { unsafeBitCast($0, to: Active.self)(refCon) } ?? parameterError
}

/// InvokeOSACreateAppleEventUPP: calls the procedure and gives its result; paramErr with none.
@c(InvokeOSACreateAppleEventUPP)
public func invokeOSACreateAppleEventUPP(_ theAEEventClass: UInt32, _ theAEEventID: UInt32, _ target: UnsafeRawPointer?, _ returnID: Int16,
                                         _ transactionID: Int, _ result: UnsafeMutableRawPointer?, _ refCon: Int,
                                         _ userUPP: UnsafeMutableRawPointer?) -> Int16 {
    userUPP.map { unsafeBitCast($0, to: CreateAppleEvent.self)(theAEEventClass, theAEEventID, target, returnID, transactionID, result, refCon) }
        ?? parameterError
}

/// InvokeOSASendUPP: calls the procedure and gives its result; paramErr with none.
@c(InvokeOSASendUPP)
public func invokeOSASendUPP(_ theAppleEvent: UnsafeRawPointer?, _ reply: UnsafeMutableRawPointer?, _ sendMode: Int32, _ sendPriority: Int16,
                             _ timeOutInTicks: Int, _ idleProc: UnsafeMutableRawPointer?, _ filterProc: UnsafeMutableRawPointer?,
                             _ refCon: Int, _ userUPP: UnsafeMutableRawPointer?) -> Int16 {
    userUPP.map { unsafeBitCast($0, to: Send.self)(theAppleEvent, reply, sendMode, sendPriority, timeOutInTicks, idleProc, filterProc, refCon) }
        ?? parameterError
}
#endif
