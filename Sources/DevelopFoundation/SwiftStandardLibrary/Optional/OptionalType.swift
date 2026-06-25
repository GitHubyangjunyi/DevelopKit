//
//  OptionalType.swift
//  DevelopKit
//
//  Created by 杨俊艺 on 2026/6/25.
//

import Foundation

public protocol OptionalType {
	associatedtype Wrapped
	var optionalValue: Wrapped? { get }
}

extension Optional: OptionalType {
	public var optionalValue: Wrapped? { self }
}

extension Dictionary where Value: OptionalType {
	var unwrapped: Dictionary<Key, Value.Wrapped> {
		reduce(into: [Key:Value.Wrapped]()) { partialResult, tuple in
			guard let value = tuple.value.optionalValue else { return }
			partialResult[tuple.key] = value
		}
	}
}

public extension Optional where Wrapped: BinaryInteger {
	var orZero: Wrapped { self ?? 0 }
}

public extension Sequence where Element: OptionalType {
	var unwrapped: [Element.Wrapped] {
		compactMap(\.optionalValue)
	}
}
