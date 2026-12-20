// MLWordTagger: its parameters, data sources and options, which work,
// and its training, prediction and export, which need Apple's private
// engine and throw MLCreateError.generic saying so (see README.md). Its
// instance members are never reached: no instance can be made.

import CoreML
import Foundation
import NaturalLanguage
import TabularData

@available(macOS 10.14, *)
@available(iOS, unavailable)
@available(tvOS, unavailable)
extension MLWordTagger {
    /// Evaluation.
    public func evaluation(on labeledTokens: [(tokens: [MLWordTagger.Token], labels: [String])]) -> MLWordTaggerMetrics {
        .init(error: unavailable("Evaluating \(Self.self)"))
    }
    /// Evaluation.
    @available(macOS 13.0, *)
    @available(iOS, unavailable)
    @available(tvOS, unavailable)
    public func evaluation(on labeledTokens: DataFrame, tokenColumn: String, labelColumn: String) -> MLWordTaggerMetrics {
        .init(error: unavailable("Evaluating \(Self.self)"))
    }
    /// Evaluation.
    @available(macOS, introduced: 10.14, deprecated: 13.0)
    @available(iOS, unavailable)
    @available(tvOS, unavailable)
    public func evaluation(on labeledTokens: MLDataTable, tokenColumn: String, labelColumn: String) -> MLWordTaggerMetrics {
        .init(error: unavailable("Evaluating \(Self.self)"))
    }
}

/// A word tagger.
@available(macOS 10.14, *)
@available(iOS, unavailable)
@available(tvOS, unavailable)
public struct MLWordTagger : @unchecked Sendable {
    /// An alias for the token type.
    public typealias Token = String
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
    public let modelParameters: MLWordTagger.ModelParameters
    /// The training metrics.
    public let trainingMetrics: MLWordTaggerMetrics
    /// The validation metrics.
    public let validationMetrics: MLWordTaggerMetrics
    /// Creates an instance from the given values.
    @available(macOS 10.15, *)
    @available(iOS, unavailable)
    @available(tvOS, unavailable)
    public init(trainingData: [(tokens: [MLWordTagger.Token], labels: [String])], parameters: MLWordTagger.ModelParameters = ModelParameters(validation: .split(strategy: .automatic))) throws {
        throw trainingUnavailable(Self.self)
    }
    /// Creates an instance from the given values.
    @available(macOS 13.0, *)
    @available(iOS, unavailable)
    @available(tvOS, unavailable)
    public init(trainingData: DataFrame, tokenColumn: String, labelColumn: String, parameters: MLWordTagger.ModelParameters = ModelParameters(validation: .split(strategy: .automatic))) throws {
        throw trainingUnavailable(Self.self)
    }
    /// Creates an instance from the given values.
    @available(macOS, introduced: 10.14, deprecated: 13.0, message: "Use DataFrame instead of MLDataTable when initializing.")
    @available(iOS, unavailable)
    @available(tvOS, unavailable)
    public init(trainingData: MLDataTable, tokenColumn: String, labelColumn: String, parameters: MLWordTagger.ModelParameters = ModelParameters(validationData: nil)) throws {
        throw trainingUnavailable(Self.self)
    }
}

@available(macOS 10.14, *)
@available(iOS, unavailable)
@available(tvOS, unavailable)
extension MLWordTagger : CustomStringConvertible, CustomDebugStringConvertible, CustomPlaygroundDisplayConvertible {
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

@available(macOS 10.14, *)
@available(iOS, unavailable)
@available(tvOS, unavailable)
extension MLWordTagger {
    /// A model algorithm type enumeration.
    public enum ModelAlgorithmType : Sendable {
        /// The crf case.
        case crf(revision: Int?)
        /// The transfer learning, revision: int = 1) case.
        @available(macOS 11.0, *)
        @available(iOS, unavailable)
        @available(tvOS, unavailable)
        case transferLearning(MLWordTagger.FeatureExtractorType, revision: Int = 1)
    }
}

@available(macOS 10.14, *)
@available(iOS, unavailable)
@available(tvOS, unavailable)
extension MLWordTagger.ModelAlgorithmType : CustomStringConvertible, CustomDebugStringConvertible, CustomPlaygroundDisplayConvertible {
    /// The description.
    public var description: String {
        get {
            switch self {
            case .crf(let v0): return "crf(\(String(describing: v0)))"
            case .transferLearning(let v0, let v1): return "transferLearning(\(String(describing: v0)), \(String(describing: v1)))"
            }
        }
    }
    /// The debug description.
    public var debugDescription: String {
        get {
            switch self {
            case .crf(let v0): return "crf(\(String(describing: v0)))"
            case .transferLearning(let v0, let v1): return "transferLearning(\(String(describing: v0)), \(String(describing: v1)))"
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

@available(macOS 10.14, *)
@available(iOS, unavailable)
@available(tvOS, unavailable)
extension MLWordTagger.ModelParameters {
    /// A validation data enumeration.
    @available(macOS 10.15, *)
    @available(iOS, unavailable)
    @available(tvOS, unavailable)
    public enum ValidationData {
        /// The split case.
        case split(strategy: MLSplitStrategy)
        /// The table, token column: string, label column: string) case.
        @available(macOS, introduced: 10.15, deprecated: 14.0)
        @available(iOS, unavailable)
        @available(tvOS, unavailable)
        case table(MLDataTable, tokenColumn: String, labelColumn: String)
        /// The data frame, token column: string, label column: string) case.
        @available(macOS 13.0, iOS 16.0, tvOS 16.0, *)
        case dataFrame(DataFrame, tokenColumn: String, labelColumn: String)
        /// The tuples, labels: [string])]) case.
        case tuples([(tokens: [MLWordTagger.Token], labels: [String])])
        /// The none case.
        case none
    }
}

@available(*, unavailable)
extension MLWordTagger.ModelParameters.ValidationData : Sendable {
}

@available(macOS 10.14, *)
@available(iOS, unavailable)
@available(tvOS, unavailable)
extension MLWordTagger {
    /// Write.
    public func write(to fileURL: URL, metadata: MLModelMetadata? = nil) throws {
        throw unavailable("Exporting \(Self.self)")
    }
    /// Write.
    public func write(toFile path: String, metadata: MLModelMetadata? = nil) throws {
        throw unavailable("Exporting \(Self.self)")
    }
}

@available(macOS 10.14, *)
@available(iOS, unavailable)
@available(tvOS, unavailable)
extension MLWordTagger {
    /// A model parameters.
    public struct ModelParameters {
        /// The algorithm.
        public var algorithm: MLWordTagger.ModelAlgorithmType
        /// The language.
        public var language: NLLanguage?
        /// The validation data.
        @available(macOS, introduced: 10.14, deprecated: 10.15, message: "Use the validation property instead.")
        @available(iOS, introduced: 15.0, deprecated: 16.0, message: "Use the validation property instead.")
        @available(tvOS, unavailable)
        public var validationData: MLDataTable? {
            get {
                if case .table(let table, _, _) = validation { return table }
                return nil
            }
            set {
                validation = newValue.map { .table($0, tokenColumn: tokenColumnValidationData ?? "token", labelColumn: labelColumnValidationData ?? "label") } ?? .none
            }
        }
        /// The token column validation data.
        @available(macOS, introduced: 10.14, deprecated: 10.15, message: "Use the validation property instead.")
        @available(iOS, introduced: 15.0, deprecated: 16.0, message: "Use the validation property instead.")
        @available(tvOS, unavailable)
        public var tokenColumnValidationData: String? {
            get {
                if case .table(_, let column, _) = validation { return column }
                return _tokenColumnValidationData
            }
            set {
                _tokenColumnValidationData = newValue
                if case .table(let table, _, let label) = validation { validation = .table(table, tokenColumn: newValue ?? "token", labelColumn: label) }
            }
        }
        /// The label column validation data.
        @available(macOS, introduced: 10.14, deprecated: 10.15, message: "Use the validation property instead.")
        @available(iOS, introduced: 15.0, deprecated: 16.0, message: "Use the validation property instead.")
        @available(tvOS, unavailable)
        public var labelColumnValidationData: String? {
            get {
                if case .table(_, _, let column) = validation { return column }
                return _labelColumnValidationData
            }
            set {
                _labelColumnValidationData = newValue
                if case .table(let table, let column, _) = validation { validation = .table(table, tokenColumn: column, labelColumn: newValue ?? "label") }
            }
        }
        /// The max iterations.
        @available(macOS 11.0, *)
        @available(iOS, unavailable)
        @available(tvOS, unavailable)
        public var maxIterations: Int? {
            get {
                _maxIterations
            }
            set {
                _maxIterations = newValue
            }
        }
        /// The validation.
        @available(macOS 10.15, *)
        @available(iOS, unavailable)
        @available(tvOS, unavailable)
        public var validation: MLWordTagger.ModelParameters.ValidationData {
            get {
                _validation
            }
            set {
                _validation = newValue
            }
        }
        /// Creates an instance from the given values.
        @available(macOS 10.15, *)
        @available(iOS, unavailable)
        @available(tvOS, unavailable)
        public init(validation: MLWordTagger.ModelParameters.ValidationData = .split(strategy: .automatic), algorithm: MLWordTagger.ModelAlgorithmType = .crf(revision: 1), language: NLLanguage? = nil) {
            self.algorithm = algorithm
            self.language = language
            self.validation = validation
        }
        /// Creates an instance from the given values.
        @available(macOS, introduced: 10.14, deprecated: 10.15, message: "Use the validation property instead.")
        @available(iOS, introduced: 15.0, deprecated: 16.0, message: "Use the validation property instead.")
        @available(tvOS, unavailable)
        public init(validationData: MLDataTable?, algorithm: MLWordTagger.ModelAlgorithmType = .crf(revision: 1), language: NLLanguage? = nil, tokenColumnValidationData: String? = nil, labelColumnValidationData: String? = nil) {
            self.algorithm = algorithm
            self.language = language
            self.validationData = validationData
            self.tokenColumnValidationData = tokenColumnValidationData
            self.labelColumnValidationData = labelColumnValidationData
        }
        /// Creates an instance from the given values.
        @available(macOS, introduced: 10.14, deprecated: 10.15, message: "Use the validation property instead.")
        @available(iOS, introduced: 15.0, deprecated: 16.0, message: "Use the validation property instead.")
        @available(tvOS, unavailable)
        public init(validationData: [(tokens: [MLWordTagger.Token], labels: [String])], algorithm: MLWordTagger.ModelAlgorithmType = .crf(revision: 1), language: NLLanguage? = nil) {
            self.algorithm = algorithm
            self.language = language
            self.validation = .tuples(validationData)
        }
        var _tokenColumnValidationData: String? = nil
        var _labelColumnValidationData: String? = nil
        var _maxIterations: Int? = nil
        var _validation: MLWordTagger.ModelParameters.ValidationData = .split(strategy: .automatic)
    }
}

@available(*, unavailable)
extension MLWordTagger.ModelParameters : Sendable {
}

@available(macOS 10.14, *)
@available(iOS, unavailable)
@available(tvOS, unavailable)
extension MLWordTagger.ModelParameters : CustomStringConvertible, CustomDebugStringConvertible, CustomPlaygroundDisplayConvertible {
    /// The description.
    public var description: String {
        get {
            "ModelParameters(algorithm: \(String(describing: algorithm)), language: \(String(describing: language)), validationData: \(String(describing: validationData)), tokenColumnValidationData: \(String(describing: tokenColumnValidationData)), labelColumnValidationData: \(String(describing: labelColumnValidationData)), maxIterations: \(String(describing: maxIterations)), validation: \(String(describing: validation)))"
        }
    }
    /// The debug description.
    public var debugDescription: String {
        get {
            "ModelParameters(algorithm: \(String(describing: algorithm)), language: \(String(describing: language)), validationData: \(String(describing: validationData)), tokenColumnValidationData: \(String(describing: tokenColumnValidationData)), labelColumnValidationData: \(String(describing: labelColumnValidationData)), maxIterations: \(String(describing: maxIterations)), validation: \(String(describing: validation)))"
        }
    }
    /// The playground description.
    public var playgroundDescription: Any {
        get {
            description
        }
    }
}

@available(macOS 10.14, *)
@available(iOS, unavailable)
@available(tvOS, unavailable)
extension MLWordTagger {
    /// A feature extractor type enumeration.
    @available(macOS 11.0, *)
    @available(iOS, unavailable)
    @available(tvOS, unavailable)
    public enum FeatureExtractorType : Sendable {
        /// The dynamic embedding case.
        @available(macOS, introduced: 11.0, deprecated: 14.0, renamed: "elmoEmbedding")
        case dynamicEmbedding
        /// The elmo embedding case.
        @available(macOS 14.0, *)
        case elmoEmbedding
        /// The bert embedding case.
        @available(macOS 14.0, *)
        case bertEmbedding
    }
}

@available(macOS 11.0, *)
@available(iOS, unavailable)
@available(tvOS, unavailable)
extension MLWordTagger.FeatureExtractorType : CustomStringConvertible, CustomDebugStringConvertible, CustomPlaygroundDisplayConvertible {
    /// The description.
    public var description: String {
        get {
            switch self {
            case .dynamicEmbedding: return "dynamicEmbedding"
            case .elmoEmbedding: return "elmoEmbedding"
            case .bertEmbedding: return "bertEmbedding"
            }
        }
    }
    /// The debug description.
    public var debugDescription: String {
        get {
            switch self {
            case .dynamicEmbedding: return "dynamicEmbedding"
            case .elmoEmbedding: return "elmoEmbedding"
            case .bertEmbedding: return "bertEmbedding"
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

@available(macOS 10.14, *)
@available(iOS, unavailable)
@available(tvOS, unavailable)
extension MLWordTagger {
    /// Prediction.
    public func prediction(from text: String) throws -> [String] {
        throw unavailable("Running \(Self.self)")
    }
    /// Prediction.
    public func prediction(from tokens: [MLWordTagger.Token]) throws -> [String] {
        throw unavailable("Running \(Self.self)")
    }
    /// Predictions.
    @available(macOS 13.0, *)
    @available(iOS, unavailable)
    @available(tvOS, unavailable)
    public func predictions<S>(from texts: S) throws -> DataFrame where S : Sequence, S.Element == String {
        throw unavailable("Running \(Self.self)")
    }
    /// Predictions.
    @available(macOS, introduced: 10.14, deprecated: 13.0)
    @available(iOS, unavailable)
    @available(tvOS, unavailable)
    public func predictions(from texts: MLDataColumn<String>) throws -> MLDataTable {
        throw unavailable("Running \(Self.self)")
    }
    /// Prediction with confidence.
    @available(macOS 11.0, *)
    @available(iOS, unavailable)
    @available(tvOS, unavailable)
    public func predictionWithConfidence(from text: String) throws -> [[String : Double]] {
        throw unavailable("Running \(Self.self)")
    }
    /// Prediction with confidence.
    @available(macOS 11.0, *)
    @available(iOS, unavailable)
    @available(tvOS, unavailable)
    public func predictionWithConfidence(from tokens: [MLWordTagger.Token]) throws -> [[String : Double]] {
        throw unavailable("Running \(Self.self)")
    }
}

@available(macOS 11.0, *)
@available(iOS, unavailable)
@available(tvOS, unavailable)
extension MLWordTagger.FeatureExtractorType : Equatable {}

@available(macOS 11.0, *)
@available(iOS, unavailable)
@available(tvOS, unavailable)
extension MLWordTagger.FeatureExtractorType : Hashable {}
