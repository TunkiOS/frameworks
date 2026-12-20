// MLRecommender: its parameters, data sources and options, which work,
// and its training, prediction and export, which need Apple's private
// engine and throw MLCreateError.generic saying so (see README.md). Its
// instance members are never reached: no instance can be made.

import CoreML
import Foundation
import TabularData

extension MLRecommender {
    /// Write.
    @available(macOS 10.15, *)
    @available(iOS, unavailable)
    @available(tvOS, unavailable)
    public func write(to fileURL: URL, metadata: MLModelMetadata? = nil) throws {
        throw unavailable("Exporting \(Self.self)")
    }
    /// Write.
    @available(macOS 10.15, *)
    @available(iOS, unavailable)
    @available(tvOS, unavailable)
    public func write(toFile path: String, metadata: MLModelMetadata? = nil) throws {
        throw unavailable("Exporting \(Self.self)")
    }
}

/// A recommender.
@available(macOS 10.15, *)
@available(iOS, unavailable)
@available(tvOS, unavailable)
public struct MLRecommender {
    /// The model.
    public var model: MLModel {
        get {
            unreachableTrainer(Self.self)
        }
        set {
            _ = newValue
        }
    }
    /// The user identifier column.
    public var userIdentifierColumn: String
    /// The item identifier column.
    public var itemIdentifierColumn: String
    /// The rating column.
    public var ratingColumn: String?
    /// The model parameters.
    public let modelParameters: MLRecommender.ModelParameters
    /// Creates an instance from the given values.
    @available(macOS 13.0, *)
    @available(iOS, unavailable)
    @available(tvOS, unavailable)
    public init(trainingData: DataFrame, userColumn: String, itemColumn: String, ratingColumn: String? = nil, parameters: MLRecommender.ModelParameters = ModelParameters(nearestItems: nil)) throws {
        throw trainingUnavailable(Self.self)
    }
    /// Creates an instance from the given values.
    @available(macOS, introduced: 10.15, deprecated: 13.0, message: "Use DataFrame instead of MLDataTable when initializing.")
    @available(iOS, unavailable)
    @available(tvOS, unavailable)
    public init(trainingData: MLDataTable, userColumn: String, itemColumn: String, ratingColumn: String? = nil, parameters: MLRecommender.ModelParameters = ModelParameters(nearestItems: nil)) throws {
        throw trainingUnavailable(Self.self)
    }
    /// Recommendations.
    @available(macOS, introduced: 10.15, deprecated: 14.0)
    @available(iOS, unavailable)
    @available(tvOS, unavailable)
    public func recommendations(fromUsers: [any MLIdentifier], maxCount: Int = 10, restrictingToItems: [any MLIdentifier]? = nil, excluding userItemObservations: MLDataTable? = nil, excludingObserved: Bool = true) throws -> MLDataTable {
        throw unavailable("Running \(Self.self)")
    }
    /// Recommendations.
    @available(macOS, introduced: 10.15, deprecated: 14.0)
    @available(iOS, unavailable)
    @available(tvOS, unavailable)
    public func recommendations<T>(fromUsers: MLDataColumn<T>, maxCount: Int = 10, restrictingToItems: MLDataColumn<T>? = nil, excluding userItemObservations: MLDataTable? = nil, excludingObserved: Bool = true) throws -> MLDataTable where T : MLDataValueConvertible, T : MLIdentifier {
        throw unavailable("Running \(Self.self)")
    }
    /// Evaluation.
    @available(macOS 13.0, *)
    @available(iOS, unavailable)
    @available(tvOS, unavailable)
    public func evaluation(on testingData: DataFrame, userColumn: String, itemColumn: String, ratingColumn: String? = nil, cutoffs: [Int] = [1, 2, 3, 4, 5], excludingObserved: Bool = true) -> MLRecommenderMetrics {
        .init(error: unavailable("Evaluating \(Self.self)"))
    }
    /// Evaluation.
    @available(macOS, introduced: 10.15, deprecated: 13.0, message: "Use DataFrame instead of MLDataTable.")
    @available(iOS, unavailable)
    @available(tvOS, unavailable)
    public func evaluation(on testingData: MLDataTable, userColumn: String, itemColumn: String, ratingColumn: String? = nil, cutoffs: [Int] = [1, 2, 3, 4, 5], excludingObserved: Bool = true) -> MLRecommenderMetrics {
        .init(error: unavailable("Evaluating \(Self.self)"))
    }
}

extension MLRecommender {
    /// Get similar items.
    @available(macOS, introduced: 10.15, deprecated: 14.0)
    @available(iOS, unavailable)
    @available(tvOS, unavailable)
    public func getSimilarItems(fromItems: [any MLIdentifier], maxCount: Int = 10) throws -> MLDataTable {
        throw unavailable("Running \(Self.self)")
    }
    /// Get similar items.
    @available(macOS, introduced: 10.15, deprecated: 14.0)
    @available(iOS, unavailable)
    @available(tvOS, unavailable)
    public func getSimilarItems<T>(fromItems: MLDataColumn<T>, maxCount: Int = 10) throws -> MLDataTable where T : MLDataValueConvertible {
        throw unavailable("Running \(Self.self)")
    }
}

@available(*, unavailable)
extension MLRecommender : Sendable {
}

@available(macOS 10.15, *)
@available(iOS, unavailable)
@available(tvOS, unavailable)
extension MLRecommender.ModelAlgorithmType : CustomStringConvertible, CustomDebugStringConvertible, CustomPlaygroundDisplayConvertible {
    /// The description.
    public var description: String {
        get {
            switch self {
            case .itemSimilarity(let v0): return "itemSimilarity(\(String(describing: v0)))"
            }
        }
    }
    /// The debug description.
    public var debugDescription: String {
        get {
            switch self {
            case .itemSimilarity(let v0): return "itemSimilarity(\(String(describing: v0)))"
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

@available(macOS 10.15, *)
@available(iOS, unavailable)
@available(tvOS, unavailable)
extension MLRecommender.SimilarityType : CustomStringConvertible, CustomDebugStringConvertible {
    /// The description.
    public var description: String {
        get {
            switch self {
            case .cosine: return "cosine"
            case .jaccard: return "jaccard"
            case .pearson: return "pearson"
            }
        }
    }
    /// The debug description.
    public var debugDescription: String {
        get {
            switch self {
            case .cosine: return "cosine"
            case .jaccard: return "jaccard"
            case .pearson: return "pearson"
            }
        }
    }
}

@available(macOS 10.15, *)
@available(iOS, unavailable)
@available(tvOS, unavailable)
extension MLRecommender.SimilarityType : CustomPlaygroundDisplayConvertible {
    /// The playground description.
    public var playgroundDescription: Any {
        get {
            description
        }
    }
}

extension MLRecommender {
    /// A model parameters.
    @available(macOS 10.15, *)
    @available(iOS, unavailable)
    @available(tvOS, unavailable)
    public struct ModelParameters {
        /// The algorithm.
        public var algorithm: MLRecommender.ModelAlgorithmType
        /// The threshold.
        public var threshold: Double
        /// The max count.
        public var maxCount: Int
        /// The nearest items data frame.
        @available(macOS 14.0, *)
        public var nearestItemsDataFrame: DataFrame?
        /// The nearest items.
        @available(macOS, introduced: 10.15, deprecated: 14.0, message: "Use nearestItemsDataFrame.")
        public var nearestItems: MLDataTable?
        /// The max similarity iterations.
        public var maxSimilarityIterations: Int
        /// Creates an instance from the given values.
        @available(macOS 14.0, *)
        public init(algorithm: MLRecommender.ModelAlgorithmType = .itemSimilarity(.cosine), threshold: Double = 0.001, maxCount: Int = 64, nearestItemsDataFrame: DataFrame?, maxSimilarityIterations: Int = 1024) {
            self.algorithm = algorithm
            self.threshold = threshold
            self.maxCount = maxCount
            self.nearestItemsDataFrame = nearestItemsDataFrame
            self.maxSimilarityIterations = maxSimilarityIterations
        }
        /// Creates an instance from the given values.
        @available(macOS, introduced: 10.15, deprecated: 14.0)
        public init(algorithm: MLRecommender.ModelAlgorithmType = .itemSimilarity(.cosine), threshold: Double = 0.001, maxCount: Int = 64, nearestItems: MLDataTable?, maxSimilarityIterations: Int = 1024) {
            self.algorithm = algorithm
            self.threshold = threshold
            self.maxCount = maxCount
            self.nearestItems = nearestItems
            self.maxSimilarityIterations = maxSimilarityIterations
        }
    }
}

extension MLRecommender {
    /// A model algorithm type enumeration.
    @available(macOS 10.15, *)
    @available(iOS, unavailable)
    @available(tvOS, unavailable)
    public enum ModelAlgorithmType : Sendable {
        /// The item similarity case.
        case itemSimilarity(MLRecommender.SimilarityType)
    }
    /// A similarity type enumeration.
    @available(macOS 10.15, *)
    @available(iOS, unavailable)
    @available(tvOS, unavailable)
    public enum SimilarityType : Sendable {
        /// The cosine case.
        case cosine
        /// The jaccard case.
        case jaccard
        /// The pearson case.
        case pearson
    }
}

@available(*, unavailable)
extension MLRecommender.ModelParameters : Sendable {
}

@available(macOS 10.15, *)
@available(iOS, unavailable)
@available(tvOS, unavailable)
extension MLRecommender.SimilarityType : Equatable {}

@available(macOS 10.15, *)
@available(iOS, unavailable)
@available(tvOS, unavailable)
extension MLRecommender.SimilarityType : Hashable {}
