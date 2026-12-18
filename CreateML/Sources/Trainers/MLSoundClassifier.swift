// MLSoundClassifier: its parameters, data sources and options, which work,
// and its training, prediction and export, which need Apple's private
// engine and throw MLCreateError.generic saying so (see README.md). Its
// instance members are never reached: no instance can be made.

import CoreML
import Foundation
import TabularData

@available(macOS 10.15, iOS 15.0, *)
@available(tvOS, unavailable)
extension MLSoundClassifier {
    /// A model parameters.
    public struct ModelParameters {
        /// The validation.
        public var validation: MLSoundClassifier.ModelParameters.ValidationData
        /// The max iterations.
        public var maxIterations: Int
        /// The overlap factor.
        public var overlapFactor: Double
        /// The algorithm.
        @available(macOS 11.0, iOS 15.0, *)
        @available(tvOS, unavailable)
        public var algorithm: MLSoundClassifier.ModelParameters.ModelAlgorithmType {
            get {
                _algorithm
            }
            set {
                _algorithm = newValue
            }
        }
        /// The feature extraction time window size.
        @available(macOS 12.0, iOS 15.0, *)
        @available(tvOS, unavailable)
        public var featureExtractionTimeWindowSize: TimeInterval {
            get {
                _featureExtractionTimeWindowSize
            }
            set {
                _featureExtractionTimeWindowSize = newValue
            }
        }
        /// Creates an instance from the given values.
        @available(macOS 11.0, iOS 15.0, *)
        @available(tvOS, unavailable)
        public init(validation: MLSoundClassifier.ModelParameters.ValidationData = __Defaults.validation, maxIterations: Int = __Defaults.maximumIterations, overlapFactor: Double = __Defaults.overlapFactor, algorithm: MLSoundClassifier.ModelParameters.ModelAlgorithmType = __Defaults.algorithm) {
            self.validation = validation
            self.maxIterations = maxIterations
            self.overlapFactor = overlapFactor
            self.algorithm = algorithm
        }
        /// Creates an instance from the given values.
        public init(validation: MLSoundClassifier.ModelParameters.ValidationData = .split(strategy: .automatic), maxIterations: Int = 25, overlapFactor: Double = 0.5) {
            self.validation = validation
            self.maxIterations = maxIterations
            self.overlapFactor = overlapFactor
        }
        /// Creates an instance from the given values.
        @available(macOS 12.0, iOS 15.0, *)
        @available(tvOS, unavailable)
        public init(validation: MLSoundClassifier.ModelParameters.ValidationData = __Defaults.validation, maxIterations: Int = __Defaults.maximumIterations, overlapFactor: Double = __Defaults.overlapFactor, algorithm: MLSoundClassifier.ModelParameters.ModelAlgorithmType = __Defaults.algorithm, featureExtractionTimeWindowSize: TimeInterval = __Defaults.defaultVGGishTimeWindow) {
            self.validation = validation
            self.maxIterations = maxIterations
            self.overlapFactor = overlapFactor
            self.algorithm = algorithm
            self.featureExtractionTimeWindowSize = featureExtractionTimeWindowSize
        }
        /// A feature print type enumeration.
        @available(macOS 12.0, iOS 15.0, *)
        @available(tvOS, unavailable)
        public enum FeaturePrintType : Equatable, CustomStringConvertible, Sendable {
            /// The sound case.
            case sound
            /// The description.
            public var description: String {
                get {
                    switch self {
                    case .sound: return "sound"
                    }
                }
            }
        }
        var _algorithm: MLSoundClassifier.ModelParameters.ModelAlgorithmType = MLSoundClassifier.__Defaults.algorithm
        var _featureExtractionTimeWindowSize: TimeInterval = MLSoundClassifier.__Defaults.defaultVGGishTimeWindow
    }
}

@available(*, unavailable)
extension MLSoundClassifier.ModelParameters : Sendable {
}

@available(macOS 10.15, iOS 15.0, *)
@available(tvOS, unavailable)
extension MLSoundClassifier.ModelParameters : CustomStringConvertible {
    /// The description.
    public var description: String {
        get {
            "ModelParameters(validation: \(String(describing: validation)), maxIterations: \(String(describing: maxIterations)), overlapFactor: \(String(describing: overlapFactor)), algorithm: \(String(describing: algorithm)), featureExtractionTimeWindowSize: \(String(describing: featureExtractionTimeWindowSize)))"
        }
    }
}

@available(macOS 10.15, iOS 15.0, *)
@available(tvOS, unavailable)
extension MLSoundClassifier.ModelParameters : CustomDebugStringConvertible {
    /// The debug description.
    public var debugDescription: String {
        get {
            "ModelParameters(validation: \(String(describing: validation)), maxIterations: \(String(describing: maxIterations)), overlapFactor: \(String(describing: overlapFactor)), algorithm: \(String(describing: algorithm)), featureExtractionTimeWindowSize: \(String(describing: featureExtractionTimeWindowSize)))"
        }
    }
}

@available(macOS 10.15, iOS 15.0, *)
@available(tvOS, unavailable)
extension MLSoundClassifier.ModelParameters : CustomPlaygroundDisplayConvertible {
    /// The playground description.
    public var playgroundDescription: Any {
        get {
            description
        }
    }
}

extension MLSoundClassifier.ModelParameters {
    /// A classifier type enumeration.
    @available(macOS 11.0, iOS 15.0, *)
    public enum ClassifierType : Equatable, Hashable, CustomStringConvertible, Sendable {
        /// The logistic regressor case.
        case logisticRegressor
        /// The multilayer perceptron case.
        @available(macOS 11.0, *)
        @available(iOS, unavailable)
        @available(tvOS, unavailable)
        case multilayerPerceptron(layerSizes: [Int])
        /// The description.
        public var description: String {
            get {
                switch self {
                case .logisticRegressor: return "logisticRegressor"
                case .multilayerPerceptron(let v0): return "multilayerPerceptron(\(String(describing: v0)))"
                }
            }
        }
    }
}

extension MLSoundClassifier.ModelParameters {
    /// A feature extractor type enumeration.
    @available(macOS 11.0, iOS 15.0, *)
    @available(tvOS, unavailable)
    public enum FeatureExtractorType : Equatable, CustomStringConvertible, Sendable {
        /// The vggish case.
        case vggish(revision: Int = 1)
        /// The audio feature print, revision: int = 1) case.
        @available(macOS 12.0, iOS 15.0, *)
        @available(tvOS, unavailable)
        case audioFeaturePrint(type: MLSoundClassifier.ModelParameters.FeaturePrintType = .sound, revision: Int = 1)
        /// The description.
        public var description: String {
            get {
                switch self {
                case .vggish(let v0): return "vggish(\(String(describing: v0)))"
                case .audioFeaturePrint(let v0, let v1): return "audioFeaturePrint(\(String(describing: v0)), \(String(describing: v1)))"
                }
            }
        }
    }
}

@available(macOS 11.0, iOS 15.0, *)
@available(tvOS, unavailable)
extension MLSoundClassifier {
    /// A defaults.
    @available(macOS 11.0, iOS 15.0, *)
    @available(tvOS, unavailable)
    public struct __Defaults : Sendable {
        /// The overlap factor.
        public static var overlapFactor: Double { 0.5 }
        /// The batch size.
        public static var batchSize: Int { 32 }
        /// The maximum iterations.
        public static var maximumIterations: Int { 25 }
        nonisolated(unsafe) public static var validation: MLSoundClassifier.ModelParameters.ValidationData { .split(strategy: .automatic) }
        /// The feature extractor.
        @available(macOS 11.0, iOS 15.0, *)
        @available(tvOS, unavailable)
        public static var featureExtractor: MLSoundClassifier.ModelParameters.FeatureExtractorType {
            get {
                .audioFeaturePrint(type: .sound, revision: 1)
            }
        }
        /// The classifier.
        @available(macOS 11.0, iOS 15.0, *)
        @available(tvOS, unavailable)
        public static var classifier: MLSoundClassifier.ModelParameters.ClassifierType { .logisticRegressor }
        /// The algorithm.
        @available(macOS 11.0, iOS 15.0, *)
        @available(tvOS, unavailable)
        public static var algorithm: MLSoundClassifier.ModelParameters.ModelAlgorithmType { .transferLearning(featureExtractor: .audioFeaturePrint(type: .sound, revision: 1), classifier: .logisticRegressor) }
        /// The feature column name.
        public static var featureColumnName: String { "features" }
        /// The label column name.
        public static var labelColumnName: String { "label" }
        /// The default vg gish time window.
        @available(macOS 12.0, iOS 15.0, *)
        @available(tvOS, unavailable)
        public static var defaultVGGishTimeWindow: Double { 0.975 }
    }
}

extension MLSoundClassifier.ModelParameters {
    /// A model algorithm type enumeration.
    @available(macOS 11.0, iOS 15.0, *)
    @available(tvOS, unavailable)
    public enum ModelAlgorithmType : Equatable, CustomStringConvertible, Sendable {
        /// The transfer learning, classifier: ml sound classifier.model parameters.classifier type) case.
        case transferLearning(featureExtractor: MLSoundClassifier.ModelParameters.FeatureExtractorType, classifier: MLSoundClassifier.ModelParameters.ClassifierType)
        /// The description.
        public var description: String {
            get {
                switch self {
                case .transferLearning(let v0, let v1): return "transferLearning(\(String(describing: v0)), \(String(describing: v1)))"
                }
            }
        }
    }
}

extension MLSoundClassifier.ModelParameters {
    /// A validation data enumeration.
    @available(macOS 10.15, iOS 15.0, *)
    @available(tvOS, unavailable)
    public enum ValidationData {
        /// The split case.
        case split(strategy: MLSplitStrategy)
        /// The data source case.
        @available(macOS 11.0, iOS 15.0, *)
        @available(tvOS, unavailable)
        case dataSource(MLSoundClassifier.DataSource)
        /// The dictionary case.
        @available(macOS, introduced: 10.15, deprecated: 11.0, message: "Use DataSource.filesByLabel to provide dictionary validation data instead.")
        @available(iOS, introduced: 15.0, deprecated: 16.0, message: "Use DataSource.filesByLabel to provide dictionary validation data instead.")
        @available(tvOS, unavailable)
        case dictionary([String : [URL]])
        /// The none case.
        case none
    }
}

@available(*, unavailable)
extension MLSoundClassifier.ModelParameters.ValidationData : Sendable {
}

extension MLSoundClassifier {
    /// A feature extraction parameters.
    @available(macOS 11.0, iOS 15.0, *)
    @available(tvOS, unavailable)
    public struct FeatureExtractionParameters : Sendable {
        /// The overlap factor.
        public var overlapFactor: Double
        /// The feature extraction time window size.
        @available(macOS 12.0, iOS 15.0, *)
        @available(tvOS, unavailable)
        public var featureExtractionTimeWindowSize: TimeInterval {
            get {
                _featureExtractionTimeWindowSize
            }
            set {
                _featureExtractionTimeWindowSize = newValue
            }
        }
        /// The feature extractor.
        public var featureExtractor: MLSoundClassifier.ModelParameters.FeatureExtractorType
        /// Creates an instance from the given values.
        public init(overlapFactor: Double = __Defaults.overlapFactor, featureExtractor: MLSoundClassifier.ModelParameters.FeatureExtractorType = __Defaults.featureExtractor) {
            self.overlapFactor = overlapFactor
            self.featureExtractor = featureExtractor
        }
        /// Creates an instance from the given values.
        @available(macOS 12.0, iOS 15.0, *)
        @available(tvOS, unavailable)
        public init(overlapFactor: Double = __Defaults.overlapFactor, featureExtractor: MLSoundClassifier.ModelParameters.FeatureExtractorType = __Defaults.featureExtractor, featureExtractionTimeWindowSize: TimeInterval?) {
            self.overlapFactor = overlapFactor
            self.featureExtractor = featureExtractor
            self.featureExtractionTimeWindowSize = featureExtractionTimeWindowSize ?? MLSoundClassifier.__Defaults.defaultVGGishTimeWindow
        }
        var _featureExtractionTimeWindowSize: TimeInterval = MLSoundClassifier.__Defaults.defaultVGGishTimeWindow
    }
}

@available(macOS 10.15, iOS 15.0, *)
@available(tvOS, unavailable)
extension MLSoundClassifier {
    /// A data source enumeration.
    public enum DataSource {
        /// The labeled directories case.
        case labeledDirectories(at: URL)
        /// The labeled files case.
        case labeledFiles(at: URL)
        /// The files by label case.
        @available(macOS 11.0, iOS 15.0, *)
        @available(tvOS, unavailable)
        case filesByLabel([String : [URL]])
        /// The features, feature column: string = __defaults.feature column name, label column: string = __defaults.label column name case.
        @available(macOS, introduced: 11.0, deprecated: 14.0)
        @available(iOS, introduced: 15.0, deprecated: 17.0)
        @available(tvOS, unavailable)
        case features(table: MLDataTable, featureColumn: String = __Defaults.featureColumnName, labelColumn: String = __Defaults.labelColumnName, parameters: MLSoundClassifier.FeatureExtractionParameters = FeatureExtractionParameters())
        /// The features data frame, feature column: string = __defaults.feature column name, label column: string = __defaults.label column name case.
        @available(macOS 12.0, iOS 15.0, *)
        @available(tvOS, unavailable)
        case featuresDataFrame(DataFrame, featureColumn: String = __Defaults.featureColumnName, labelColumn: String = __Defaults.labelColumnName, parameters: MLSoundClassifier.FeatureExtractionParameters = FeatureExtractionParameters())
        /// Labeled sounds.
        public func labeledSounds() throws -> [String : [URL]] {
            try gatherLabeledSounds()
        }
        /// Stratified split.
        public func stratifiedSplit(proportions: [Double], seed: Int = timestampSeed()) throws -> [[String : [URL]]] {
            var generator = SeededGenerator(seed: seed)
            return try stratifiedSplit(proportions: proportions, generator: &generator)
        }
        /// Stratified split.
        public func stratifiedSplit<RNG>(proportions: [Double], generator: inout RNG) throws -> [[String : [URL]]] where RNG : RandomNumberGenerator {
            Examples.split(try gatherLabeledSounds(), proportions: proportions, generator: &generator)
        }
    }
}

@available(*, unavailable)
extension MLSoundClassifier.DataSource : Sendable {
}

/// A sound classifier.
@available(macOS 10.15, iOS 15.0, *)
@available(tvOS, unavailable)
public struct MLSoundClassifier : @unchecked Sendable {
    /// The default session parameters.
    @available(macOS 11.0, iOS 15.0, *)
    @available(tvOS, unavailable)
    public static var _defaultSessionParameters: MLTrainingSessionParameters { MLTrainingSessionParameters() }
    /// The model.
    public var model: MLModel {
        get {
            unreachableTrainer(Self.self)
        }
        set {
            _ = newValue
        }
    }
    /// The model parameters.
    public let modelParameters: MLSoundClassifier.ModelParameters
    /// The training metrics.
    public var trainingMetrics: MLClassifierMetrics {
        get {
            .init(error: trainingUnavailable(Self.self))
        }
    }
    /// The validation metrics.
    public var validationMetrics: MLClassifierMetrics {
        get {
            .init(error: trainingUnavailable(Self.self))
        }
    }
    /// Creates an instance from the given values.
    public init(trainingData: MLSoundClassifier.DataSource, parameters: MLSoundClassifier.ModelParameters = ModelParameters()) throws {
        throw trainingUnavailable(Self.self)
    }
    /// Creates an instance from the given values.
    @available(macOS, introduced: 10.15, deprecated: 11.0, message: "Use DataSource.filesByLabel to provide dictionary training data instead.")
    @available(iOS, introduced: 15.0, deprecated: 16.0, message: "Use DataSource.filesByLabel to provide dictionary training data instead.")
    @available(tvOS, unavailable)
    public init(trainingData: [String : [URL]], parameters: MLSoundClassifier.ModelParameters = ModelParameters()) throws {
        throw trainingUnavailable(Self.self)
    }
    /// Creates an instance from the given values.
    @available(macOS 11.0, iOS 15.0, *)
    @available(tvOS, unavailable)
    public init(checkpoint: MLCheckpoint) throws {
        throw trainingUnavailable(Self.self)
    }
    /// Train.
    @available(macOS 11.0, iOS 15.0, *)
    @available(tvOS, unavailable)
    public static func train(trainingData: MLSoundClassifier.DataSource, parameters: MLSoundClassifier.ModelParameters = ModelParameters(), sessionParameters: MLTrainingSessionParameters = _defaultSessionParameters) throws -> MLJob<MLSoundClassifier> {
        throw trainingUnavailable(Self.self)
    }
    /// Train.
    @available(macOS 11.0, iOS 15.0, *)
    @available(tvOS, unavailable)
    public static func train(trainingData: [String : [URL]], parameters: MLSoundClassifier.ModelParameters = .init(), sessionParameters: MLTrainingSessionParameters = _defaultSessionParameters) throws -> MLJob<MLSoundClassifier> {
        throw trainingUnavailable(Self.self)
    }
    /// Extract features.
    @available(macOS 11.0, iOS 15.0, *)
    @available(tvOS, unavailable)
    public static func extractFeatures(trainingData: MLSoundClassifier.DataSource, parameters: MLSoundClassifier.FeatureExtractionParameters = FeatureExtractionParameters(), sessionParameters: MLTrainingSessionParameters = _defaultSessionParameters) throws -> MLJob<MLSoundClassifier.DataSource> {
        throw trainingUnavailable(Self.self)
    }
    /// Make training session.
    @available(macOS 11.0, iOS 15.0, *)
    @available(tvOS, unavailable)
    public static func makeTrainingSession(trainingData: MLSoundClassifier.DataSource, parameters: MLSoundClassifier.ModelParameters = .init(), sessionParameters: MLTrainingSessionParameters = _defaultSessionParameters) throws -> MLTrainingSession<MLSoundClassifier> {
        throw trainingUnavailable(Self.self)
    }
    /// Restore training session.
    @available(macOS 11.0, iOS 15.0, *)
    @available(tvOS, unavailable)
    public static func restoreTrainingSession(sessionParameters: MLTrainingSessionParameters) throws -> MLTrainingSession<MLSoundClassifier> {
        throw trainingUnavailable(Self.self)
    }
    /// Resume.
    @available(macOS 11.0, iOS 15.0, *)
    @available(tvOS, unavailable)
    public static func resume(_ session: MLTrainingSession<MLSoundClassifier>) throws -> MLJob<MLSoundClassifier> {
        throw trainingUnavailable(Self.self)
    }
    /// Evaluation.
    public func evaluation(on testingData: MLSoundClassifier.DataSource) -> MLClassifierMetrics {
        .init(error: unavailable("Evaluating \(Self.self)"))
    }
    /// Evaluation.
    @available(macOS, introduced: 10.15, deprecated: 11.0, message: "Use DataSource.filesByLabel to provide dictionary testing data instead.")
    @available(iOS, introduced: 15.0, deprecated: 16.0, message: "Use DataSource.filesByLabel to provide dictionary testing data instead.")
    @available(tvOS, unavailable)
    public func evaluation(on testingData: [String : [URL]]) -> MLClassifierMetrics {
        .init(error: unavailable("Evaluating \(Self.self)"))
    }
    /// Write.
    public func write(to fileURL: URL, metadata: MLModelMetadata? = nil) throws {
        throw unavailable("Exporting \(Self.self)")
    }
    /// Write.
    public func write(toFile path: String, metadata: MLModelMetadata? = nil) throws {
        throw unavailable("Exporting \(Self.self)")
    }
    /// Predictions.
    public func predictions(from audioFiles: [URL]) throws -> [String] {
        throw unavailable("Running \(Self.self)")
    }
    /// Predictions.
    @available(macOS 12.0, iOS 15.0, *)
    @available(tvOS, unavailable)
    public func predictions(from audioFiles: [URL], overlapFactor: Double, predictionTimeWindowSize: TimeInterval) throws -> [String] {
        throw unavailable("Running \(Self.self)")
    }
}

@available(macOS 10.15, iOS 15.0, *)
@available(tvOS, unavailable)
extension MLSoundClassifier : CustomStringConvertible {
    /// The description.
    public var description: String {
        get {
            "\(Self.self): not trained. \(trainingUnavailable(Self.self).failureReason ?? "")"
        }
    }
}

@available(macOS 10.15, iOS 15.0, *)
@available(tvOS, unavailable)
extension MLSoundClassifier : CustomDebugStringConvertible {
    /// The debug description.
    public var debugDescription: String {
        get {
            "\(Self.self): not trained. \(trainingUnavailable(Self.self).failureReason ?? "")"
        }
    }
}

@available(macOS 10.15, iOS 15.0, *)
@available(tvOS, unavailable)
extension MLSoundClassifier : CustomPlaygroundDisplayConvertible {
    /// The playground description.
    public var playgroundDescription: Any {
        get {
            description
        }
    }
}

@available(macOS 12.0, iOS 15.0, *)
@available(tvOS, unavailable)
extension MLSoundClassifier.ModelParameters.FeaturePrintType : Hashable {}
