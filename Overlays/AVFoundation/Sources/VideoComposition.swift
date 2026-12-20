import Foundation
import CoreMedia
import CoreVideo
import CoreGraphics
import CoreImage
import QuartzCore

// Video compositions described by Swift values: AVVideoComposition and
// its instructions made from configurations (over the mutable classes,
// whose copies the initializers hand back), spatial video, Core Image
// filtering with async appliers, and the compositor request's tagged and
// read-only buffers.

/// Lets a convenience initializer hand back another object than the one
/// allocated: an initializer of a protocol extension may assign self.
protocol _AVReplacingInitializable {}

extension _AVReplacingInitializable {
    /// Self as the given object, which must be of Self's class.
    init(_replacing object: AnyObject) {
        self = object as! Self
    }
}

extension AVVideoComposition: _AVReplacingInitializable {}
extension AVVideoCompositionInstruction: _AVReplacingInitializable {}
extension AVVideoCompositionLayerInstruction: _AVReplacingInitializable {}
extension AVVideoCompositionCoreAnimationTool: _AVReplacingInitializable {}

// MARK: - Spatial video

@available(macOS 26.0, iOS 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
/// A value type for av spatial video configuration.
public struct AVSpatialVideoConfiguration: Sendable {
    /// The camera calibration data lens collection of `AVSpatialVideoConfiguration`.
    public var cameraCalibrationDataLensCollection: CMFormatDescription.Extensions.Value.CameraCalibrationDataLensCollection?
    /// The horizontal field of view of `AVSpatialVideoConfiguration`.
    public var horizontalFieldOfView: UInt32?
    /// The camera system baseline of `AVSpatialVideoConfiguration`.
    public var cameraSystemBaseline: UInt32?
    /// The disparity adjustment of `AVSpatialVideoConfiguration`.
    public var disparityAdjustment: Int32?

    /// Creates a `AVSpatialVideoConfiguration`.
    public init() {}

    /// Creates a `AVSpatialVideoConfiguration` from its format description.
    public init(formatDescription: CMFormatDescription) {
        self.init(__AVSpatialVideoConfiguration(formatDescription: formatDescription))
    }

    /// The values of the Objective-C configuration.
    init(_ object: __AVSpatialVideoConfiguration) {
        if let lenses = object.cameraCalibrationDataLensCollection {
            cameraCalibrationDataLensCollection = .init(rawValue: lenses as CFArray)
        }
        horizontalFieldOfView = object.horizontalFieldOfView?.uint32Value
        cameraSystemBaseline = object.cameraSystemBaseline?.uint32Value
        disparityAdjustment = object.disparityAdjustment?.int32Value
    }

    /// The configuration as Objective-C's.
    var object: __AVSpatialVideoConfiguration {
        let object = __AVSpatialVideoConfiguration()
        object.cameraCalibrationDataLensCollection = cameraCalibrationDataLensCollection.map { $0.rawValue as! [[String: Any]] }
        object.horizontalFieldOfView = horizontalFieldOfView.map { NSNumber(value: $0) }
        object.cameraSystemBaseline = cameraSystemBaseline.map { NSNumber(value: $0) }
        object.disparityAdjustment = disparityAdjustment.map { NSNumber(value: $0) }
        return object
    }
}

@available(macOS 26.0, iOS 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension AVSpatialVideoConfiguration {
    /// A configuration of no spatial values: the video isn't spatial.
    public static var nonSpatial: AVSpatialVideoConfiguration { AVSpatialVideoConfiguration() }
}

// MARK: - Compositions

@available(macOS 12.0, iOS 15.0, tvOS 15.0, visionOS 1, *)
@available(watchOS, unavailable)
extension AVVideoComposition {
    @objc(_sourceSampleDataTrackIDs)
    public dynamic var sourceSampleDataTrackIDs: [CMPersistentTrackID] {
        __sourceSampleDataTrackIDs.map { $0.int32Value }
    }

    @available(macOS 26.0, iOS 26.0, tvOS 26.0, visionOS 26.0, *)
    /// The output buffer description of `AVVideoComposition`.
    public var outputBufferDescription: [[CMTag]]? {
        __outputBufferDescription.map(tagArrays)
    }

    @available(macOS 26.0, iOS 26.0, tvOS 26.0, visionOS 26.0, *)
    /// The spatial video configurations of `AVVideoComposition`.
    public var spatialVideoConfigurations: [AVSpatialVideoConfiguration] {
        __spatialVideoConfigurations.map(AVSpatialVideoConfiguration.init)
    }
}

@available(macOS 12.0, iOS 15.0, tvOS 15.0, visionOS 1, *)
@available(watchOS, unavailable)
extension AVMutableVideoComposition {
    @objc(_sourceSampleDataTrackIDs)
    public override dynamic var sourceSampleDataTrackIDs: [CMPersistentTrackID] {
        @objc get { __sourceSampleDataTrackIDs.map { $0.int32Value } }
        @objc set { __sourceSampleDataTrackIDs = newValue.map { NSNumber(value: $0) } }
    }
}

@available(macOS 26.0, iOS 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
/// A value type for avci image filtering parameters.
public struct AVCIImageFilteringParameters {
    /// The source image of `AVCIImageFilteringParameters`.
    public let sourceImage: CIImage
    /// The composition time of `AVCIImageFilteringParameters`.
    public let compositionTime: CMTime
    /// The render size of `AVCIImageFilteringParameters`.
    public let renderSize: CGSize
}

@available(macOS 26.0, iOS 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
/// A value type for avci image filtering result.
public struct AVCIImageFilteringResult {
    /// The result image of `AVCIImageFilteringResult`.
    public let resultImage: CIImage
    /// The ci context of `AVCIImageFilteringResult`.
    public let ciContext: CIContext?

    /// Creates a `AVCIImageFilteringResult` from its result image, ci context.
    public init(resultImage: CIImage, ciContext: CIContext? = nil) {
        self.resultImage = resultImage
        self.ciContext = ciContext
    }
}

/// A value carried across a Sendable boundary that AVFoundation makes safe.
struct _AVUnsafeSendable<Value>: @unchecked Sendable {
    let value: Value
}

@available(macOS 26.0, iOS 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension AVVideoComposition {
    /// A composition filtering each frame of the asset's video with an async
    /// applier, each request answered when its task finishes.
    nonisolated(nonsending) public convenience init(applyingFiltersTo asset: AVAsset, applier: @escaping @Sendable (AVCIImageFilteringParameters) async throws -> AVCIImageFilteringResult) async throws {
        let composition: AVVideoComposition = try await withCheckedThrowingContinuation { continuation in
            AVVideoComposition.videoComposition(with: asset, applyingCIFiltersWithHandler: { request in
                let parameters = AVCIImageFilteringParameters(sourceImage: request.sourceImage, compositionTime: request.compositionTime, renderSize: request.renderSize)
                let sendable = _AVUnsafeSendable(value: request)
                Task {
                    do {
                        let result = try await applier(parameters)
                        sendable.value.finish(with: result.resultImage, context: result.ciContext)
                    } catch {
                        sendable.value.finish(with: error)
                    }
                }
            }, completionHandler: { composition, error in
                if let composition {
                    continuation.resume(returning: composition)
                } else {
                    continuation.resume(throwing: error ?? NSError(domain: AVFoundationErrorDomain, code: AVError.Code.unknown.rawValue))
                }
            })
        }
        self.init(_replacing: Self.isMutable ? composition.mutableCopy() as AnyObject : composition)
    }

    /// Whether this class is the mutable one, whose initializers hand back
    /// mutable copies.
    static var isMutable: Bool { self is AVMutableVideoComposition.Type }

    /// A value type for configuration.
    public struct Configuration: Sendable {
        private var animationToolValue: _AVUnsafeSendable<AVVideoCompositionCoreAnimationTool?>
        private var instructionsValue: _AVUnsafeSendable<[any AVVideoCompositionInstructionProtocol]>
        private var compositorValue: _AVUnsafeSendable<(any AVVideoCompositing.Type)?>

        /// The animation tool of `AVVideoComposition`.
        public var animationTool: AVVideoCompositionCoreAnimationTool? {
            get { animationToolValue.value }
            set { animationToolValue = _AVUnsafeSendable(value: newValue) }
        }

        /// The color primaries of `AVVideoComposition`.
        public var colorPrimaries: String?
        /// The color transfer function of `AVVideoComposition`.
        public var colorTransferFunction: String?
        /// The color y cb cr matrix of `AVVideoComposition`.
        public var colorYCbCrMatrix: String?

        /// The custom video compositor class of `AVVideoComposition`.
        public var customVideoCompositorClass: (any AVVideoCompositing.Type)? {
            get { compositorValue.value }
            set { compositorValue = _AVUnsafeSendable(value: newValue) }
        }

        /// The frame duration of `AVVideoComposition`.
        public var frameDuration: CMTime

        /// The instructions of `AVVideoComposition`.
        public var instructions: [any AVVideoCompositionInstructionProtocol] {
            get { instructionsValue.value }
            set { instructionsValue = _AVUnsafeSendable(value: newValue) }
        }

        /// The output buffer description of `AVVideoComposition`.
        public var outputBufferDescription: [[CMTag]]?
        /// The spatial video configurations of `AVVideoComposition`.
        public var spatialVideoConfigurations: [AVSpatialVideoConfiguration]
        /// The per frame hdr display metadata policy of `AVVideoComposition`.
        public var perFrameHDRDisplayMetadataPolicy: AVVideoComposition.PerFrameHDRDisplayMetadataPolicy
        /// The render scale of `AVVideoComposition`.
        public var renderScale: Float
        /// The render size of `AVVideoComposition`.
        public var renderSize: CGSize
        /// The source sample data track i ds of `AVVideoComposition`.
        public var sourceSampleDataTrackIDs: [CMPersistentTrackID]
        /// The source track id for frame timing of `AVVideoComposition`.
        public var sourceTrackIDForFrameTiming: CMPersistentTrackID

        /// The configuration of a composition of the asset's video tracks.
        nonisolated(nonsending) public init(for asset: AVAsset, prototypeInstruction: AVVideoCompositionInstruction? = nil) async throws {
            let composition: AVVideoComposition
            if let prototypeInstruction {
                composition = try await AVMutableVideoComposition.videoComposition(withPropertiesOf: asset, prototypeInstruction: prototypeInstruction)
            } else {
                composition = try await AVMutableVideoComposition.videoComposition(withPropertiesOf: asset)
            }
            self.init(composition)
        }

        /// Creates a `AVVideoComposition` from its animation tool, color primaries, color transfer function, color y cb cr matrix, custom video compositor class, frame duration, instructions, output buffer description, per frame hdr display metadata policy, render scale, render size, source sample data track i ds, source track id for frame timing, spatial video configurations.
        public init(animationTool: AVVideoCompositionCoreAnimationTool? = nil, colorPrimaries: String? = nil, colorTransferFunction: String? = nil, colorYCbCrMatrix: String? = nil, customVideoCompositorClass: (any AVVideoCompositing.Type)? = nil, frameDuration: CMTime = CMTime.zero, instructions: [any AVVideoCompositionInstructionProtocol] = [any AVVideoCompositionInstructionProtocol](), outputBufferDescription: [[CMTag]]? = nil, perFrameHDRDisplayMetadataPolicy: AVVideoComposition.PerFrameHDRDisplayMetadataPolicy = .propagate, renderScale: Float = 1.0, renderSize: CGSize = .zero, sourceSampleDataTrackIDs: [CMPersistentTrackID] = [CMPersistentTrackID](), sourceTrackIDForFrameTiming: Int32 = CMPersistentTrackID.zero, spatialVideoConfigurations: [AVSpatialVideoConfiguration] = []) {
            animationToolValue = _AVUnsafeSendable(value: animationTool)
            instructionsValue = _AVUnsafeSendable(value: instructions)
            compositorValue = _AVUnsafeSendable(value: customVideoCompositorClass)
            self.colorPrimaries = colorPrimaries
            self.colorTransferFunction = colorTransferFunction
            self.colorYCbCrMatrix = colorYCbCrMatrix
            self.frameDuration = frameDuration
            self.outputBufferDescription = outputBufferDescription
            self.perFrameHDRDisplayMetadataPolicy = perFrameHDRDisplayMetadataPolicy
            self.renderScale = renderScale
            self.renderSize = renderSize
            self.sourceSampleDataTrackIDs = sourceSampleDataTrackIDs
            self.sourceTrackIDForFrameTiming = sourceTrackIDForFrameTiming
            self.spatialVideoConfigurations = spatialVideoConfigurations
        }

        /// The configuration of an existing composition.
        init(_ composition: AVVideoComposition) {
            self.init(animationTool: composition.animationTool, colorPrimaries: composition.colorPrimaries, colorTransferFunction: composition.colorTransferFunction, colorYCbCrMatrix: composition.colorYCbCrMatrix, customVideoCompositorClass: composition.customVideoCompositorClass, frameDuration: composition.frameDuration, instructions: composition.instructions, outputBufferDescription: composition.outputBufferDescription, perFrameHDRDisplayMetadataPolicy: composition.perFrameHDRDisplayMetadataPolicy, renderScale: composition.renderScale, renderSize: composition.renderSize, sourceSampleDataTrackIDs: composition.sourceSampleDataTrackIDs, sourceTrackIDForFrameTiming: composition.sourceTrackIDForFrameTiming, spatialVideoConfigurations: composition.spatialVideoConfigurations)
        }

        /// A mutable composition of the configuration.
        func makeComposition() -> AVMutableVideoComposition {
            let composition = AVMutableVideoComposition()
            composition.animationTool = animationTool
            composition.colorPrimaries = colorPrimaries
            composition.colorTransferFunction = colorTransferFunction
            composition.colorYCbCrMatrix = colorYCbCrMatrix
            composition.customVideoCompositorClass = customVideoCompositorClass
            composition.frameDuration = frameDuration
            composition.instructions = instructions
            composition.__outputBufferDescription = outputBufferDescription.map(tagCollections)
            composition.perFrameHDRDisplayMetadataPolicy = perFrameHDRDisplayMetadataPolicy
            composition.renderScale = renderScale
            composition.renderSize = renderSize
            composition.sourceSampleDataTrackIDs = sourceSampleDataTrackIDs
            composition.sourceTrackIDForFrameTiming = sourceTrackIDForFrameTiming
            if !spatialVideoConfigurations.isEmpty {
                composition.setValue(spatialVideoConfigurations.map { $0.object }, forKey: "spatialVideoConfigurations")
            }
            return composition
        }
    }

    /// Creates a `AVVideoComposition` from its configuration.
    public convenience init(configuration: AVVideoComposition.Configuration) {
        let composition = configuration.makeComposition()
        self.init(_replacing: Self.isMutable ? composition : composition.copy() as AnyObject)
    }
}

// MARK: - Instructions

@available(macOS 26.0, iOS 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension AVVideoCompositionInstruction {
    /// A value type for configuration.
    public struct Configuration: Sendable {
        private var background: _AVUnsafeSendable<CGColor?>
        private var layers: _AVUnsafeSendable<[AVVideoCompositionLayerInstruction]>

        /// The background color of `AVVideoCompositionInstruction`.
        public var backgroundColor: CGColor? {
            get { background.value }
            set { background = _AVUnsafeSendable(value: newValue) }
        }

        /// The enable post processing of `AVVideoCompositionInstruction`.
        public var enablePostProcessing: Bool

        /// The layer instructions of `AVVideoCompositionInstruction`.
        public var layerInstructions: [AVVideoCompositionLayerInstruction] {
            get { layers.value }
            set { layers = _AVUnsafeSendable(value: newValue) }
        }

        /// The required source sample data track i ds of `AVVideoCompositionInstruction`.
        public var requiredSourceSampleDataTrackIDs: [CMPersistentTrackID]
        /// The time range of `AVVideoCompositionInstruction`.
        public var timeRange: CMTimeRange

        /// Creates a `AVVideoCompositionInstruction` from its background color, enable post processing, layer instructions, required source sample data track i ds, time range.
        public init(backgroundColor: CGColor? = nil, enablePostProcessing: Bool = true, layerInstructions: [AVVideoCompositionLayerInstruction] = [], requiredSourceSampleDataTrackIDs: [CMPersistentTrackID] = [], timeRange: CMTimeRange = .zero) {
            background = _AVUnsafeSendable(value: backgroundColor)
            layers = _AVUnsafeSendable(value: layerInstructions)
            self.enablePostProcessing = enablePostProcessing
            self.requiredSourceSampleDataTrackIDs = requiredSourceSampleDataTrackIDs
            self.timeRange = timeRange
        }
    }

    /// Creates a `AVVideoCompositionInstruction` from its configuration.
    public convenience init(configuration: AVVideoCompositionInstruction.Configuration) {
        let instruction = AVMutableVideoCompositionInstruction()
        instruction.backgroundColor = configuration.backgroundColor
        instruction.enablePostProcessing = configuration.enablePostProcessing
        instruction.layerInstructions = configuration.layerInstructions
        instruction.requiredSourceSampleDataTrackIDs = configuration.requiredSourceSampleDataTrackIDs.map { NSNumber(value: $0) }
        instruction.timeRange = configuration.timeRange
        self.init(_replacing: Self.self is AVMutableVideoCompositionInstruction.Type ? instruction : instruction.copy() as AnyObject)
    }
}

@available(macOS 26.0, iOS 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension AVVideoCompositionLayerInstruction {
    /// A value type for crop rectangle ramp.
    public struct CropRectangleRamp: Equatable, Sendable {
        /// The time range of `AVVideoCompositionLayerInstruction`.
        public var timeRange: CMTimeRange
        /// The start of `AVVideoCompositionLayerInstruction`.
        public var start: CGRect
        /// The end of `AVVideoCompositionLayerInstruction`.
        public var end: CGRect

        /// Creates a `AVVideoCompositionLayerInstruction` from its time range, start, end.
        public init(timeRange: CMTimeRange, start: CGRect, end: CGRect) {
            self.timeRange = timeRange
            self.start = start
            self.end = end
        }

        /// Performs  on `AVVideoCompositionLayerInstruction`.
        public static func == (a: CropRectangleRamp, b: CropRectangleRamp) -> Bool {
            a.timeRange == b.timeRange && a.start == b.start && a.end == b.end
        }
    }

    /// A value type for opacity ramp.
    public struct OpacityRamp: Equatable, Sendable {
        /// The time range of `AVVideoCompositionLayerInstruction`.
        public var timeRange: CMTimeRange
        /// The start of `AVVideoCompositionLayerInstruction`.
        public var start: Float
        /// The end of `AVVideoCompositionLayerInstruction`.
        public var end: Float

        /// Creates a `AVVideoCompositionLayerInstruction` from its time range, start, end.
        public init(timeRange: CMTimeRange, start: Float, end: Float) {
            self.timeRange = timeRange
            self.start = start
            self.end = end
        }

        /// Performs  on `AVVideoCompositionLayerInstruction`.
        public static func == (a: OpacityRamp, b: OpacityRamp) -> Bool {
            a.timeRange == b.timeRange && a.start == b.start && a.end == b.end
        }
    }

    /// A value type for transform ramp.
    public struct TransformRamp: Equatable, Sendable {
        /// The time range of `AVVideoCompositionLayerInstruction`.
        public var timeRange: CMTimeRange
        /// The start of `AVVideoCompositionLayerInstruction`.
        public var start: CGAffineTransform
        /// The end of `AVVideoCompositionLayerInstruction`.
        public var end: CGAffineTransform

        /// Creates a `AVVideoCompositionLayerInstruction` from its time range, start, end.
        public init(timeRange: CMTimeRange, start: CGAffineTransform, end: CGAffineTransform) {
            self.timeRange = timeRange
            self.start = start
            self.end = end
        }

        /// Performs  on `AVVideoCompositionLayerInstruction`.
        public static func == (a: TransformRamp, b: TransformRamp) -> Bool {
            a.timeRange == b.timeRange && a.start == b.start && a.end == b.end
        }
    }

    /// Performs crop rectangle ramp on `AVVideoCompositionLayerInstruction`.
    public func cropRectangleRamp(at time: CMTime) -> AVVideoCompositionLayerInstruction.CropRectangleRamp? {
        var start = CGRect.zero, end = CGRect.zero, range = CMTimeRange.invalid
        guard getCropRectangleRamp(for: time, startCropRectangle: &start, endCropRectangle: &end, timeRange: &range) else { return nil }
        return CropRectangleRamp(timeRange: range, start: start, end: end)
    }

    /// Performs opacity ramp on `AVVideoCompositionLayerInstruction`.
    public func opacityRamp(at time: CMTime) -> AVVideoCompositionLayerInstruction.OpacityRamp? {
        var start: Float = 0, end: Float = 0, range = CMTimeRange.invalid
        guard getOpacityRamp(for: time, startOpacity: &start, endOpacity: &end, timeRange: &range) else { return nil }
        return OpacityRamp(timeRange: range, start: start, end: end)
    }

    /// Performs transform ramp on `AVVideoCompositionLayerInstruction`.
    public func transformRamp(at time: CMTime) -> AVVideoCompositionLayerInstruction.TransformRamp? {
        var start = CGAffineTransform.identity, end = CGAffineTransform.identity, range = CMTimeRange.invalid
        guard getTransformRamp(for: time, start: &start, end: &end, timeRange: &range) else { return nil }
        return TransformRamp(timeRange: range, start: start, end: end)
    }

    /// A layer instruction's track and its ramps, set at a time (a ramp
    /// from a value to itself, held until the next) or over a range.
    public struct Configuration: Sendable {
        /// The track id of `AVVideoCompositionLayerInstruction`.
        public var trackID: CMPersistentTrackID {
            get { track }
            set { track = newValue }
        }

        private var track: CMPersistentTrackID
        private var opacityRamps: [OpacityRamp] = []
        private var transformRamps: [TransformRamp] = []
        private var cropRamps: [CropRectangleRamp] = []

        /// Creates a `AVVideoCompositionLayerInstruction` from its track id.
        public init(trackID: CMPersistentTrackID = .zero) {
            track = trackID
        }

        /// Creates a `AVVideoCompositionLayerInstruction` from its asset track.
        public init(assetTrack: AVAssetTrack) {
            track = assetTrack.trackID
        }

        /// The ramp in effect at a time: the last that starts at or before it.
        private static func ramp<Ramp>(_ ramps: [Ramp], at time: CMTime, range: (Ramp) -> CMTimeRange) -> Ramp? {
            ramps.filter { range($0).start <= time }.max { range($0).start < range($1).start }
        }

        /// Performs crop rectangle ramp on `AVVideoCompositionLayerInstruction`.
        public func cropRectangleRamp(at time: CMTime) -> AVVideoCompositionLayerInstruction.CropRectangleRamp? {
            Self.ramp(cropRamps, at: time) { $0.timeRange }
        }

        /// Performs opacity ramp on `AVVideoCompositionLayerInstruction`.
        public func opacityRamp(at time: CMTime) -> AVVideoCompositionLayerInstruction.OpacityRamp? {
            Self.ramp(opacityRamps, at: time) { $0.timeRange }
        }

        /// Performs transform ramp on `AVVideoCompositionLayerInstruction`.
        public func transformRamp(at time: CMTime) -> AVVideoCompositionLayerInstruction.TransformRamp? {
            Self.ramp(transformRamps, at: time) { $0.timeRange }
        }

        /// A value set at a time: held from it on.
        private static func held(at time: CMTime) -> CMTimeRange {
            CMTimeRange(start: time, duration: .positiveInfinity)
        }

        /// Performs set opacity on `AVVideoCompositionLayerInstruction`.
        public mutating func setOpacity(_ opacity: Float, at time: CMTime) {
            opacityRamps.append(OpacityRamp(timeRange: Self.held(at: time), start: opacity, end: opacity))
        }

        /// Performs add opacity ramp on `AVVideoCompositionLayerInstruction`.
        public mutating func addOpacityRamp(_ ramp: AVVideoCompositionLayerInstruction.OpacityRamp) {
            opacityRamps.append(ramp)
        }

        /// Performs set transform on `AVVideoCompositionLayerInstruction`.
        public mutating func setTransform(_ transform: CGAffineTransform, at time: CMTime) {
            transformRamps.append(TransformRamp(timeRange: Self.held(at: time), start: transform, end: transform))
        }

        /// Performs add transform ramp on `AVVideoCompositionLayerInstruction`.
        public mutating func addTransformRamp(_ ramp: AVVideoCompositionLayerInstruction.TransformRamp) {
            transformRamps.append(ramp)
        }

        /// Performs set crop rectangle on `AVVideoCompositionLayerInstruction`.
        public mutating func setCropRectangle(_ rect: CGRect, at time: CMTime) {
            cropRamps.append(CropRectangleRamp(timeRange: Self.held(at: time), start: rect, end: rect))
        }

        /// Performs add crop rectangle ramp on `AVVideoCompositionLayerInstruction`.
        public mutating func addCropRectangleRamp(_ ramp: AVVideoCompositionLayerInstruction.CropRectangleRamp) {
            cropRamps.append(ramp)
        }

        /// A mutable layer instruction of the configuration.
        func makeInstruction() -> AVMutableVideoCompositionLayerInstruction {
            let instruction = AVMutableVideoCompositionLayerInstruction()
            instruction.trackID = track
            for ramp in opacityRamps {
                if ramp.timeRange.duration.isPositiveInfinity {
                    instruction.setOpacity(ramp.start, at: ramp.timeRange.start)
                } else {
                    instruction.setOpacityRamp(fromStartOpacity: ramp.start, toEndOpacity: ramp.end, timeRange: ramp.timeRange)
                }
            }
            for ramp in transformRamps {
                if ramp.timeRange.duration.isPositiveInfinity {
                    instruction.setTransform(ramp.start, at: ramp.timeRange.start)
                } else {
                    instruction.setTransformRamp(fromStart: ramp.start, toEnd: ramp.end, timeRange: ramp.timeRange)
                }
            }
            for ramp in cropRamps {
                if ramp.timeRange.duration.isPositiveInfinity {
                    instruction.setCropRectangle(ramp.start, at: ramp.timeRange.start)
                } else {
                    instruction.setCropRectangleRamp(fromStartCropRectangle: ramp.start, toEndCropRectangle: ramp.end, timeRange: ramp.timeRange)
                }
            }
            return instruction
        }
    }

    /// Creates a `AVVideoCompositionLayerInstruction` from its configuration.
    public convenience init(configuration: AVVideoCompositionLayerInstruction.Configuration) {
        let instruction = configuration.makeInstruction()
        self.init(_replacing: Self.self is AVMutableVideoCompositionLayerInstruction.Type ? instruction : instruction.copy() as AnyObject)
    }
}

@available(macOS 26.0, iOS 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension AVVideoCompositionCoreAnimationTool {
    /// A value type for configuration.
    public struct Configuration {
        /// The layers of `AVVideoCompositionCoreAnimationTool`.
        public var layers: [CALayer]
        /// The containing layer of `AVVideoCompositionCoreAnimationTool`.
        public var containingLayer: CALayer

        /// Creates a `AVVideoCompositionCoreAnimationTool` from its post processing as video layers, containing layer.
        public init(postProcessingAsVideoLayers layers: [CALayer], containingLayer: CALayer) {
            self.layers = layers
            self.containingLayer = containingLayer
        }

        /// Creates a `AVVideoCompositionCoreAnimationTool` from its post processing as video layer, containing layer.
        public init(postProcessingAsVideoLayer layer: CALayer, containingLayer: CALayer) {
            self.init(postProcessingAsVideoLayers: [layer], containingLayer: containingLayer)
        }
    }

    /// Creates a `AVVideoCompositionCoreAnimationTool` from its configuration.
    public convenience init(configuration: sending AVVideoCompositionCoreAnimationTool.Configuration) {
        self.init(_replacing: AVVideoCompositionCoreAnimationTool(postProcessingAsVideoLayers: configuration.layers, in: configuration.containingLayer))
    }
}

// MARK: - Compositor requests

@available(macOS 12.0, iOS 15.0, tvOS 15.0, visionOS 1, *)
@available(watchOS, unavailable)
extension AVAsynchronousVideoCompositionRequest {
    /// The source sample data track i ds of `AVAsynchronousVideoCompositionRequest`.
    @nonobjc public var sourceSampleDataTrackIDs: [CMPersistentTrackID] {
        __sourceSampleDataTrackIDs.map { $0.int32Value }
    }
}

@available(macOS 26.0, iOS 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension AVAsynchronousVideoCompositionRequest {
    /// Performs source tagged dynamic buffers on `AVAsynchronousVideoCompositionRequest`.
    public func sourceTaggedDynamicBuffers(byTrackID trackID: CMPersistentTrackID) -> [CMTaggedDynamicBuffer]? {
        __sourceTaggedBufferGroup(byTrackID: trackID).map(taggedDynamicBuffers)
    }

    /// Performs source read only pixel buffer on `AVAsynchronousVideoCompositionRequest`.
    public func sourceReadOnlyPixelBuffer(byTrackID trackID: CMPersistentTrackID) -> CVReadOnlyPixelBuffer? {
        sourceFrame(byTrackID: trackID).map { CVReadOnlyPixelBuffer(unsafeBuffer: $0) }
    }

    /// Performs source ready sample buffer on `AVAsynchronousVideoCompositionRequest`.
    public func sourceReadySampleBuffer(byTrackID trackID: CMPersistentTrackID) -> CMReadySampleBuffer<CMSampleBuffer.DynamicContent>? {
        sourceSampleBuffer(byTrackID: trackID).map { CMReadySampleBuffer(unsafeBuffer: $0) }
    }

    /// Performs finish on `AVAsynchronousVideoCompositionRequest`.
    public func finish(withComposedPixelBuffer readOnlyPixelBuffer: CVReadOnlyPixelBuffer) {
        readOnlyPixelBuffer.withUnsafeBuffer { finish(withComposedVideoFrame: $0) }
    }

    /// Performs finish on `AVAsynchronousVideoCompositionRequest`.
    public func finish(withComposedTaggedBuffers taggedBuffers: [CMTaggedDynamicBuffer]) {
        if let group = taggedBufferGroup(taggedBuffers) {
            __finish(withComposedTaggedBufferGroup: group)
        } else {
            finish(with: NSError(domain: AVFoundationErrorDomain, code: AVError.Code.unknown.rawValue))
        }
    }

    /// Performs attach on `AVAsynchronousVideoCompositionRequest`.
    public func attach(_ spatialVideoConfiguration: AVSpatialVideoConfiguration, to pixelBuffer: inout CVMutablePixelBuffer) throws {
        let object = spatialVideoConfiguration.object
        pixelBuffer.withUnsafeBuffer { __attach(object, to: $0) }
    }
}

@available(macOS 26.0, iOS 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension AVVideoCompositionRenderContext {
    /// Performs make mutable pixel buffer on `AVVideoCompositionRenderContext`.
    public func makeMutablePixelBuffer() throws -> CVMutablePixelBuffer {
        guard let buffer = newPixelBuffer() else {
            throw NSError(domain: AVFoundationErrorDomain, code: AVError.Code.outOfMemory.rawValue)
        }
        return CVMutablePixelBuffer(unsafeBuffer: buffer)
    }
}

@available(macOS 14, iOS 17, visionOS 1, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
extension AVAssetWriterInputTaggedPixelBufferGroupAdaptor {
    /// Performs append tagged buffers on `AVAssetWriterInputTaggedPixelBufferGroupAdaptor`.
    public func appendTaggedBuffers(_ taggedBuffers: [CMTaggedBuffer], withPresentationTime: CMTime) -> Bool {
        guard let group = taggedBufferGroup(taggedBuffers) else { return false }
        return appendTaggedPixelBufferGroup(group, withPresentationTime: withPresentationTime)
    }
}
