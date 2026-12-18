// MLImageClassifier: its parameters, data sources and options, which work,
// and its training, prediction and export, which need Apple's private
// engine and throw MLCreateError.generic saying so (see README.md). Its
// instance members are never reached: no instance can be made.

import CoreGraphics
import CoreML
import Foundation

extension MLImageClassifier {
    /// A feature extractor type enumeration.
    @available(macOS 10.14, iOS 15.0, *)
    @available(tvOS, unavailable)
    public enum FeatureExtractorType : Sendable {
        /// The scene print case.
        case scenePrint(revision: Int?)
        /// The custom case.
        @available(macOS 10.15, iOS 15.0, *)
        @available(tvOS, unavailable)
        case custom(MLImageClassifier.CustomFeatureExtractor)
    }
    /// A custom feature extractor.
    @available(macOS 10.15, iOS 15.0, *)
    @available(tvOS, unavailable)
    public struct CustomFeatureExtractor : Sendable {
        /// The model path.
        public var modelPath: URL
        /// The output name.
        public var outputName: String?
        /// Creates an instance from the given values.
        public init(modelPath: URL, outputName: String? = nil) {
            self.modelPath = modelPath
            self.outputName = outputName
        }
    }
}

@available(macOS 10.14, iOS 15.0, *)
@available(tvOS, unavailable)
extension MLImageClassifier.FeatureExtractorType : CustomStringConvertible, CustomDebugStringConvertible, CustomPlaygroundDisplayConvertible {
    /// The description.
    public var description: String {
        get {
            switch self {
            case .scenePrint(let v0): return "scenePrint(\(String(describing: v0)))"
            case .custom(let v0): return "custom(\(String(describing: v0)))"
            }
        }
    }
    /// The debug description.
    public var debugDescription: String {
        get {
            switch self {
            case .scenePrint(let v0): return "scenePrint(\(String(describing: v0)))"
            case .custom(let v0): return "custom(\(String(describing: v0)))"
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

extension MLImageClassifier.ModelParameters {
    /// A validation data enumeration.
    @available(macOS 10.15, iOS 15.0, *)
    @available(tvOS, unavailable)
    public enum ValidationData : Sendable {
        /// The split case.
        case split(strategy: MLSplitStrategy)
        /// The data source case.
        case dataSource(MLImageClassifier.DataSource)
        /// The dictionary case.
        @available(macOS, introduced: 10.15, deprecated: 11.0, message: "Use DataSource.filesByLabel to provide dictionary validation data instead.")
        @available(iOS, introduced: 15.0, deprecated: 16.0, message: "Use DataSource.filesByLabel to provide dictionary validation data instead.")
        @available(tvOS, unavailable)
        case dictionary([String : [URL]])
        /// The none case.
        case none
    }
}

@available(macOS 10.14, iOS 15.0, *)
@available(tvOS, unavailable)
extension MLImageClassifier {
    /// A model parameters.
    public struct ModelParameters {
        /// The max iterations.
        public var maxIterations: Int
        /// The augmentation options.
        public var augmentationOptions: MLImageClassifier.ImageAugmentationOptions
        /// The algorithm.
        @available(macOS 11.0, iOS 15.0, *)
        @available(tvOS, unavailable)
        public var algorithm: MLImageClassifier.ModelParameters.ModelAlgorithmType {
            get {
                _algorithm
            }
            set {
                _algorithm = newValue
            }
        }
        /// The validation data.
        @available(macOS, introduced: 10.14, deprecated: 10.15, message: "Use the validation property instead.")
        @available(iOS, introduced: 15.0, deprecated: 16.0, message: "Use the validation property instead.")
        @available(tvOS, unavailable)
        public var validationData: [String : [URL]]? {
            get {
                switch validation {
                case .dictionary(let files): return files
                case .dataSource(let source): return try? source.labeledImages()
                default: return nil
                }
            }
            set {
                validation = newValue.map { .dictionary($0) } ?? .none
            }
        }
        /// The validation.
        @available(macOS 10.15, iOS 15.0, *)
        @available(tvOS, unavailable)
        public var validation: MLImageClassifier.ModelParameters.ValidationData {
            get {
                _validation
            }
            set {
                _validation = newValue
            }
        }
        /// The feature extractor.
        @available(macOS, introduced: 10.14, deprecated: 11.0, message: "Use featureExtractor in ModelAlgorithmType instead.")
        @available(iOS, introduced: 15.0, deprecated: 16.0, message: "Use featureExtractor in ModelAlgorithmType instead.")
        @available(tvOS, unavailable)
        public var featureExtractor: MLImageClassifier.FeatureExtractorType {
            get {
                if case .transferLearning(let featureExtractor, _) = algorithm { return featureExtractor }
                return .scenePrint(revision: 1)
            }
            set {
                if case .transferLearning(_, let classifier) = algorithm {
                    algorithm = .transferLearning(featureExtractor: newValue, classifier: classifier)
                }
            }
        }
        /// Creates an instance from the given values.
        @available(macOS 11.0, iOS 15.0, *)
        @available(tvOS, unavailable)
        public init(validation: MLImageClassifier.ModelParameters.ValidationData = __Defaults.validation, maxIterations: Int = __Defaults.maximumIterations, augmentation: MLImageClassifier.ImageAugmentationOptions, algorithm: MLImageClassifier.ModelParameters.ModelAlgorithmType = __Defaults.algorithm) {
            self.maxIterations = maxIterations
            self.augmentationOptions = augmentation
            self.validation = validation
            self.algorithm = algorithm
        }
        /// Creates an instance from the given values.
        @available(macOS, introduced: 10.15, deprecated: 11.0, message: "Use featureExtractor in ModelAlgorithm Type instead.")
        @available(iOS, introduced: 15.0, deprecated: 16.0, message: "Use featureExtractor in ModelAlgorithm Type instead.")
        @available(tvOS, unavailable)
        public init(featureExtractor: MLImageClassifier.FeatureExtractorType = .scenePrint(revision: 1), validation: MLImageClassifier.ModelParameters.ValidationData = .split(strategy: .automatic), maxIterations: Int = 25, augmentationOptions: MLImageClassifier.ImageAugmentationOptions = []) {
            self.maxIterations = maxIterations
            self.augmentationOptions = augmentationOptions
            self.featureExtractor = featureExtractor
            self.validation = validation
        }
        /// Creates an instance from the given values.
        @available(macOS, introduced: 10.14, deprecated: 10.15, message: "Use the validation property instead.")
        @available(iOS, introduced: 15.0, deprecated: 16.0, message: "Use the validation property instead.")
        @available(tvOS, unavailable)
        public init(featureExtractor: MLImageClassifier.FeatureExtractorType = .scenePrint(revision: 1), validationData: [String : [URL]]?, maxIterations: Int = 25, augmentationOptions: MLImageClassifier.ImageAugmentationOptions = []) {
            self.maxIterations = maxIterations
            self.augmentationOptions = augmentationOptions
            self.featureExtractor = featureExtractor
            self.validationData = validationData
        }
        /// Creates an instance from the given values.
        @available(macOS, introduced: 10.14, deprecated: 10.15, message: "Use the validation property instead.")
        @available(iOS, introduced: 15.0, deprecated: 16.0, message: "Use the validation property instead.")
        @available(tvOS, unavailable)
        public init(featureExtractor: MLImageClassifier.FeatureExtractorType = .scenePrint(revision: 1), validationData: MLImageClassifier.DataSource, maxIterations: Int = 25, augmentationOptions: MLImageClassifier.ImageAugmentationOptions = []) {
            self.maxIterations = maxIterations
            self.augmentationOptions = augmentationOptions
            self.featureExtractor = featureExtractor
            self.validation = .dataSource(validationData)
        }
        var _algorithm: MLImageClassifier.ModelParameters.ModelAlgorithmType = .transferLearning(featureExtractor: .scenePrint(revision: 1), classifier: .logisticRegressor)
        var _validation: MLImageClassifier.ModelParameters.ValidationData = .split(strategy: .automatic)
    }
}

@available(*, unavailable)
extension MLImageClassifier.ModelParameters : Sendable {
}

@available(macOS 10.14, iOS 15.0, *)
@available(tvOS, unavailable)
extension MLImageClassifier.ModelParameters : CustomStringConvertible, CustomDebugStringConvertible, CustomPlaygroundDisplayConvertible {
    /// The description.
    public var description: String {
        get {
            "ModelParameters(maxIterations: \(String(describing: maxIterations)), augmentationOptions: \(String(describing: augmentationOptions)), algorithm: \(String(describing: algorithm)), validationData: \(String(describing: validationData)), validation: \(String(describing: validation)), featureExtractor: \(String(describing: featureExtractor)))"
        }
    }
    /// The debug description.
    public var debugDescription: String {
        get {
            "ModelParameters(maxIterations: \(String(describing: maxIterations)), augmentationOptions: \(String(describing: augmentationOptions)), algorithm: \(String(describing: algorithm)), validationData: \(String(describing: validationData)), validation: \(String(describing: validation)), featureExtractor: \(String(describing: featureExtractor)))"
        }
    }
    /// The playground description.
    public var playgroundDescription: Any {
        get {
            description
        }
    }
}

extension MLImageClassifier {
    /// Write.
    @available(macOS 10.14, iOS 15.0, *)
    @available(tvOS, unavailable)
    public func write(to fileURL: URL, metadata: MLModelMetadata? = nil) throws {
        throw unavailable("Exporting \(Self.self)")
    }
    /// Write.
    @available(macOS 10.14, iOS 15.0, *)
    @available(tvOS, unavailable)
    public func write(toFile path: String, metadata: MLModelMetadata? = nil) throws {
        throw unavailable("Exporting \(Self.self)")
    }
}

@available(macOS 10.14, iOS 15.0, *)
@available(tvOS, unavailable)
extension MLImageClassifier {
    /// An image augmentation options.
    public struct ImageAugmentationOptions : OptionSet, Sendable {
        /// The raw value.
        public let rawValue: Int
        /// The blur.
        public static var blur: MLImageClassifier.ImageAugmentationOptions { MLImageClassifier.ImageAugmentationOptions(rawValue: 1 << 0) }
        /// The flip.
        public static var flip: MLImageClassifier.ImageAugmentationOptions { MLImageClassifier.ImageAugmentationOptions(rawValue: 1 << 1) }
        /// The exposure.
        public static var exposure: MLImageClassifier.ImageAugmentationOptions { MLImageClassifier.ImageAugmentationOptions(rawValue: 1 << 2) }
        /// The noise.
        public static var noise: MLImageClassifier.ImageAugmentationOptions { MLImageClassifier.ImageAugmentationOptions(rawValue: 1 << 3) }
        /// The rotation.
        public static var rotation: MLImageClassifier.ImageAugmentationOptions { MLImageClassifier.ImageAugmentationOptions(rawValue: 1 << 4) }
        /// The crop.
        public static var crop: MLImageClassifier.ImageAugmentationOptions { MLImageClassifier.ImageAugmentationOptions(rawValue: 1 << 5) }
        /// Creates an instance from the given values.
        public init(rawValue: Int) {
            self.rawValue = rawValue
        }
        /// An alias for the array literal element type.
        @available(macOS 10.14, iOS 15.0, *)
        @available(tvOS, unavailable)
        public typealias ArrayLiteralElement = MLImageClassifier.ImageAugmentationOptions
        /// An alias for the element type.
        @available(macOS 10.14, iOS 15.0, *)
        @available(tvOS, unavailable)
        public typealias Element = MLImageClassifier.ImageAugmentationOptions
        /// An alias for the raw value type.
        @available(macOS 10.14, iOS 15.0, *)
        @available(tvOS, unavailable)
        public typealias RawValue = Int
    }
}

/// An image classifier.
@available(macOS 10.14, iOS 15.0, *)
@available(tvOS, unavailable)
public struct MLImageClassifier : @unchecked Sendable {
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
    public let modelParameters: MLImageClassifier.ModelParameters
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
    @available(macOS 11.0, iOS 15.0, *)
    @available(tvOS, unavailable)
    public init(trainingData: MLImageClassifier.DataSource, parameters: MLImageClassifier.ModelParameters = ModelParameters( validation: .split(strategy: .automatic), augmentation: [], algorithm: .transferLearning( featureExtractor: .scenePrint(revision: 1), classifier: .logisticRegressor ) )) throws {
        throw trainingUnavailable(Self.self)
    }
    /// Creates an instance from the given values.
    @available(macOS, introduced: 10.14, deprecated: 11.0, message: "Use DataSource.filesByLabel to provide dictionary training data instead.")
    @available(iOS, introduced: 15.0, deprecated: 16.0, message: "Use DataSource.filesByLabel to provide dictionary training data instead.")
    @available(tvOS, unavailable)
    public init(trainingData: [String : [URL]], parameters: MLImageClassifier.ModelParameters = ModelParameters(validationData: nil)) throws {
        throw trainingUnavailable(Self.self)
    }
}

@available(macOS 10.14, iOS 15.0, *)
@available(tvOS, unavailable)
extension MLImageClassifier : CustomStringConvertible {
    /// The description.
    public var description: String {
        get {
            "\(Self.self): not trained. \(trainingUnavailable(Self.self).failureReason ?? "")"
        }
    }
}

@available(macOS 10.14, iOS 15.0, *)
@available(tvOS, unavailable)
extension MLImageClassifier : CustomDebugStringConvertible {
    /// The debug description.
    public var debugDescription: String {
        get {
            "\(Self.self): not trained. \(trainingUnavailable(Self.self).failureReason ?? "")"
        }
    }
}

@available(macOS 10.14, iOS 15.0, *)
@available(tvOS, unavailable)
extension MLImageClassifier : CustomPlaygroundDisplayConvertible {
    /// The playground description.
    public var playgroundDescription: Any {
        get {
            description
        }
    }
}

extension MLImageClassifier {
    /// Evaluation.
    @available(macOS 10.14, iOS 15.0, *)
    @available(tvOS, unavailable)
    public func evaluation(on labeledImages: MLImageClassifier.DataSource) -> MLClassifierMetrics {
        .init(error: unavailable("Evaluating \(Self.self)"))
    }
    /// Evaluation.
    @available(macOS, introduced: 10.14, deprecated: 11.0, message: "Use DataSource.filesByLabel to provide dictionary training data instead.")
    @available(iOS, introduced: 15.0, deprecated: 16.0, message: "Use DataSource.filesByLabel to provide dictionary training data instead.")
    @available(tvOS, unavailable)
    public func evaluation(on labeledImages: [String : [URL]]) -> MLClassifierMetrics {
        .init(error: unavailable("Evaluating \(Self.self)"))
    }
}

extension MLImageClassifier {
    /// Prediction.
    @available(macOS 10.14, iOS 15.0, *)
    @available(tvOS, unavailable)
    public func prediction(from image: CGImage) throws -> String {
        throw unavailable("Running \(Self.self)")
    }
    /// Prediction.
    @available(macOS 10.14, iOS 15.0, *)
    @available(tvOS, unavailable)
    public func prediction(from image: URL) throws -> String {
        throw unavailable("Running \(Self.self)")
    }
    /// Predictions.
    @available(macOS 10.14, iOS 15.0, *)
    @available(tvOS, unavailable)
    public func predictions(from images: [URL]) throws -> [String] {
        throw unavailable("Running \(Self.self)")
    }
}

@available(macOS 11.0, iOS 15.0, *)
@available(tvOS, unavailable)
extension MLImageClassifier {
    /// A defaults.
    @available(macOS 11.0, iOS 15.0, *)
    @available(tvOS, unavailable)
    public struct __Defaults {
        /// The batch size.
        public static var batchSize: Int { 64 }
        /// The maximum iterations.
        public static var maximumIterations: Int { 25 }
        /// The validation.
        public static var validation: MLImageClassifier.ModelParameters.ValidationData { .split(strategy: .automatic) }
        /// The augmentation options.
        public static var augmentationOptions: MLImageClassifier.ImageAugmentationOptions { [] }
        /// The classifier.
        public static var classifier: MLImageClassifier.ModelParameters.ClassifierType { .logisticRegressor }
        /// The algorithm.
        public static var algorithm: MLImageClassifier.ModelParameters.ModelAlgorithmType { .transferLearning(featureExtractor: .scenePrint(revision: 1), classifier: .logisticRegressor) }
        /// The feature column name.
        public static var featureColumnName: String { "features" }
        /// The label column name.
        public static var labelColumnName: String { "label" }
    }
}

extension MLImageClassifier.ModelParameters {
    /// A classifier type enumeration.
    @available(macOS 11.0, iOS 15.0, *)
    @available(tvOS, unavailable)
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

@available(macOS 10.14, iOS 15.0, *)
@available(tvOS, unavailable)
extension MLImageClassifier {
    /// A data source enumeration.
    public enum DataSource : Sendable {
        /// The labeled directories case.
        case labeledDirectories(at: URL)
        /// The labeled files case.
        case labeledFiles(at: URL)
        /// The files by label case.
        @available(macOS 11.0, iOS 15.0, *)
        @available(tvOS, unavailable)
        case filesByLabel([String : [URL]])
        /// Labeled images.
        public func labeledImages() throws -> [String : [URL]] {
            try gatherLabeledImages()
        }
        /// Stratified split.
        public func stratifiedSplit(proportions: [Double], seed: Int = timestampSeed()) throws -> [[String : [URL]]] {
            var generator = SeededGenerator(seed: seed)
            return try stratifiedSplit(proportions: proportions, generator: &generator)
        }
        /// Stratified split.
        public func stratifiedSplit<RNG>(proportions: [Double], generator: inout RNG) throws -> [[String : [URL]]] where RNG : RandomNumberGenerator {
            Examples.split(try gatherLabeledImages(), proportions: proportions, generator: &generator)
        }
    }
}

extension MLImageClassifier {
    /// Creates an instance from the given values.
    @available(macOS 11.0, iOS 15.0, *)
    @available(tvOS, unavailable)
    public init(checkpoint: MLCheckpoint) throws {
        throw trainingUnavailable(Self.self)
    }
    /// Train.
    @available(macOS 11.0, iOS 15.0, *)
    @available(tvOS, unavailable)
    public static func train(trainingData: MLImageClassifier.DataSource, parameters: MLImageClassifier.ModelParameters = ModelParameters( validation: .split(strategy: .automatic), augmentation: [], algorithm: .transferLearning( featureExtractor: .scenePrint(revision: 1), classifier: .logisticRegressor ) ), sessionParameters: MLTrainingSessionParameters = _defaultSessionParameters) throws -> MLJob<MLImageClassifier> {
        throw trainingUnavailable(Self.self)
    }
    /// Make training session.
    @available(macOS 11.0, iOS 15.0, *)
    @available(tvOS, unavailable)
    public static func makeTrainingSession(trainingData: MLImageClassifier.DataSource, parameters: MLImageClassifier.ModelParameters = ModelParameters( validation: .split(strategy: .automatic), augmentation: [], algorithm: .transferLearning( featureExtractor: .scenePrint(revision: 1), classifier: .logisticRegressor ) ), sessionParameters: MLTrainingSessionParameters = _defaultSessionParameters) throws -> MLTrainingSession<MLImageClassifier> {
        throw trainingUnavailable(Self.self)
    }
    /// Restore training session.
    @available(macOS 11.0, iOS 15.0, *)
    @available(tvOS, unavailable)
    public static func restoreTrainingSession(sessionParameters: MLTrainingSessionParameters) throws -> MLTrainingSession<MLImageClassifier> {
        throw trainingUnavailable(Self.self)
    }
    /// Resume.
    @available(macOS 11.0, iOS 15.0, *)
    @available(tvOS, unavailable)
    public static func resume(_ session: MLTrainingSession<MLImageClassifier>) throws -> MLJob<MLImageClassifier> {
        throw trainingUnavailable(Self.self)
    }
}

extension MLImageClassifier.ModelParameters {
    /// A model algorithm type enumeration.
    @available(macOS 11.0, iOS 15.0, *)
    @available(tvOS, unavailable)
    public enum ModelAlgorithmType : CustomStringConvertible, Sendable {
        /// The transfer learning, classifier: ml image classifier.model parameters.classifier type) case.
        case transferLearning(featureExtractor: MLImageClassifier.FeatureExtractorType, classifier: MLImageClassifier.ModelParameters.ClassifierType)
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
