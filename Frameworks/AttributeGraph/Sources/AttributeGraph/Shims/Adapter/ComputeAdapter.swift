//
//  ComputeAdapter.swift
//  AttributeGraph


public typealias AGCachedValueOptions = CachedValueOptions
public typealias AGInputOptions = InputOptions
public typealias AGValue = AGChangedValue
extension AnyAttribute {
    public typealias Flags = Subgraph.Flags
}

extension Subgraph {
    public typealias ChildFlags = AnyAttribute.Flags
}

extension Graph {
    public typealias TraceOptions = TraceFlags

    public static func startTracing(_ graph: Graph?, options: TraceOptions) {
        startTracing(graph, flags: options)
    }

    public func startProfiling() {
        Self.startProfiling(self)
    }

    public func stopProfiling() {
        Self.stopProfiling(self)
    }

    public func resetProfile() {
        // TODO: placeholder
    }

    @_transparent
    public static func anyInputsChanged(
        excluding excludedInputs: UnsafePointer<AnyAttribute>?,
        count: Int
    ) -> Bool {
        guard let excludedInputs else {
            var dummy = AnyAttribute(rawValue: 0)
            return __AGGraphAnyInputsChanged(&dummy, 0)
        }
        return __AGGraphAnyInputsChanged(excludedInputs, count)
    }
}

#if !canImport(Darwin)
extension Graph {
    public func print(includeValues: Bool) {}

    public func archiveJSON(name: String?) {}

    public static func archiveJSON(name: UnsafePointer<CChar>?) {}

    public func graphvizDescription(includeValues: Bool) -> String {
        ""
    }

    public static func printStack(maxFrames: Int) {}

    public static func stackDescription(maxFrames: Int) -> String {
        ""
    }
}
#endif

extension _AttributeBody {
    public typealias Flags = _AttributeType.Flags
}

extension CachedValueOptions {
    nonisolated(unsafe) public static var _1: CachedValueOptions = .unprefetched
}

public let attributeGraphVendor = AttributeGraphVendor.compute

