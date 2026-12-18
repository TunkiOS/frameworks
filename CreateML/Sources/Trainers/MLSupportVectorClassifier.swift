// MLSupportVectorClassifier: its parameters, data sources and options, which work,
// and its training, prediction and export, which need Apple's private
// engine and throw MLCreateError.generic saying so (see README.md). Its
// instance members are never reached: no instance can be made.

import CoreML
import Foundation
import TabularData

@available(macOS, introduced: 10.14, deprecated: 14.0)
@available(iOS, unavailable)
@available(tvOS, unavailable)
extension MLSupportVectorClassifier {
    /// A model parameters.
    @available(macOS, introduced: 10.14, deprecated: 14.0)
    @available(iOS, unavailable)
    @available(tvOS, unavailable)
    public struct ModelParameters {
        /// The max iterations.
        public var maxIterations: Int
        /// The validation data.
        @available(macOS, introduced: 10.14, deprecated: 10.15, message: "Use the validation property instead.")
        @available(iOS, unavailable)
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
        @available(macOS, introduced: 10.15, deprecated: 14.0)
        @available(iOS, unavailable)
        @available(tvOS, unavailable)
        public var validation: MLSupportVectorClassifier.ModelParameters.ValidationData {
            get {
                _validation
            }
            set {
                _validation = newValue
            }
        }
        /// The penalty.
        public var penalty: Double
        /// The convergence threshold.
        public var convergenceThreshold: Double
        /// The feature rescaling.
        public var featureRescaling: Bool
        /// Creates an instance from the given values.
        @available(macOS, introduced: 10.15, deprecated: 14.0)
        @available(iOS, unavailable)
        @available(tvOS, unavailable)
        public init(validation: MLSupportVectorClassifier.ModelParameters.ValidationData = .split(strategy: .automatic), maxIterations: Int = 11, penalty: Double = 1.0, convergenceThreshold: Double = 0.01, featureRescaling: Bool = true) {
            self.maxIterations = maxIterations
            self.penalty = penalty
            self.convergenceThreshold = convergenceThreshold
            self.featureRescaling = featureRescaling
            self.validation = validation
        }
        /// Creates an instance from the given values.
        @available(macOS, introduced: 10.14, deprecated: 10.15, message: "Use the validation property instead.")
        @available(iOS, unavailable)
        @available(tvOS, unavailable)
        public init(validationData: MLDataTable?, maxIterations: Int = 11, penalty: Double = 1.0, convergenceThreshold: Double = 0.01, featureRescaling: Bool = true) {
            self.maxIterations = maxIterations
            self.penalty = penalty
            self.convergenceThreshold = convergenceThreshold
            self.featureRescaling = featureRescaling
            self.validationData = validationData
        }
        var _validation: MLSupportVectorClassifier.ModelParameters.ValidationData = .split(strategy: .automatic)
    }
}

@available(*, unavailable)
extension MLSupportVectorClassifier.ModelParameters : Sendable {
}

@available(macOS, introduced: 10.14, deprecated: 14.0)
@available(iOS, unavailable)
@available(tvOS, unavailable)
extension MLSupportVectorClassifier.ModelParameters : CustomStringConvertible, CustomDebugStringConvertible, CustomPlaygroundDisplayConvertible {
    /// The description.
    public var description: String {
        get {
            "ModelParameters(maxIterations: \(String(describing: maxIterations)), penalty: \(String(describing: penalty)), convergenceThreshold: \(String(describing: convergenceThreshold)), featureRescaling: \(String(describing: featureRescaling)), validation: \(String(describing: validation)))"
        }
    }
    /// The debug description.
    public var debugDescription: String {
        get {
            "ModelParameters(maxIterations: \(String(describing: maxIterations)), penalty: \(String(describing: penalty)), convergenceThreshold: \(String(describing: convergenceThreshold)), featureRescaling: \(String(describing: featureRescaling)), validation: \(String(describing: validation)))"
        }
    }
    /// The playground description.
    public var playgroundDescription: Any {
        get {
            description
        }
    }
}

/// A support vector classifier.
@available(macOS, introduced: 10.14, deprecated: 14.0)
@available(iOS, unavailable)
@available(tvOS, unavailable)
public struct MLSupportVectorClassifier : @unchecked Sendable {
    /// The model.
    public var model: MLModel
    /// The target column.
    public var targetColumn: String
    /// The feature columns.
    public var featureColumns: [String]
    /// The model parameters.
    public let modelParameters: MLSupportVectorClassifier.ModelParameters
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
    @available(macOS, introduced: 12.0, deprecated: 14.0)
    @available(iOS, unavailable)
    @available(tvOS, unavailable)
    public init(trainingData: DataFrame, targetColumn: String, featureColumns: [String]? = nil, parameters: MLSupportVectorClassifier.ModelParameters = ModelParameters(validation: .split(strategy: .automatic))) throws {
        throw trainingUnavailable(Self.self)
    }
    /// Creates an instance from the given values.
    @available(macOS, introduced: 10.14, deprecated: 13.0, message: "Use DataFrame instead of MLDataTable when initializing.")
    @available(iOS, unavailable)
    @available(tvOS, unavailable)
    public init(trainingData: MLDataTable, targetColumn: String, featureColumns: [String]? = nil, parameters: MLSupportVectorClassifier.ModelParameters = ModelParameters(validationData: nil)) throws {
        throw trainingUnavailable(Self.self)
    }
    /// Predictions.
    @available(macOS, introduced: 12.0, deprecated: 14.0)
    @available(iOS, unavailable)
    @available(tvOS, unavailable)
    public func predictions(from data: DataFrame) throws -> AnyColumn {
        throw unavailable("Running \(Self.self)")
    }
    /// Predictions.
    @available(macOS, introduced: 10.14, deprecated: 13.0, message: "Use DataFrame instead of MLDataTable.")
    @available(iOS, unavailable)
    @available(tvOS, unavailable)
    public func predictions(from data: MLDataTable) throws -> MLUntypedColumn {
        throw unavailable("Running \(Self.self)")
    }
    /// Evaluation.
    @available(macOS, introduced: 12.0, deprecated: 14.0)
    @available(iOS, unavailable)
    @available(tvOS, unavailable)
    public func evaluation(on labeledData: DataFrame) -> MLClassifierMetrics {
        .init(error: unavailable("Evaluating \(Self.self)"))
    }
    /// Evaluation.
    @available(macOS, introduced: 10.14, deprecated: 13.0, message: "Use DataFrame instead of MLDataTable.")
    @available(iOS, unavailable)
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

@available(macOS, introduced: 10.14, deprecated: 14.0)
@available(iOS, unavailable)
@available(tvOS, unavailable)
extension MLSupportVectorClassifier : CustomStringConvertible {
    /// The description.
    public var description: String {
        get {
            "\(Self.self): not trained. \(trainingUnavailable(Self.self).failureReason ?? "")"
        }
    }
}

@available(macOS, introduced: 10.14, deprecated: 14.0)
@available(iOS, unavailable)
@available(tvOS, unavailable)
extension MLSupportVectorClassifier : CustomDebugStringConvertible {
    /// The debug description.
    public var debugDescription: String {
        get {
            "\(Self.self): not trained. \(trainingUnavailable(Self.self).failureReason ?? "")"
        }
    }
}

@available(macOS, introduced: 10.14, deprecated: 14.0)
@available(iOS, unavailable)
@available(tvOS, unavailable)
extension MLSupportVectorClassifier : CustomPlaygroundDisplayConvertible {
    /// The playground description.
    public var playgroundDescription: Any {
        get {
            description
        }
    }
}

@available(macOS, introduced: 10.15, deprecated: 14.0)
@available(iOS, unavailable)
@available(tvOS, unavailable)
extension MLSupportVectorClassifier.ModelParameters {
    /// A validation data enumeration.
    @available(macOS, introduced: 10.15, deprecated: 14.0)
    @available(iOS, unavailable)
    @available(tvOS, unavailable)
    public enum ValidationData {
        /// The split case.
        case split(strategy: MLSplitStrategy)
        /// The table case.
        @available(macOS, introduced: 10.15, deprecated: 14.0)
        @available(iOS, unavailable)
        @available(tvOS, unavailable)
        case table(MLDataTable)
        /// The data frame case.
        @available(macOS 12.0, *)
        case dataFrame(DataFrame)
        /// The none case.
        case none
    }
}

@available(*, unavailable)
extension MLSupportVectorClassifier.ModelParameters.ValidationData : Sendable {
}
