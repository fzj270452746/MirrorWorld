import Foundation

extension Sequence {
    func grouped<Key: Hashable>(by keyPath: KeyPath<Element, Key>) -> [Key: [Element]] {
        Dictionary(grouping: self, by: { $0[keyPath: keyPath] })
    }

    func count(where predicate: (Element) throws -> Bool) rethrows -> Int {
        try reduce(into: 0) { count, element in
            if try predicate(element) { count += 1 }
        }
    }
}

extension Array where Element: Equatable {
    func removingDuplicates() -> [Element] {
        reduce(into: []) { result, element in
            if !result.contains(element) { result.append(element) }
        }
    }

    mutating func removeFirst(where predicate: (Element) throws -> Bool) rethrows {
        guard let index = try firstIndex(where: predicate) else { return }
        remove(at: index)
    }
}

extension Dictionary {
    func mapValuesToArray<T>(_ transform: (Key, Value) throws -> T) rethrows -> [T] {
        try map { try transform($0.key, $0.value) }
    }
}

extension Optional {
    func mapOr<T>(_ fallback: @autoclosure () -> T, _ transform: (Wrapped) throws -> T) rethrows -> T {
        guard let value = self else { return fallback() }
        return try transform(value)
    }
}

extension Result {
    var isSuccess: Bool {
        if case .success = self { return true }
        return false
    }

    var isFailure: Bool { !isSuccess }

    func value(or fallback: @autoclosure () -> Success) -> Success {
        if case .success(let value) = self { return value }
        return fallback()
    }
}
