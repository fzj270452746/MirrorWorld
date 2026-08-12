import Foundation

extension Collection {
    subscript(safe index: Index) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}

extension Dictionary {
    mutating func updateValueIfPresent(_ transform: (inout Value) -> Void, forKey key: Key) {
        guard var value = self[key] else { return }
        transform(&value)
        self[key] = value
    }
}

