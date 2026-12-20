// MLStyleTransfer: its parameters, data sources and options, which work,
// and its training, prediction and export, which need Apple's private
// engine and throw MLCreateError.generic saying so (see README.md). Its
// instance members are never reached: no instance can be made.

import CoreGraphics
import CoreML
import Foundation
import Vision

/// A style transfer.
@available(macOS 11.0, iOS 15.0, *)
@available(tvOS, unavailable)
public struct MLStyleTransfer : Sendable {
    /// Creates an instance from the given values.
    public init(trainingData: MLStyleTransfer.DataSource, parameters: MLStyleTransfer.ModelParameters = .init()) throws {
        throw trainingUnavailable(Self.self)
    }
    /// Creates an instance from the given values.
    public init(checkpoint: MLCheckpoint) throws {
        throw trainingUnavailable(Self.self)
    }
    /// Train.
    public static func train(trainingData: MLStyleTransfer.DataSource, parameters: MLStyleTransfer.ModelParameters = .init(), sessionParameters: MLTrainingSessionParameters = .init()) throws -> MLJob<MLStyleTransfer> {
        throw trainingUnavailable(Self.self)
    }
    /// Make training session.
    public static func makeTrainingSession(trainingData: MLStyleTransfer.DataSource, parameters: MLStyleTransfer.ModelParameters = .init(), sessionParameters: MLTrainingSessionParameters = .init()) throws -> MLTrainingSession<MLStyleTransfer> {
        throw trainingUnavailable(Self.self)
    }
    /// Restore training session.
    public static func restoreTrainingSession(sessionParameters: MLTrainingSessionParameters) throws -> MLTrainingSession<MLStyleTransfer> {
        throw trainingUnavailable(Self.self)
    }
    /// Resume.
    public static func resume(_ session: MLTrainingSession<MLStyleTransfer>) throws -> MLJob<MLStyleTransfer> {
        throw trainingUnavailable(Self.self)
    }
    /// Stylize.
    public func stylize(image: CGImage) throws -> CGImage? {
        throw unavailable("Running \(Self.self)")
    }
    /// Write.
    public func write(to fileURL: URL, metadata: MLModelMetadata? = .init()) throws {
        throw unavailable("Exporting \(Self.self)")
    }
    /// Write.
    public func write(toFile path: String, metadata: MLModelMetadata? = .init()) throws {
        throw unavailable("Exporting \(Self.self)")
    }
    /// Download assets.
    @available(macOS 12.0, iOS 15.0, *)
    @available(tvOS, unavailable)
    public static func downloadAssets() throws {
        throw unavailable("Running \(Self.self)")
    }
}

@available(macOS 11.0, iOS 15.0, *)
@available(tvOS, unavailable)
extension MLStyleTransfer : CustomStringConvertible, CustomDebugStringConvertible, CustomPlaygroundDisplayConvertible {
    /// The description.
    public var description: String {
        get {
            "\(Self.self): not trained. \(trainingUnavailable(Self.self).failureReason ?? "")"
        }
    }
    /// The debug description.
    public var debugDescription: String {
        get {
            "\(Self.self): not trained. \(trainingUnavailable(Self.self).failureReason ?? "")"
        }
    }
    /// The playground description.
    public var playgroundDescription: Any {
        get {
            description
        }
    }
}

@available(macOS 11.0, iOS 15.0, *)
@available(tvOS, unavailable)
extension MLStyleTransfer {
    /// A defaults.
    public struct __Defaults : Sendable {
        /// The max iterations.
        public static var maxIterations: Int { 500 }
        /// The textel density.
        public static var textelDensity: Int { 256 }
        /// The style strength.
        public static var styleStrength: Int { 5 }
    }
}

extension MLStyleTransfer {
    /// A data source enumeration.
    @available(macOS 11.0, iOS 15.0, *)
    @available(tvOS, unavailable)
    public enum DataSource : Sendable {
        /// The images, content directory: url, processing option: vn image crop and scale option? = .center crop) case.
        case images(styleImage: URL, contentDirectory: URL, processingOption: VNImageCropAndScaleOption? = .centerCrop)
        /// Process images.
        public func processImages(textelDensity: Int, styleImageDestination: URL? = nil, contentImagesDestination: URL? = nil) throws -> (processedStyleImage: URL, processedContentImages: URL) {
            throw unavailable("Processing style transfer images")
        }
    }
}

extension MLStyleTransfer {
    /// A model parameters.
    @available(macOS 11.0, iOS 15.0, *)
    @available(tvOS, unavailable)
    public struct ModelParameters : Sendable {
        /// The algorithm.
        public var algorithm: MLStyleTransfer.ModelParameters.ModelAlgorithmType
        /// The validation.
        public var validation: MLStyleTransfer.ModelParameters.ValidationData
        /// The max iterations.
        public var maxIterations: Int
        /// The textel density.
        public var textelDensity: Int
        /// The style strength.
        public var styleStrength: Int
        /// Creates an instance from the given values.
        public init(algorithm: MLStyleTransfer.ModelParameters.ModelAlgorithmType = .cnn, validation: MLStyleTransfer.ModelParameters.ValidationData = .none, maxIterations: Int = MLStyleTransfer.__Defaults.maxIterations, textelDensity: Int = MLStyleTransfer.__Defaults.textelDensity, styleStrength: Int = MLStyleTransfer.__Defaults.styleStrength) {
            self.algorithm = algorithm
            self.validation = validation
            self.maxIterations = maxIterations
            self.textelDensity = textelDensity
            self.styleStrength = styleStrength
        }
        /// A model algorithm type enumeration.
        public enum ModelAlgorithmType : String, Sendable {
            /// The cnn case.
            case cnn
            /// The cnn lite case.
            case cnnLite
            /// An alias for the raw value type.
            @available(macOS 11.0, iOS 15.0, *)
            @available(tvOS, unavailable)
            public typealias RawValue = String
        }
    }
}

@available(macOS 11.0, iOS 15.0, *)
@available(tvOS, unavailable)
extension MLStyleTransfer.ModelParameters : CustomStringConvertible, CustomDebugStringConvertible, CustomPlaygroundDisplayConvertible {
    /// The description.
    public var description: String {
        get {
            "ModelParameters(algorithm: \(String(describing: algorithm)), validation: \(String(describing: validation)), maxIterations: \(String(describing: maxIterations)), textelDensity: \(String(describing: textelDensity)), styleStrength: \(String(describing: styleStrength)))"
        }
    }
    /// The debug description.
    public var debugDescription: String {
        get {
            "ModelParameters(algorithm: \(String(describing: algorithm)), validation: \(String(describing: validation)), maxIterations: \(String(describing: maxIterations)), textelDensity: \(String(describing: textelDensity)), styleStrength: \(String(describing: styleStrength)))"
        }
    }
    /// The playground description.
    public var playgroundDescription: Any {
        get {
            description
        }
    }
}

@available(macOS 11.0, iOS 15.0, *)
@available(tvOS, unavailable)
extension MLStyleTransfer.ModelParameters.ModelAlgorithmType : CustomStringConvertible, CustomDebugStringConvertible, CustomPlaygroundDisplayConvertible {
    /// The description.
    public var description: String {
        get {
            switch self {
            case .cnn: return "cnn"
            case .cnnLite: return "cnnLite"
            }
        }
    }
    /// The debug description.
    public var debugDescription: String {
        get {
            switch self {
            case .cnn: return "cnn"
            case .cnnLite: return "cnnLite"
            }
        }
    }
    /// The playground description.
    public var playgroundDescription: Any {
        get {
            description
        }
    }
}

extension MLStyleTransfer.ModelParameters {
    /// A validation data enumeration.
    @available(macOS 11.0, iOS 15.0, *)
    @available(tvOS, unavailable)
    public enum ValidationData : Sendable {
        /// The content case.
        case content(URL)
        /// The none case.
        case none
    }
}

@available(macOS 11.0, iOS 15.0, *)
@available(tvOS, unavailable)
extension MLStyleTransfer.ModelParameters.ValidationData : Equatable {
}

@available(macOS 11.0, iOS 15.0, *)
@available(tvOS, unavailable)
extension MLStyleTransfer.ModelParameters.ModelAlgorithmType : Equatable {}

@available(macOS 11.0, iOS 15.0, *)
@available(tvOS, unavailable)
extension MLStyleTransfer.ModelParameters.ModelAlgorithmType : Hashable {}

@available(macOS 11.0, iOS 15.0, *)
@available(tvOS, unavailable)
extension MLStyleTransfer.ModelParameters.ModelAlgorithmType : RawRepresentable {}
