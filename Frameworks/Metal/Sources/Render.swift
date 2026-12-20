import Foundation
import CTKP

@objcMembers final class Slots: NSObject {
    private let elements: [NSObject]
    init(_ count: Int, _ create: () -> NSObject) {
        elements = (0..<count).map { _ in create() }
    }
    @objc(objectAtIndexedSubscript:)
    func item(_ index: Int) -> NSObject? { elements.indices.contains(index) ? elements[index] : nil }
}

@objcMembers final class Attribute: NSObject {
    var format: UInt = 0
    var offset: UInt = 0
    var bufferIndex: UInt = 0
}

@objcMembers final class Layout: NSObject {
    var stride: UInt = 0
    var stepFunction: UInt = 1
    var stepRate: UInt = 1
}

/// Describes the vertex inputs and the stride of each input stream.
@objc(MTLVertexDescriptor) @objcMembers public final class MTLVertexDescriptor: NSObject {
    let attributes = Slots(31) { Attribute() }
    let layouts = Slots(31) { Layout() }
}

@objcMembers final class ColorFormat: NSObject {
    var pixelFormat: UInt = 0
}

/// Records the functions, vertex inputs and attachment formats for a pipeline.
@objc(MTLRenderPipelineDescriptor) @objcMembers public final class MTLRenderPipelineDescriptor: NSObject {
    var label: String?
    var vertexFunction: Resource?
    var fragmentFunction: Resource?
    var vertexDescriptor: MTLVertexDescriptor?
    var depthAttachmentPixelFormat: UInt = 0
    var stencilAttachmentPixelFormat: UInt = 0
    var rasterSampleCount: UInt = 1
    let colorAttachments = Slots(8) { ColorFormat() }

    func descriptor() -> TKPMetal_render_pipeline_descriptor {
        var d = TKPMetal_render_pipeline_descriptor()
        d.vertex_function = vertexFunction?.raw
        d.fragment_function = fragmentFunction?.raw
        d.depth_attachment_pixel_format = UInt32(clamping: depthAttachmentPixelFormat)
        d.stencil_attachment_pixel_format = UInt32(clamping: stencilAttachmentPixelFormat)
        d.raster_sample_count = UInt32(clamping: rasterSampleCount)
        d.rasterization_enabled = true
        withUnsafeMutableBytes(of: &d.color_attachments) { bytes in
            let colors = bytes.bindMemory(to: TKPMetal_color_attachment.self)
            for i in colors.indices {
                let color = colorAttachments.item(i) as! ColorFormat
                colors[i].pixel_format = UInt32(clamping: color.pixelFormat)
                colors[i].write_mask = 15
                colors[i].source_rgb_blend_factor = 1
                colors[i].source_alpha_blend_factor = 1
            }
        }
        if let vertexDescriptor {
            d.has_vertex_descriptor = true
            withUnsafeMutableBytes(of: &d.attributes) { bytes in
                let attributes = bytes.bindMemory(to: TKPMetal_vertex_attribute.self)
                for i in attributes.indices {
                    let a = vertexDescriptor.attributes.item(i) as! Attribute
                    attributes[i] = .init(format: UInt32(clamping: a.format), offset: UInt32(clamping: a.offset),
                                          buffer_index: UInt32(clamping: a.bufferIndex))
                }
            }
            withUnsafeMutableBytes(of: &d.layouts) { bytes in
                let layouts = bytes.bindMemory(to: TKPMetal_vertex_layout.self)
                for i in layouts.indices {
                    let l = vertexDescriptor.layouts.item(i) as! Layout
                    layouts[i] = .init(stride: UInt32(clamping: l.stride), step_function: UInt32(clamping: l.stepFunction),
                                       step_rate: UInt32(clamping: l.stepRate))
                }
            }
        }
        return d
    }
}

/// Controls depth testing and writes.
@objc(MTLDepthStencilDescriptor) @objcMembers public final class MTLDepthStencilDescriptor: NSObject {
    var depthCompareFunction: UInt = 7
    var depthWriteEnabled = false
}

/// Specifies texture storage and dimensions.
@objc(MTLTextureDescriptor) @objcMembers public final class MTLTextureDescriptor: NSObject {
    var textureType: UInt = 2
    var pixelFormat: UInt = 70
    var width: UInt = 1
    var height: UInt = 1
    var depth: UInt = 1
    var mipmapLevelCount: UInt = 1
    var sampleCount: UInt = 1
    var arrayLength: UInt = 1
    var usage: UInt = 0
    var resourceOptions: UInt = 0
    var storageMode: UInt {
        get { (resourceOptions >> 4) & 15 }
        set { resourceOptions = (resourceOptions & ~240) | ((newValue & 15) << 4) }
    }
    @objc(texture2DDescriptorWithPixelFormat:width:height:mipmapped:)
    static func texture2D(_ format: UInt, width: UInt, height: UInt, mipmapped: Bool) -> MTLTextureDescriptor {
        let d = MTLTextureDescriptor()
        d.pixelFormat = format
        d.width = width
        d.height = height
        if mipmapped { d.mipmapLevelCount = UInt(UInt.bitWidth - max(width, height).leadingZeroBitCount) }
        return d
    }
}

final class Texture: Resource {
    var info = TKPMetal_texture_descriptor()
    var width: UInt { UInt(info.width) }
    var height: UInt { UInt(info.height) }
    var pixelFormat: UInt { UInt(info.pixel_format) }
    var mipmapLevelCount: UInt { UInt(info.mipmap_level_count) }
    var storageMode: UInt { UInt(info.resource_options >> 4) & 15 }
    var usage: UInt { UInt(info.usage) }

    private func span(_ region: TKPMetalRegion, _ row: UInt, _ level: UInt) -> Int? {
        guard level < mipmapLevelCount, region.size.depth == 1, region.origin.z == 0,
              region.size.height > 0, row > 0, row <= UInt64(Int.max) / region.size.height else { return nil }
        return Int(region.size.height * UInt64(row))
    }
    @objc(getBytes:bytesPerRow:fromRegion:mipmapLevel:)
    func read(_ data: Handle, row: UInt, region: TKPMetalRegion, level: UInt) {
        guard let length = span(region, row, level) else { return }
        _ = device.call {
            device.ops.texture_get_bytes?(raw, data, length, UInt64(row), 0, region, UInt64(level), 0, $0)
        }
    }
    @objc(replaceRegion:mipmapLevel:withBytes:bytesPerRow:)
    func replace(_ region: TKPMetalRegion, level: UInt, data: UnsafeRawPointer, row: UInt) {
        guard let length = span(region, row, level) else { return }
        _ = device.call {
            device.ops.texture_replace_region?(raw, region, UInt64(level), 0, data, length, UInt64(row), 0, $0)
        }
    }
}

@objcMembers final class Attachment: NSObject {
    var texture: Texture?
    var loadAction: UInt = 0
    var storeAction: UInt = 0
    var clearDepth = 1.0
    var clearColor = TKPMetalClearColor()
    func descriptor(depth: Bool = false) -> TKPMetal_pass_attachment {
        var d = TKPMetal_pass_attachment()
        d.texture = texture?.raw
        d.load_action = UInt64(loadAction)
        d.store_action = UInt64(storeAction)
        d.clear = depth ? (clearDepth, 0, 0, 0) : (clearColor.red, clearColor.green, clearColor.blue, clearColor.alpha)
        return d
    }
}

/// Holds the color and depth targets for a render pass.
@objc(MTLRenderPassDescriptor) @objcMembers public final class MTLRenderPassDescriptor: NSObject {
    let colorAttachments = Slots(8) { Attachment() }
    let depthAttachment = Attachment()
    @objc(renderPassDescriptor)
    static func make() -> MTLRenderPassDescriptor { MTLRenderPassDescriptor() }
}

extension Device {
    @objc(newRenderPipelineStateWithDescriptor:error:)
    func pipeline(_ descriptor: MTLRenderPipelineDescriptor, error: AutoreleasingUnsafeMutablePointer<NSError?>?) -> Resource? {
        var d = descriptor.descriptor()
        var message: UnsafeMutablePointer<CChar>?
        defer { if let message { ops.string_free(message) } }
        guard descriptor.vertexFunction?.device === self,
              descriptor.fragmentFunction == nil || descriptor.fragmentFunction?.device === self,
              let release = ops.render_pipeline_release,
              let result = ops.device_new_render_pipeline_state?(raw, &d, &message) else {
            error?.pointee = NSError(domain: "MTLRenderPipelineErrorDomain", code: 1,
                userInfo: [NSLocalizedDescriptionKey: message.map { String(cString: $0) } ?? "Invalid or unsupported pipeline"])
            return nil
        }
        return Resource(self, result, release)
    }
    @objc(newTextureWithDescriptor:)
    func texture(_ descriptor: MTLTextureDescriptor) -> Texture? {
        var d = TKPMetal_texture_descriptor(texture_type: UInt32(clamping: descriptor.textureType),
            pixel_format: UInt32(clamping: descriptor.pixelFormat), width: UInt64(descriptor.width),
            height: UInt64(descriptor.height), depth: UInt64(descriptor.depth),
            mipmap_level_count: UInt64(descriptor.mipmapLevelCount), sample_count: UInt64(descriptor.sampleCount),
            array_length: UInt64(descriptor.arrayLength), usage: UInt64(descriptor.usage),
            resource_options: UInt64(descriptor.resourceOptions))
        guard let release = ops.texture_release,
              let result = call({ ops.device_new_texture?(raw, &d, $0) }) else { return nil }
        let texture = Texture(self, result, release)
        texture.info = d
        return texture
    }
    @objc(newDepthStencilStateWithDescriptor:)
    func depth(_ descriptor: MTLDepthStencilDescriptor) -> Resource? {
        var d = TKPMetal_depth_stencil_descriptor()
        d.depth_compare_function = UInt32(clamping: descriptor.depthCompareFunction)
        d.depth_write_enabled = descriptor.depthWriteEnabled
        guard let release = ops.depth_stencil_state_release,
              let result = call({ ops.device_new_depth_stencil_state?(raw, &d, $0) }) else { return nil }
        return Resource(self, result, release)
    }
}

extension Command {
    @objc(renderCommandEncoderWithDescriptor:)
    func render(_ descriptor: MTLRenderPassDescriptor) -> Render? {
        var d = TKPMetal_render_pass_descriptor()
        d.default_raster_sample_count = 1
        d.render_target_array_length = 1
        d.depth_attachment = descriptor.depthAttachment.descriptor(depth: true)
        let valid = withUnsafeMutableBytes(of: &d.color_attachments) { bytes in
            let colors = bytes.bindMemory(to: TKPMetal_pass_attachment.self)
            for i in colors.indices {
                let color = descriptor.colorAttachments.item(i) as! Attachment
                if let texture = color.texture, texture.device !== device { return false }
                colors[i] = color.descriptor()
            }
            return true
        }
        guard valid, descriptor.depthAttachment.texture == nil || descriptor.depthAttachment.texture?.device === device,
              let release = device.ops.render_encoder_release,
              let result = device.call({ device.ops.command_buffer_render_command_encoder?(raw, &d, $0) })
        else { fail("Render pass unavailable"); return nil }
        return Render(self, result, release)
    }
}

final class Render: Encoder {
    func setRenderPipelineState(_ state: Resource) {
        encode([state]) { device.ops.render_encoder_set_render_pipeline_state?($0, state.raw, $1) }
    }
    func setDepthStencilState(_ state: Resource?) {
        encode([state]) { device.ops.render_encoder_set_depth_stencil_state?($0, state?.raw, $1) }
    }
    func setCullMode(_ mode: UInt) {
        encode { device.ops.render_encoder_set_cull_mode?($0, UInt32(clamping: mode), $1) }
    }
    @objc(setVertexBytes:length:atIndex:)
    func vertexBytes(_ bytes: UnsafeRawPointer, length: Int, index: UInt) {
        encode { device.ops.render_encoder_set_vertex_bytes?($0, bytes, length, UInt32(clamping: index), $1) }
    }
    @objc(setVertexBuffer:offset:atIndex:)
    func vertexBuffer(_ buffer: Buffer?, offset: UInt, index: UInt) {
        encode([buffer]) { device.ops.render_encoder_set_vertex_buffer?($0, buffer?.raw, UInt64(offset), UInt32(clamping: index), $1) }
    }
    @objc(setFragmentBuffer:offset:atIndex:)
    func fragmentBuffer(_ buffer: Buffer?, offset: UInt, index: UInt) {
        encode([buffer]) { device.ops.render_encoder_set_fragment_buffer?($0, buffer?.raw, UInt64(offset), UInt32(clamping: index), $1) }
    }
    @objc(setFragmentTexture:atIndex:)
    func fragmentTexture(_ texture: Texture?, index: UInt) {
        encode([texture]) { device.ops.render_encoder_set_fragment_texture?($0, texture?.raw, UInt32(clamping: index), $1) }
    }
    @objc(drawPrimitives:vertexStart:vertexCount:)
    func draw(_ type: UInt, start: UInt, count: UInt) {
        encode { device.ops.render_encoder_draw_primitives?($0, UInt64(type), UInt32(clamping: start), UInt32(clamping: count), 1, 0, $1) }
    }
    @objc(drawIndexedPrimitives:indexCount:indexType:indexBuffer:indexBufferOffset:)
    func drawIndexed(_ type: UInt, count: UInt, indexType: UInt, buffer: Buffer, offset: UInt) {
        encode([buffer]) {
            device.ops.render_encoder_draw_indexed_primitives?($0, UInt64(type), UInt32(clamping: count),
                UInt32(clamping: indexType), buffer.raw, UInt64(offset), 1, 0, 0, $1)
        }
    }
    func endEncoding() {
        guard let end = device.ops.render_encoder_end else { command.fail("Missing render end"); return }
        encode { end($0, $1) }
        raw = nil
    }
}
