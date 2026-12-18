// MLObjectDetector: its parameters, data sources and options, which work,
// and its training, prediction and export, which need Apple's private
// engine and throw MLCreateError.generic saying so (see README.md). Its
// instance members are never reached: no instance can be made.

import CoreGraphics
import CoreML
import Foundation
import TabularData

@available(macOS 10.15, *)
@available(iOS, unavailable)
@available(tvOS, unavailable)
extension MLObjectDetector {
    /// Evaluation.
    public func evaluation(on annotatedImages: MLObjectDetector.DataSource) -> MLObjectDetectorMetrics {
        .init(error: unavailable("Evaluating \(Self.self)"))
    }
    /// Evaluation.
    @available(macOS, introduced: 10.15, deprecated: 13.0, message: "Use DataSource instead of MLDataTable.")
    @available(iOS, unavailable)
    @available(tvOS, unavailable)
    public func evaluation(on annotatedImages: MLDataTable, imageColumn: String, annotationColumn: String) -> MLObjectDetectorMetrics {
        .init(error: unavailable("Evaluating \(Self.self)"))
    }
}

@available(macOS 10.15, *)
@available(iOS, unavailable)
@available(tvOS, unavailable)
extension MLObjectDetector {
    /// Prediction.
    public func prediction(from image: URL) throws -> MLObjectDetector.DetectedObjects {
        throw unavailable("Running \(Self.self)")
    }
    /// Predictions.
    public func predictions(from images: [URL]) throws -> [MLObjectDetector.DetectedObjects] {
        throw unavailable("Running \(Self.self)")
    }
}

@available(macOS 10.15, *)
@available(iOS, unavailable)
@available(tvOS, unavailable)
extension MLObjectDetector {
    /// Write.
    public func write(to fileURL: URL, metadata: MLModelMetadata? = MLModelMetadata()) throws {
        throw unavailable("Exporting \(Self.self)")
    }
    /// Write.
    public func write(toFile path: String, metadata: MLModelMetadata? = MLModelMetadata()) throws {
        throw unavailable("Exporting \(Self.self)")
    }
}

/// An object detector.
@available(macOS 10.15, *)
@available(iOS, unavailable)
@available(tvOS, unavailable)
public struct MLObjectDetector : @unchecked Sendable {
    /// An alias for the detected objects type.
    public typealias DetectedObjects = [MLObjectDetector.ObjectAnnotation]
    /// The model parameters.
    public let modelParameters: MLObjectDetector.ModelParameters
    /// The model.
    public var model: MLModel {
        get {
            unreachableTrainer(Self.self)
        }
    }
    /// The training metrics.
    public var trainingMetrics: MLObjectDetectorMetrics {
        get {
            .init(error: trainingUnavailable(Self.self))
        }
    }
    /// The validation metrics.
    public var validationMetrics: MLObjectDetectorMetrics {
        get {
            .init(error: trainingUnavailable(Self.self))
        }
    }
    /// Creates an instance from the given values.
    public init(trainingData: MLObjectDetector.DataSource, parameters: MLObjectDetector.ModelParameters = .init(), annotationType: MLObjectDetector.AnnotationType) throws {
        throw trainingUnavailable(Self.self)
    }
    /// Creates an instance from the given values.
    @available(macOS, introduced: 10.15, deprecated: 13.0, message: "Use DataSource instead of MLDataTable when initializing.")
    @available(iOS, unavailable)
    @available(tvOS, unavailable)
    public init(trainingData: MLDataTable, imageColumn: String, annotationColumn: String, annotationType: MLObjectDetector.AnnotationType, parameters: MLObjectDetector.ModelParameters = ModelParameters()) throws {
        throw trainingUnavailable(Self.self)
    }
}

@available(macOS 10.15, *)
@available(iOS, unavailable)
@available(tvOS, unavailable)
extension MLObjectDetector : CustomStringConvertible, CustomDebugStringConvertible, CustomPlaygroundDisplayConvertible {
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

@available(macOS 10.15, *)
@available(iOS, unavailable)
@available(tvOS, unavailable)
extension MLObjectDetector {
    /// An annotation type enumeration.
    public enum AnnotationType : Sendable {
        /// The bounding box, origin: ml bounding box coordinates origin = .top left, anchor: ml bounding box anchor = .center) case.
        case boundingBox(units: MLBoundingBoxUnits = .pixel, origin: MLBoundingBoxCoordinatesOrigin = .topLeft, anchor: MLBoundingBoxAnchor = .center)
    }
}

@available(macOS 10.15, *)
@available(iOS, unavailable)
@available(tvOS, unavailable)
extension MLObjectDetector {
    /// A data source enumeration.
    public enum DataSource {
        /// The directory with images and json annotation case.
        case directoryWithImagesAndJsonAnnotation(at: URL)
        /// The directory with images, annotation file: url) case.
        case directoryWithImages(at: URL, annotationFile: URL)
        /// The table, image column: string, annotation column: string) case.
        @available(macOS, introduced: 11.0, deprecated: 14.0)
        @available(iOS, unavailable)
        @available(tvOS, unavailable)
        case table(MLDataTable, imageColumn: String, annotationColumn: String)
        /// The frame, image column: string, annotation column: string) case.
        @available(macOS 12, *)
        @available(iOS, unavailable)
        @available(tvOS, unavailable)
        case frame(DataFrame, imageColumn: String, annotationColumn: String)
        /// Gather annotated file names.
        @available(macOS 14.0, *)
        public func gatherAnnotatedFileNames() throws -> DataFrame {
            makeDataFrame(try annotatedImages().table)
        }
        /// Images with object annotations.
        @available(macOS, introduced: 10.15, deprecated: 14.0, message: "Use gatherAnnotatedFileNames()")
        @available(iOS, unavailable)
        @available(tvOS, unavailable)
        public func imagesWithObjectAnnotations() throws -> MLDataTable {
            try annotatedImages().table
        }
        /// Stratified split.
        @available(macOS, introduced: 10.15, deprecated: 14.0, message: "Use DataFrame.stratifiedSplit(on:by:)")
        @available(iOS, unavailable)
        @available(tvOS, unavailable)
        public func stratifiedSplit(proportions: [Double], seed: Int = timestampSeed(), annotationColumn: String) throws -> MLDataTable {
            // Stratified by each image's first label.
            let (table, _, column) = try annotatedImages()
            var labeled = table
            labeled.addColumn(table[column].map { value -> String in
                value.sequenceValue?.first?.dictionaryValue?[.string("label")]?.stringValue ?? ""
            }, named: "__label")
            var split = try labeled.stratifiedSplit(proportions: proportions, on: "__label", seed: seed)
            split.removeColumn(named: "__label")
            _ = annotationColumn
            return split
        }
    }
}

@available(*, unavailable)
extension MLObjectDetector.DataSource : Sendable {
}

@available(macOS 10.15, *)
@available(iOS, unavailable)
@available(tvOS, unavailable)
extension MLObjectDetector {
    /// An object annotation.
    public struct ObjectAnnotation : Sendable {
        /// The label.
        public var label: String
        /// The bounding box.
        public var boundingBox: CGRect
        /// The confidence.
        public var confidence: Double
        /// Creates an instance from the given values.
        public init(label: String, boundingBox: CGRect, confidence: Double) {
            self.label = label
            self.boundingBox = boundingBox
            self.confidence = confidence
        }
    }
}

@available(macOS 10.15, *)
@available(iOS, unavailable)
@available(tvOS, unavailable)
extension MLObjectDetector.ObjectAnnotation : CustomStringConvertible, CustomDebugStringConvertible, CustomPlaygroundDisplayConvertible {
    /// The description.
    public var description: String {
        get {
            "ObjectAnnotation(label: \(String(describing: label)), boundingBox: \(String(describing: boundingBox)), confidence: \(String(describing: confidence)))"
        }
    }
    /// The debug description.
    public var debugDescription: String {
        get {
            "ObjectAnnotation(label: \(String(describing: label)), boundingBox: \(String(describing: boundingBox)), confidence: \(String(describing: confidence)))"
        }
    }
    /// The playground description.
    public var playgroundDescription: Any {
        get {
            description
        }
    }
}

extension MLObjectDetector {
    /// A defaults.
    @available(macOS 11.0, *)
    @available(iOS, unavailable)
    @available(tvOS, unavailable)
    public struct __Defaults : Sendable {
        /// The session parameters.
        public static var sessionParameters: MLTrainingSessionParameters { MLTrainingSessionParameters() }
    }
}

@available(macOS 10.15, *)
@available(iOS, unavailable)
@available(tvOS, unavailable)
extension MLObjectDetector {
    /// A model parameters.
    public struct ModelParameters {
        /// The validation.
        public var validation: MLObjectDetector.ModelParameters.ValidationData
        /// The batch size.
        public var batchSize: Int?
        /// The max iterations.
        public var maxIterations: Int?
        /// The grid size.
        @available(macOS 11.0, *)
        @available(iOS, unavailable)
        @available(tvOS, unavailable)
        public var gridSize: CGSize {
            get {
                _gridSize
            }
            set {
                _gridSize = newValue
            }
        }
        /// The algorithm.
        @available(macOS 11.0, *)
        @available(iOS, unavailable)
        @available(tvOS, unavailable)
        public var algorithm: MLObjectDetector.ModelParameters.ModelAlgorithmType {
            get {
                _algorithm
            }
            set {
                _algorithm = newValue
            }
        }
        /// Creates an instance from the given values.
        @available(macOS 11.0, *)
        @available(iOS, unavailable)
        @available(tvOS, unavailable)
        public init(validation: MLObjectDetector.ModelParameters.ValidationData = .split(strategy: .automatic), batchSize: Int? = nil, maxIterations: Int? = nil, gridSize: CGSize = CGSize(width: 13, height: 13), algorithm: MLObjectDetector.ModelParameters.ModelAlgorithmType = .darknetYolo) {
            self.validation = validation
            self.batchSize = batchSize
            self.maxIterations = maxIterations
            self.gridSize = gridSize
            self.algorithm = algorithm
        }
        /// Creates an instance from the given values.
        public init(validation: MLObjectDetector.ModelParameters.ValidationData = .split(strategy: .automatic), batchSize: Int? = nil, maxIterations: Int? = nil) {
            self.validation = validation
            self.batchSize = batchSize
            self.maxIterations = maxIterations
        }
        /// Creates an instance from the given values.
        @available(macOS, introduced: 10.15, deprecated: 11.0)
        @available(iOS, unavailable)
        @available(tvOS, unavailable)
        public init(validationData: MLObjectDetector.DataSource, batchSize: Int? = nil, maxIterations: Int? = nil) throws {
            self.batchSize = batchSize
            self.maxIterations = maxIterations
            self.validation = .dataSource(validationData)
        }
        var _gridSize: CGSize = CGSize(width: 13, height: 13)
        var _algorithm: MLObjectDetector.ModelParameters.ModelAlgorithmType = .darknetYolo
    }
}

@available(*, unavailable)
extension MLObjectDetector.ModelParameters : Sendable {
}

@available(macOS 10.15, *)
@available(iOS, unavailable)
@available(tvOS, unavailable)
extension MLObjectDetector.ModelParameters : CustomStringConvertible, CustomDebugStringConvertible, CustomPlaygroundDisplayConvertible {
    /// The description.
    public var description: String {
        get {
            "ModelParameters(validation: \(String(describing: validation)), batchSize: \(String(describing: batchSize)), maxIterations: \(String(describing: maxIterations)), gridSize: \(String(describing: gridSize)), algorithm: \(String(describing: algorithm)))"
        }
    }
    /// The debug description.
    public var debugDescription: String {
        get {
            "ModelParameters(validation: \(String(describing: validation)), batchSize: \(String(describing: batchSize)), maxIterations: \(String(describing: maxIterations)), gridSize: \(String(describing: gridSize)), algorithm: \(String(describing: algorithm)))"
        }
    }
    /// The playground description.
    public var playgroundDescription: Any {
        get {
            description
        }
    }
}

extension MLObjectDetector.ModelParameters {
    /// A feature extractor type enumeration.
    @available(macOS 11.0, *)
    @available(iOS, unavailable)
    @available(tvOS, unavailable)
    public enum FeatureExtractorType : Sendable {
        /// The object print case.
        case objectPrint(revision: Int = 1)
    }
}

extension MLObjectDetector.ModelParameters {
    /// A model algorithm type enumeration.
    @available(macOS 11.0, *)
    @available(iOS, unavailable)
    @available(tvOS, unavailable)
    public enum ModelAlgorithmType : Equatable, Sendable {
        /// The darknet yolo case.
        case darknetYolo
        /// The transfer learning case.
        case transferLearning(MLObjectDetector.ModelParameters.FeatureExtractorType)
        /// Applies the `==` operator.
        public static func == (lhs: MLObjectDetector.ModelParameters.ModelAlgorithmType, rhs: MLObjectDetector.ModelParameters.ModelAlgorithmType) -> Bool {
            switch (lhs, rhs) {
            case (.darknetYolo, .darknetYolo): return true
            case (.transferLearning(.objectPrint(let a)), .transferLearning(.objectPrint(let b))): return a == b
            default: return false
            }
        }
    }
}

@available(macOS 10.15, *)
@available(iOS, unavailable)
@available(tvOS, unavailable)
extension MLObjectDetector.ModelParameters {
    /// A validation data enumeration.
    public enum ValidationData {
        /// The split case.
        case split(strategy: MLSplitStrategy)
        /// The data source case.
        case dataSource(MLObjectDetector.DataSource)
        /// The table, image column: string, annotation column: string) case.
        @available(macOS, introduced: 10.15, deprecated: 14.0)
        @available(iOS, unavailable)
        @available(tvOS, unavailable)
        case table(MLDataTable, imageColumn: String, annotationColumn: String)
        /// The data frame, image column: string, annotation column: string) case.
        @available(macOS 13.0, *)
        @available(iOS, unavailable)
        @available(tvOS, unavailable)
        case dataFrame(DataFrame, imageColumn: String, annotationColumn: String)
        /// The none case.
        case none
    }
}

@available(*, unavailable)
extension MLObjectDetector.ModelParameters.ValidationData : Sendable {
}

extension MLObjectDetector {
    /// Creates an instance from the given values.
    @available(macOS 11.0, *)
    @available(iOS, unavailable)
    @available(tvOS, unavailable)
    public init(checkpoint: MLCheckpoint) throws {
        throw trainingUnavailable(Self.self)
    }
    /// Train.
    @available(macOS 11.0, *)
    @available(iOS, unavailable)
    @available(tvOS, unavailable)
    public static func train(trainingData: MLObjectDetector.DataSource, annotationType: MLObjectDetector.AnnotationType, parameters: MLObjectDetector.ModelParameters = ModelParameters(), sessionParameters: MLTrainingSessionParameters = __Defaults.sessionParameters) throws -> MLJob<MLObjectDetector> {
        throw trainingUnavailable(Self.self)
    }
    /// Make training session.
    @available(macOS 11.0, *)
    @available(iOS, unavailable)
    @available(tvOS, unavailable)
    public static func makeTrainingSession(trainingData: MLObjectDetector.DataSource, annotationType: MLObjectDetector.AnnotationType, parameters: MLObjectDetector.ModelParameters = ModelParameters(), sessionParameters: MLTrainingSessionParameters = __Defaults.sessionParameters) throws -> MLTrainingSession<MLObjectDetector> {
        throw trainingUnavailable(Self.self)
    }
    /// Restore training session.
    @available(macOS 11.0, *)
    @available(iOS, unavailable)
    @available(tvOS, unavailable)
    public static func restoreTrainingSession(sessionParameters: MLTrainingSessionParameters) throws -> MLTrainingSession<MLObjectDetector> {
        throw trainingUnavailable(Self.self)
    }
    /// Resume.
    @available(macOS 11.0, *)
    @available(iOS, unavailable)
    @available(tvOS, unavailable)
    public static func resume(_ session: MLTrainingSession<MLObjectDetector>) throws -> MLJob<MLObjectDetector> {
        throw trainingUnavailable(Self.self)
    }
}
