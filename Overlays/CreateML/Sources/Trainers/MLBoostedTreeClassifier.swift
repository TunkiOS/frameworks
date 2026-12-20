// MLBoostedTreeClassifier: its parameters, data sources and options, which work,
// and its training, prediction and export, which need Apple's private
// engine and throw MLCreateError.generic saying so (see README.md). Its
// instance members are never reached: no instance can be made.

import CoreML
import Foundation
import TabularData

extension MLBoostedTreeClassifier.ModelParameters {
    /// A validation data enumeration.
    @available(macOS 10.15, iOS 15.0, tvOS 16.0, *)
    public enum ValidationData {
        /// The split case.
        case split(strategy: MLSplitStrategy)
        /// The table case.
        @available(macOS, introduced: 10.15, deprecated: 14.0)
        @available(iOS, introduced: 15.0, deprecated: 17.0)
        @available(tvOS, introduced: 16.0, deprecated: 17.0)
        case table(MLDataTable)
        /// The data frame case.
        @available(macOS 12.0, iOS 15.0, tvOS 16.0, *)
        case dataFrame(DataFrame)
        /// The none case.
        case none
    }
}

@available(*, unavailable)
extension MLBoostedTreeClassifier.ModelParameters.ValidationData : Sendable {
}

extension MLBoostedTreeClassifier {
    /// A model parameters.
    @available(macOS 10.14, iOS 15.0, tvOS 16.0, *)
    public struct ModelParameters {
        /// The validation data.
        @available(macOS, introduced: 10.14, deprecated: 10.15, message: "Use the validation property instead.")
        @available(iOS, introduced: 15.0, deprecated: 16.0, message: "Use the validation property instead.")
        @available(tvOS, unavailable)
        public var validationData: MLDataTable? {
            get {
                if case .table(let table) = validation { return table }
                return nil
            }
            set {
                validation = newValue.map { .table($0) } ?? .none
            }
        }
        /// The validation.
        @available(macOS 10.15, iOS 15.0, tvOS 16.0, *)
        public var validation: MLBoostedTreeClassifier.ModelParameters.ValidationData {
            get {
                _validation
            }
            set {
                _validation = newValue
            }
        }
        /// The max depth.
        public var maxDepth: Int
        /// The max iterations.
        public var maxIterations: Int
        /// The min loss reduction.
        public var minLossReduction: Double
        /// The min child weight.
        public var minChildWeight: Double
        /// The random seed.
        public var randomSeed: Int
        /// The step size.
        public var stepSize: Double
        /// The early stopping rounds.
        public var earlyStoppingRounds: Int?
        /// The row subsample.
        public var rowSubsample: Double
        /// The column subsample.
        public var columnSubsample: Double
        /// Creates an instance from the given values.
        @available(macOS 10.15, iOS 15.0, tvOS 16.0, *)
        public init(validation: MLBoostedTreeClassifier.ModelParameters.ValidationData = .split(strategy: .automatic), maxDepth: Int = 6, maxIterations: Int = 10, minLossReduction: Double = 0, minChildWeight: Double = 0.1, randomSeed: Int = 42, stepSize: Double = 0.3, earlyStoppingRounds: Int? = nil, rowSubsample: Double = 1.0, columnSubsample: Double = 1.0) {
            self.maxDepth = maxDepth
            self.maxIterations = maxIterations
            self.minLossReduction = minLossReduction
            self.minChildWeight = minChildWeight
            self.randomSeed = randomSeed
            self.stepSize = stepSize
            self.earlyStoppingRounds = earlyStoppingRounds
            self.rowSubsample = rowSubsample
            self.columnSubsample = columnSubsample
            self.validation = validation
        }
        /// Creates an instance from the given values.
        @available(macOS, introduced: 10.14, deprecated: 10.15, message: "Use the validation property instead.")
        @available(iOS, introduced: 15.0, deprecated: 16.0, message: "Use the validation property instead.")
        @available(tvOS, unavailable)
        public init(validationData: MLDataTable?, maxDepth: Int = 6, maxIterations: Int = 10, minLossReduction: Double = 0, minChildWeight: Double = 0.1, randomSeed: Int = 42, stepSize: Double = 0.3, earlyStoppingRounds: Int? = nil, rowSubsample: Double = 1.0, columnSubsample: Double = 1.0) {
            self.maxDepth = maxDepth
            self.maxIterations = maxIterations
            self.minLossReduction = minLossReduction
            self.minChildWeight = minChildWeight
            self.randomSeed = randomSeed
            self.stepSize = stepSize
            self.earlyStoppingRounds = earlyStoppingRounds
            self.rowSubsample = rowSubsample
            self.columnSubsample = columnSubsample
            self.validationData = validationData
        }
        var _validation: MLBoostedTreeClassifier.ModelParameters.ValidationData = .split(strategy: .automatic)
    }
}

@available(*, unavailable)
extension MLBoostedTreeClassifier.ModelParameters : Sendable {
}

@available(macOS 10.14, iOS 15.0, tvOS 16.0, *)
extension MLBoostedTreeClassifier.ModelParameters : CustomStringConvertible, CustomDebugStringConvertible, CustomPlaygroundDisplayConvertible {
    /// The description.
    public var description: String {
        get {
            "ModelParameters(maxDepth: \(String(describing: maxDepth)), maxIterations: \(String(describing: maxIterations)), minLossReduction: \(String(describing: minLossReduction)), minChildWeight: \(String(describing: minChildWeight)), randomSeed: \(String(describing: randomSeed)), stepSize: \(String(describing: stepSize)), earlyStoppingRounds: \(String(describing: earlyStoppingRounds)), rowSubsample: \(String(describing: rowSubsample)), columnSubsample: \(String(describing: columnSubsample)), validation: \(String(describing: validation)))"
        }
    }
    /// The debug description.
    public var debugDescription: String {
        get {
            "ModelParameters(maxDepth: \(String(describing: maxDepth)), maxIterations: \(String(describing: maxIterations)), minLossReduction: \(String(describing: minLossReduction)), minChildWeight: \(String(describing: minChildWeight)), randomSeed: \(String(describing: randomSeed)), stepSize: \(String(describing: stepSize)), earlyStoppingRounds: \(String(describing: earlyStoppingRounds)), rowSubsample: \(String(describing: rowSubsample)), columnSubsample: \(String(describing: columnSubsample)), validation: \(String(describing: validation)))"
        }
    }
    /// The playground description.
    public var playgroundDescription: Any {
        get {
            description
        }
    }
}

/// A boosted tree classifier.
@available(macOS 10.14, iOS 15.0, tvOS 16.0, *)
public struct MLBoostedTreeClassifier : @unchecked Sendable {
    /// The model.
    public var model: MLModel {
        get {
            unreachableTrainer(Self.self)
        }
        set {
            _ = newValue
        }
    }
    /// The target column.
    public var targetColumn: String
    /// The feature columns.
    public var featureColumns: [String]
    /// The model parameters.
    public let modelParameters: MLBoostedTreeClassifier.ModelParameters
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
    /// The default session parameters.
    @available(macOS 12.0, iOS 15.0, tvOS 16.0, *)
    public static var _defaultSessionParameters: MLTrainingSessionParameters { MLTrainingSessionParameters() }
    /// Creates an instance from the given values.
    @available(macOS 12.0, iOS 15.0, tvOS 16.0, *)
    public init(trainingData: DataFrame, targetColumn: String, featureColumns: [String]? = nil, parameters: MLBoostedTreeClassifier.ModelParameters = ModelParameters(validation: .split(strategy: .automatic))) throws {
        throw trainingUnavailable(Self.self)
    }
    /// Creates an instance from the given values.
    @available(macOS, introduced: 10.14, deprecated: 13.0, message: "Use DataFrame instead of MLDataTable when initializing.")
    @available(iOS, introduced: 15.0, deprecated: 16.0, message: "Use DataFrame instead of MLDataTable when initializing.")
    @available(tvOS, unavailable)
    public init(trainingData: MLDataTable, targetColumn: String, featureColumns: [String]? = nil, parameters: MLBoostedTreeClassifier.ModelParameters = ModelParameters(validationData: nil)) throws {
        throw trainingUnavailable(Self.self)
    }
    /// Creates an instance from the given values.
    @available(macOS 12.0, iOS 15.0, tvOS 16.0, *)
    public init(checkpoint: MLCheckpoint) throws {
        throw trainingUnavailable(Self.self)
    }
    /// Train.
    @available(macOS, introduced: 12.0, deprecated: 14.0)
    @available(iOS, introduced: 15.0, deprecated: 17.0)
    @available(tvOS, introduced: 16.0, deprecated: 17.0)
    public static func train(trainingData: MLDataTable, targetColumn: String, featureColumns: [String]? = nil, parameters: MLBoostedTreeClassifier.ModelParameters = ModelParameters(), sessionParameters: MLTrainingSessionParameters = _defaultSessionParameters) throws -> MLJob<MLBoostedTreeClassifier> {
        throw trainingUnavailable(Self.self)
    }
    /// Train.
    @available(macOS 12.0, iOS 15.0, tvOS 16.0, *)
    public static func train(trainingData: DataFrame, targetColumn: String, featureColumns: [String]? = nil, parameters: MLBoostedTreeClassifier.ModelParameters = ModelParameters(), sessionParameters: MLTrainingSessionParameters = _defaultSessionParameters) throws -> MLJob<MLBoostedTreeClassifier> {
        throw trainingUnavailable(Self.self)
    }
    /// Make training session.
    @available(macOS, introduced: 12.0, deprecated: 14.0)
    @available(iOS, introduced: 15.0, deprecated: 17.0)
    @available(tvOS, introduced: 16.0, deprecated: 17.0)
    public static func makeTrainingSession(trainingData: MLDataTable, targetColumn: String, featureColumns: [String]? = nil, parameters: MLBoostedTreeClassifier.ModelParameters = .init(), sessionParameters: MLTrainingSessionParameters = _defaultSessionParameters) throws -> MLTrainingSession<MLBoostedTreeClassifier> {
        throw trainingUnavailable(Self.self)
    }
    /// Make training session.
    @available(macOS 12.0, iOS 15.0, tvOS 16.0, *)
    public static func makeTrainingSession(trainingData: DataFrame, targetColumn: String, featureColumns: [String]? = nil, parameters: MLBoostedTreeClassifier.ModelParameters = .init(), sessionParameters: MLTrainingSessionParameters = _defaultSessionParameters) throws -> MLTrainingSession<MLBoostedTreeClassifier> {
        throw trainingUnavailable(Self.self)
    }
    /// Restore training session.
    @available(macOS 12.0, iOS 15.0, tvOS 16.0, *)
    public static func restoreTrainingSession(sessionParameters: MLTrainingSessionParameters) throws -> MLTrainingSession<MLBoostedTreeClassifier> {
        throw trainingUnavailable(Self.self)
    }
    /// Resume.
    @available(macOS 12.0, iOS 15.0, tvOS 16.0, *)
    public static func resume(_ session: MLTrainingSession<MLBoostedTreeClassifier>) throws -> MLJob<MLBoostedTreeClassifier> {
        throw trainingUnavailable(Self.self)
    }
    /// Predictions.
    @available(macOS 12.0, iOS 15.0, tvOS 16.0, *)
    public func predictions(from data: DataFrame) throws -> AnyColumn {
        throw unavailable("Running \(Self.self)")
    }
    /// Predictions.
    @available(macOS, introduced: 10.14, deprecated: 13.0, message: "Use DataFrame instead of MLDataTable.")
    @available(iOS, introduced: 15.0, deprecated: 16.0, message: "Use DataFrame instead of MLDataTable.")
    @available(tvOS, unavailable)
    public func predictions(from data: MLDataTable) throws -> MLUntypedColumn {
        throw unavailable("Running \(Self.self)")
    }
    /// Evaluation.
    @available(macOS 12.0, iOS 15.0, tvOS 16.0, *)
    public func evaluation(on labeledData: DataFrame) -> MLClassifierMetrics {
        .init(error: unavailable("Evaluating \(Self.self)"))
    }
    /// Evaluation.
    @available(macOS, introduced: 10.14, deprecated: 13.0, message: "Use DataFrame instead of MLDataTable.")
    @available(iOS, introduced: 15.0, deprecated: 16.0, message: "Use DataFrame instead of MLDataTable.")
    @available(tvOS, unavailable)
    public func evaluation(on labeledData: MLDataTable) -> MLClassifierMetrics {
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
}

@available(macOS 10.14, iOS 15.0, tvOS 16.0, *)
extension MLBoostedTreeClassifier : CustomStringConvertible, CustomDebugStringConvertible, CustomPlaygroundDisplayConvertible {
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
