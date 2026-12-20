// MLHandPoseClassifier: its parameters, data sources and options, which work,
// and its training, prediction and export, which need Apple's private
// engine and throw MLCreateError.generic saying so (see README.md). Its
// instance members are never reached: no instance can be made.

import CoreML
import Foundation
import TabularData

/// A hand pose classifier.
@available(macOS 12.0, iOS 15.0, *)
@available(tvOS, unavailable)
public struct MLHandPoseClassifier {
    /// The default session parameters.
    public static var _defaultSessionParameters: MLTrainingSessionParameters { MLTrainingSessionParameters() }
    /// The model.
    public var model: MLModel
    /// The model parameters.
    public let modelParameters: MLHandPoseClassifier.ModelParameters
    /// The training metrics.
    public var trainingMetrics: MLClassifierMetrics
    /// The validation metrics.
    public var validationMetrics: MLClassifierMetrics
    /// Creates an instance from the given values.
    public init(trainingData: MLHandPoseClassifier.DataSource, parameters: MLHandPoseClassifier.ModelParameters = ModelParameters()) throws {
        throw trainingUnavailable(Self.self)
    }
    /// Creates an instance from the given values.
    public init(checkpoint: MLCheckpoint) throws {
        throw trainingUnavailable(Self.self)
    }
    /// Train.
    public static func train(trainingData: MLHandPoseClassifier.DataSource, parameters: MLHandPoseClassifier.ModelParameters = ModelParameters(), sessionParameters: MLTrainingSessionParameters = _defaultSessionParameters) throws -> MLJob<MLHandPoseClassifier> {
        throw trainingUnavailable(Self.self)
    }
    /// Make training session.
    public static func makeTrainingSession(trainingData: MLHandPoseClassifier.DataSource, parameters: MLHandPoseClassifier.ModelParameters = .init(), sessionParameters: MLTrainingSessionParameters = _defaultSessionParameters) throws -> MLTrainingSession<MLHandPoseClassifier> {
        throw trainingUnavailable(Self.self)
    }
    /// Restore training session.
    public static func restoreTrainingSession(sessionParameters: MLTrainingSessionParameters) throws -> MLTrainingSession<MLHandPoseClassifier> {
        throw trainingUnavailable(Self.self)
    }
    /// Resume.
    public static func resume(_ session: MLTrainingSession<MLHandPoseClassifier>) throws -> MLJob<MLHandPoseClassifier> {
        throw trainingUnavailable(Self.self)
    }
    /// Prediction.
    public func prediction(from image: URL) throws -> [(label: String, confidence: Double)] {
        throw unavailable("Running \(Self.self)")
    }
    /// Predictions.
    public func predictions(from images: [URL]) throws -> [[(label: String, confidence: Double)]] {
        throw unavailable("Running \(Self.self)")
    }
    /// Evaluation.
    public func evaluation(on annotatedImages: MLHandPoseClassifier.DataSource) throws -> MLClassifierMetrics {
        throw unavailable("Running \(Self.self)")
    }
    /// Write.
    public func write(to fileURL: URL, metadata: MLModelMetadata? = nil) throws {
        throw unavailable("Exporting \(Self.self)")
    }
    /// Write.
    public func write(toFile path: String, metadata: MLModelMetadata? = nil) throws {
        throw unavailable("Exporting \(Self.self)")
    }
}

@available(*, unavailable)
extension MLHandPoseClassifier : Sendable {
}

@available(macOS 12.0, iOS 15.0, *)
@available(tvOS, unavailable)
extension MLHandPoseClassifier : CustomStringConvertible, CustomDebugStringConvertible, CustomPlaygroundDisplayConvertible {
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

@available(macOS 12.0, iOS 15.0, *)
@available(tvOS, unavailable)
extension MLHandPoseClassifier {
    /// A model parameters.
    public struct ModelParameters {
        /// The validation.
        public var validation: MLHandPoseClassifier.ModelParameters.ValidationData
        /// The batch size.
        public var batchSize: Int
        /// The maximum iterations.
        public var maximumIterations: Int
        /// The augmentation options.
        public var augmentationOptions: MLHandPoseClassifier.ImageAugmentationOptions
        /// The algorithm.
        public var algorithm: MLHandPoseClassifier.ModelParameters.ModelAlgorithmType
        /// Creates an instance from the given values.
        public init(validation: MLHandPoseClassifier.ModelParameters.ValidationData = .split(strategy: .automatic), batchSize: Int = MLHandPoseClassifier.__Defaults.batchSize, maximumIterations: Int = MLHandPoseClassifier.__Defaults.maximumIterations, augmentationOptions: MLHandPoseClassifier.ImageAugmentationOptions = [], algorithm: MLHandPoseClassifier.ModelParameters.ModelAlgorithmType = .gcn) {
            self.validation = validation
            self.batchSize = batchSize
            self.maximumIterations = maximumIterations
            self.augmentationOptions = augmentationOptions
            self.algorithm = algorithm
        }
        /// A model algorithm type enumeration.
        public enum ModelAlgorithmType : Equatable, Sendable {
            /// The gcn case.
            case gcn
        }
        /// A validation data enumeration.
        public enum ValidationData {
            /// The split case.
            case split(strategy: MLSplitStrategy)
            /// The data source case.
            case dataSource(MLHandPoseClassifier.DataSource)
            /// The none case.
            case none
        }
    }
}

@available(*, unavailable)
extension MLHandPoseClassifier.ModelParameters : Sendable {
}

@available(*, unavailable)
extension MLHandPoseClassifier.ModelParameters.ValidationData : Sendable {
}

@available(macOS 12.0, iOS 15.0, *)
@available(tvOS, unavailable)
extension MLHandPoseClassifier.ModelParameters : CustomStringConvertible, CustomDebugStringConvertible, CustomPlaygroundDisplayConvertible {
    /// The description.
    public var description: String {
        get {
            "ModelParameters(validation: \(String(describing: validation)), batchSize: \(String(describing: batchSize)), maximumIterations: \(String(describing: maximumIterations)), augmentationOptions: \(String(describing: augmentationOptions)), algorithm: \(String(describing: algorithm)))"
        }
    }
    /// The debug description.
    public var debugDescription: String {
        get {
            "ModelParameters(validation: \(String(describing: validation)), batchSize: \(String(describing: batchSize)), maximumIterations: \(String(describing: maximumIterations)), augmentationOptions: \(String(describing: augmentationOptions)), algorithm: \(String(describing: algorithm)))"
        }
    }
    /// The playground description.
    public var playgroundDescription: Any {
        get {
            description
        }
    }
}

@available(macOS 12.0, iOS 15.0, *)
@available(tvOS, unavailable)
extension MLHandPoseClassifier {
    /// A defaults.
    public struct __Defaults : Sendable {
        /// The batch size.
        public static var batchSize: Int { 32 }
        /// The maximum iterations.
        public static var maximumIterations: Int { 80 }
        /// The session id column name.
        public static var sessionIdColumnName: String { "sessionId" }
        /// The feature column name.
        public static var featureColumnName: String { "pose" }
        /// The label column name.
        public static var labelColumnName: String { "label" }
        /// The image column name.
        public static var imageColumnName: String { "image" }
    }
}

@available(macOS 12.0, iOS 15.0, *)
@available(tvOS, unavailable)
extension MLHandPoseClassifier {
    /// A data source enumeration.
    public enum DataSource {
        /// The directory with images and annotation, annotation file: url, image column: string case.
        case directoryWithImagesAndAnnotation(at: URL, annotationFile: URL, imageColumn: String, labelColumn: String)
        /// The labeled directories case.
        case labeledDirectories(at: URL)
        /// The labeled files case.
        case labeledFiles(at: URL)
        /// The labeled keypoints data, session id column: string = __defaults.session id column name, label column: string = __defaults.label column name case.
        @available(macOS, introduced: 12.0, deprecated: 14.0)
        @available(iOS, introduced: 15.0, deprecated: 17.0)
        @available(tvOS, unavailable)
        case labeledKeypointsData(table: MLDataTable, sessionIdColumn: String = __Defaults.sessionIdColumnName, labelColumn: String = __Defaults.labelColumnName, featureColumn: String = __Defaults.featureColumnName)
        /// The labeled image data, image column: string = __defaults.image column name, label column: string = __defaults.label column name) case.
        @available(macOS, introduced: 12.0, deprecated: 14.0)
        @available(iOS, introduced: 15.0, deprecated: 17.0)
        @available(tvOS, unavailable)
        case labeledImageData(table: MLDataTable, imageColumn: String = __Defaults.imageColumnName, labelColumn: String = __Defaults.labelColumnName)
        /// The labeled keypoints data frame, session id column: string = __defaults.session id column name, label column: string = __defaults.label column name case.
        case labeledKeypointsDataFrame(DataFrame, sessionIdColumn: String = __Defaults.sessionIdColumnName, labelColumn: String = __Defaults.labelColumnName, featureColumn: String = __Defaults.featureColumnName)
        /// The labeled image data frame, image column: string = __defaults.image column name, label column: string = __defaults.label column name) case.
        case labeledImageDataFrame(DataFrame, imageColumn: String = __Defaults.imageColumnName, labelColumn: String = __Defaults.labelColumnName)
        /// Gather annotated file names.
        @available(macOS 14.0, iOS 17.0, *)
        @available(tvOS, unavailable)
        public func gatherAnnotatedFileNames() throws -> DataFrame? {
            try media.annotatedTable().map(makeDataFrame)
        }
        /// Images with annotations.
        @available(macOS, introduced: 12.0, deprecated: 14.0, message: "Use gatherAnnotatedFileNames()")
        @available(iOS, introduced: 15.0, deprecated: 17.0, message: "Use gatherAnnotatedFileNames()")
        @available(tvOS, unavailable)
        public func imagesWithAnnotations() throws -> MLDataTable {
            guard let table = try media.annotatedTable() else {
                throw MLCreateError.generic(reason: "A data source of keypoints has no images.")
            }
            return table
        }
        /// Extract keypoints.
        @available(macOS 14.0, iOS 17.0, *)
        @available(tvOS, unavailable)
        public func extractKeypoints() throws -> DataFrame {
            throw Examples.featuresUnavailable("hand pose keypoints from images")
        }
        /// Keypoints with annotations.
        @available(macOS, introduced: 12.0, deprecated: 14.0, message: "Use extractKeypoints()")
        @available(iOS, introduced: 15.0, deprecated: 17.0, message: "Use extractKeypoints()")
        @available(tvOS, unavailable)
        public func keypointsWithAnnotations() throws -> MLDataTable {
            throw Examples.featuresUnavailable("hand pose keypoints from images")
        }
        /// Stratified split.
        @available(macOS, introduced: 12.0, deprecated: 14.0, message: "Use DataFrame.stratifiedSplit(on:by:)")
        @available(iOS, introduced: 15.0, deprecated: 17.0, message: "Use DataFrame.stratifiedSplit(on:by:)")
        @available(tvOS, unavailable)
        public func stratifiedSplit(proportions: [Double], seed: Int = timestampSeed(), labelColumn: String) throws -> MLDataTable {
            try media.stratifiedSplit(proportions: proportions, seed: seed, labelColumn: labelColumn)
        }
    }
}

@available(*, unavailable)
extension MLHandPoseClassifier.DataSource : Sendable {
}

@available(macOS 12.0, iOS 15.0, *)
@available(tvOS, unavailable)
extension MLHandPoseClassifier.DataSource {
    /// Labeled media.
    public func labeledMedia() throws -> [String : [URL]] {
        try media.labeledMedia()
    }
}

@available(macOS 12.0, iOS 15.0, *)
@available(tvOS, unavailable)
extension MLHandPoseClassifier {
    /// An image augmentation options.
    public struct ImageAugmentationOptions : OptionSet, Codable, Sendable {
        /// The raw value.
        public let rawValue: Int
        /// The horizontally flip.
        public static var horizontallyFlip: MLHandPoseClassifier.ImageAugmentationOptions { MLHandPoseClassifier.ImageAugmentationOptions(rawValue: 1 << 0) }
        /// The rotate.
        public static var rotate: MLHandPoseClassifier.ImageAugmentationOptions { MLHandPoseClassifier.ImageAugmentationOptions(rawValue: 1 << 1) }
        /// The translate.
        public static var translate: MLHandPoseClassifier.ImageAugmentationOptions { MLHandPoseClassifier.ImageAugmentationOptions(rawValue: 1 << 2) }
        /// The scale.
        public static var scale: MLHandPoseClassifier.ImageAugmentationOptions { MLHandPoseClassifier.ImageAugmentationOptions(rawValue: 1 << 3) }
        /// Creates an instance from the given values.
        public init(rawValue: Int) {
            self.rawValue = rawValue
        }
        /// An alias for the array literal element type.
        @available(macOS 12.0, iOS 15.0, *)
        @available(tvOS, unavailable)
        public typealias ArrayLiteralElement = MLHandPoseClassifier.ImageAugmentationOptions
        /// An alias for the element type.
        @available(macOS 12.0, iOS 15.0, *)
        @available(tvOS, unavailable)
        public typealias Element = MLHandPoseClassifier.ImageAugmentationOptions
        /// An alias for the raw value type.
        @available(macOS 12.0, iOS 15.0, *)
        @available(tvOS, unavailable)
        public typealias RawValue = Int
    }
}

@available(macOS 12.0, iOS 15.0, *)
@available(tvOS, unavailable)
extension MLHandPoseClassifier.ModelParameters.ModelAlgorithmType : Hashable {}
