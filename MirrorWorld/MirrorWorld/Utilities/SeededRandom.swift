import Foundation
import GameplayKit

final class SeededRandom {
    private let source: GKARC4RandomSource

    init(seed: UInt64) {
        var littleEndianSeed = seed.littleEndian
        let data = withUnsafeBytes(of: &littleEndianSeed) { Data($0) }
        source = GKARC4RandomSource(seed: data)
        source.dropValues(64)
    }

    func integer(in range: ClosedRange<Int>) -> Int {
        guard range.lowerBound < range.upperBound else { return range.lowerBound }
        let distribution = GKRandomDistribution(
            randomSource: source,
            lowestValue: range.lowerBound,
            highestValue: range.upperBound
        )
        return distribution.nextInt()
    }

    func element<T>(from values: [T]) -> T? {
        guard !values.isEmpty else { return nil }
        return values[integer(in: 0...(values.count - 1))]
    }

    func chance(_ probability: Double) -> Bool {
        let bounded = min(max(probability, 0), 1)
        return Double(source.nextUniform()) <= bounded
    }

    func shuffled<T>(_ values: [T]) -> [T] {
        GKShuffledDistribution(randomSource: source, lowestValue: 0, highestValue: max(0, values.count - 1))
            .shuffledArray(values)
    }
}

private extension GKShuffledDistribution {
    func shuffledArray<T>(_ values: [T]) -> [T] {
        guard values.count > 1 else { return values }
        var remaining = values
        var result: [T] = []
        result.reserveCapacity(values.count)
        while !remaining.isEmpty {
            let index = nextInt(upperBound: remaining.count)
            result.append(remaining.remove(at: index))
        }
        return result
    }
}

