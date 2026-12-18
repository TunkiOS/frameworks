import Foundation

@available(macOS 26.0, iOS 26.0, tvOS 26.0, visionOS 26.0, *)
extension MTL4RenderCommandEncoder {
    /// Sets the viewports, one per entry.
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, visionOS 26.0, *)
    public func setViewports(_ viewports: [MTLViewport]) {
        __setViewports(viewports, count: viewports.count)
    }

    /// Sets the scissor rectangles, one per entry.
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, visionOS 26.0, *)
    public func setScissorRects(_ scissorRects: [MTLScissorRect]) {
        __setScissorRects(scissorRects, count: scissorRects.count)
    }

    /// Sets how many amplified views are rendered, with optional per-view mappings.
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, visionOS 26.0, *)
    public func setVertexAmplificationCount(_ count: Int) {
        __setVertexAmplificationCount(count, viewMappings: nil)
    }

    /// Sets how many amplified views are rendered, with optional per-view mappings.
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, visionOS 26.0, *)
    public func setVertexAmplificationCount(_ viewMappings: [MTLVertexAmplificationViewMapping]) {
        __setVertexAmplificationCount(viewMappings.count, viewMappings: viewMappings)
    }

    /// Restricts depth testing to the given range of stored depth values.
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, visionOS 26.0, *)
    public func setDepthTestBounds(_ bounds: ClosedRange<Float>) {
        __setDepthTestMinBound(bounds.lowerBound, maxBound: bounds.upperBound)
    }

    /// Runs a span of commands recorded in an indirect command buffer.
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, visionOS 26.0, *)
    public func executeCommands(buffer: MTLIndirectCommandBuffer, range: Range<Int>) {
        __executeCommands(in: buffer, with: NSRange(range))
    }
}

@available(macOS 26.0, iOS 26.0, tvOS 26.0, visionOS 26.0, *)
extension MTL4ComputeCommandEncoder {
    /// Runs a span of commands recorded in an indirect command buffer.
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, visionOS 26.0, *)
    public func executeCommands(buffer: MTLIndirectCommandBuffer, range: Range<Int>) {
        __executeCommands(in: buffer, with: NSRange(range))
    }

    /// Copies data between a texture and a buffer.
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, visionOS 26.0, *)
    public func copy(sourceTexture: MTLTexture, sourceSlice: Int, sourceLevel: Int, sourceOrigin: MTLOrigin, sourceSize: MTLSize,
                     destinationBuffer: MTLBuffer, destinationOffset: Int, destinationBytesPerRow: Int, destinationBytesPerImage: Int,
                     options: MTLBlitOption = []) {
        __copy(from: sourceTexture, sourceSlice: sourceSlice, sourceLevel: sourceLevel, sourceOrigin: sourceOrigin, sourceSize: sourceSize,
               to: destinationBuffer, destinationOffset: destinationOffset, destinationBytesPerRow: destinationBytesPerRow,
               destinationBytesPerImage: destinationBytesPerImage, options: options)
    }

    /// Copies data between a texture and a buffer.
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, visionOS 26.0, *)
    public func copy(sourceBuffer: MTLBuffer, sourceOffset: Int, sourceBytesPerRow: Int, sourceBytesPerImage: Int, sourceSize: MTLSize,
                     destinationTexture: MTLTexture, destinationSlice: Int, destinationLevel: Int, destinationOrigin: MTLOrigin,
                     options: MTLBlitOption = []) {
        __copy(from: sourceBuffer, sourceOffset: sourceOffset, sourceBytesPerRow: sourceBytesPerRow, sourceBytesPerImage: sourceBytesPerImage,
               sourceSize: sourceSize, to: destinationTexture, destinationSlice: destinationSlice, destinationLevel: destinationLevel,
               destinationOrigin: destinationOrigin, options: options)
    }

    /// Fills a span of a buffer with one byte value.
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, visionOS 26.0, *)
    public func fill(buffer: MTLBuffer, range: Range<Int>, value: UInt8) {
        __fill(buffer, range: NSRange(range), value: value)
    }

    /// Copies a span of commands from one indirect command buffer into another.
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, visionOS 26.0, *)
    public func copyCommands(sourceBuffer: MTLIndirectCommandBuffer, sourceRange: Range<Int>,
                             destinationBuffer: MTLIndirectCommandBuffer, destinationIndex: Int) {
        __copy(sourceBuffer, sourceRange: NSRange(sourceRange), destination: destinationBuffer, destinationIndex: destinationIndex)
    }

    /// Resets a span of commands in an indirect command buffer.
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, visionOS 26.0, *)
    public func resetCommands(buffer: MTLIndirectCommandBuffer, range: Range<Int>) {
        __resetCommands(in: buffer, with: NSRange(range))
    }

    /// Optimizes a span of commands in an indirect command buffer.
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, visionOS 26.0, *)
    public func optimizeCommands(buffer: MTLIndirectCommandBuffer, range: Range<Int>) {
        __optimizeIndirectCommandBuffer(buffer, with: NSRange(range))
    }
}

@available(macOS 26.0, iOS 26.0, tvOS 26.0, visionOS 26.0, *)
extension MTL4CommandQueue {
    /// Submits command buffers to the queue for execution.
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, visionOS 26.0, *)
    public func commit(_ commandBuffers: [MTL4CommandBuffer], options: MTL4CommitOptions? = nil) {
        if let options {
            __commit(commandBuffers, count: commandBuffers.count, options: options)
        } else {
            __commit(commandBuffers, count: commandBuffers.count)
        }
    }

    /// Adds residency sets to the queue.
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, visionOS 26.0, *)
    public func addResidencySets(_ residencySets: [MTLResidencySet]) {
        __add(residencySets, count: residencySets.count)
    }

    /// Removes residency sets from the queue.
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, visionOS 26.0, *)
    public func removeResidencySets(_ residencySets: [MTLResidencySet]) {
        __remove(residencySets, count: residencySets.count)
    }

    /// Applies sparse mapping updates to a texture or buffer.
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, visionOS 26.0, *)
    public func updateMappings(texture: MTLTexture, heap: MTLHeap?, operations: [MTL4UpdateSparseTextureMappingOperation]) {
        __updateTextureMappings(texture, heap: heap, operations: operations, count: operations.count)
    }

    /// Applies sparse mapping updates to a texture or buffer.
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, visionOS 26.0, *)
    public func updateMappings(buffer: MTLBuffer, heap: MTLHeap?, operations: [MTL4UpdateSparseBufferMappingOperation]) {
        __updateBufferMappings(buffer, heap: heap, operations: operations, count: operations.count)
    }

    /// Copies sparse mappings between two textures or buffers.
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, visionOS 26.0, *)
    public func copyMappings(sourceTexture: MTLTexture, destinationTexture: MTLTexture, operations: [MTL4CopySparseTextureMappingOperation]) {
        __copyTextureMappings(from: sourceTexture, to: destinationTexture, operations: operations, count: operations.count)
    }

    /// Copies sparse mappings between two textures or buffers.
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, visionOS 26.0, *)
    public func copyMappings(sourceBuffer: MTLBuffer, destinationBuffer: MTLBuffer, operations: [MTL4CopySparseBufferMappingOperation]) {
        __copyBufferMappings(from: sourceBuffer, to: destinationBuffer, operations: operations, count: operations.count)
    }
}

@available(macOS 26.0, iOS 26.0, tvOS 26.0, visionOS 26.0, *)
extension MTL4CommandBuffer {
    /// Makes these residency sets resident for the command buffer.
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, visionOS 26.0, *)
    public func useResidencySets(_ residencySets: [MTLResidencySet]) {
        __use(residencySets, count: residencySets.count)
    }

    /// Resolves a span of a counter heap into a buffer range.
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, visionOS 26.0, *)
    public func resolveCounterHeap(_ counterHeap: MTL4CounterHeap, range: Range<Int>, buffer: MTL4BufferRange,
                                   fenceToWait: MTLFence? = nil, fenceToUpdate: MTLFence? = nil) {
        __resolve(counterHeap, with: NSRange(range), intoBuffer: buffer, wait: fenceToWait, update: fenceToUpdate)
    }
}

@available(macOS 26.0, iOS 26.0, tvOS 26.0, visionOS 26.0, *)
extension MTL4CommandEncoder {
    /// Inserts a barrier between the given stages.
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, visionOS 26.0, *)
    public func barrier(afterQueueStages: MTLStages, beforeStages: MTLStages, visibilityOptions: MTL4VisibilityOptions = [.device]) {
        __barrier(afterQueue: afterQueueStages, before: beforeStages, visibilityOptions: visibilityOptions)
    }

    /// Inserts a barrier between the given stages.
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, visionOS 26.0, *)
    public func barrier(afterStages: MTLStages, beforeQueueStages: MTLStages, visibilityOptions: MTL4VisibilityOptions = [.device]) {
        __barrier(after: afterStages, beforeQueue: beforeQueueStages, visibilityOptions: visibilityOptions)
    }

    /// Inserts a barrier between the given stages.
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, visionOS 26.0, *)
    public func barrier(afterEncoderStages: MTLStages, beforeEncoderStages: MTLStages, visibilityOptions: MTL4VisibilityOptions = [.device]) {
        __barrier(afterEncoderStages: afterEncoderStages, beforeEncoderStages: beforeEncoderStages, visibilityOptions: visibilityOptions)
    }
}

@available(macOS 26.0, iOS 26.0, tvOS 26.0, visionOS 26.0, *)
extension MTL4CounterHeap {
    /// Reads back a span of resolved counter data, or nil if unavailable.
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, visionOS 26.0, *)
    public func resolveCounterRange(_ range: Range<Int>) throws -> Data? {
        __resolveCounterRange(NSRange(range))
    }

    /// Discards the samples in a span of the counter heap.
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, visionOS 26.0, *)
    public func invalidateCounterRange(_ range: Range<Int>) {
        __invalidateCounterRange(NSRange(range))
    }
}

@available(macOS 26.0, iOS 26.0, tvOS 26.0, visionOS 26.0, *)
extension MTL4Archive {
    /// Compiles a compute pipeline state, synchronously (throwing) or asynchronously.
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, visionOS 26.0, *)
    public func makeComputePipelineState(descriptor: MTL4ComputePipelineDescriptor,
                                         dynamicLinkingDescriptor: MTL4PipelineStageDynamicLinkingDescriptor? = nil) throws -> MTLComputePipelineState {
        if let dynamicLinkingDescriptor {
            return try __newComputePipelineState(with: descriptor, dynamicLinkingDescriptor: dynamicLinkingDescriptor)
        }
        return try __newComputePipelineState(with: descriptor)
    }

    /// Builds a render pipeline state, synchronously (throwing) or asynchronously.
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, visionOS 26.0, *)
    public func makeRenderPipelineState(descriptor: MTL4PipelineDescriptor,
                                        dynamicLinkingDescriptor: MTL4RenderPipelineDynamicLinkingDescriptor? = nil) throws -> MTLRenderPipelineState {
        if let dynamicLinkingDescriptor {
            return try __newRenderPipelineState(with: descriptor, dynamicLinkingDescriptor: dynamicLinkingDescriptor)
        }
        return try __newRenderPipelineState(with: descriptor)
    }
}
