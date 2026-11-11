//
//  Collections.swift
//  DevelopKit
//
//  Created by 杨俊艺 on 2026/6/3.
//

import Foundation

public extension Collection {
	var isNotEmpty: Bool {
		!isEmpty
	}
	
	/// 如果集合不为空则返回集合本身否则返回 nil
	var filledOrNil: Self? {
		isEmpty ? nil : self
	}
}

// MARK: - 排序
public extension Collection {
	/// 使用 KeyPath 进行降序排序
	func sorted<T: Comparable>(by keyPath: KeyPath<Element, T>) -> [Element] {
		return sorted { $0[keyPath: keyPath] > $1[keyPath: keyPath] }
	}
	
	/// 使用 KeyPath 进行排序，可指定顺序 | 默认升序排序
	func sorted<T: Comparable>(by keyPath: KeyPath<Element, T>, ascending: Bool = true) -> [Element] {
		if ascending {
			return sorted { $0[keyPath: keyPath] < $1[keyPath: keyPath] }
		} else {
			return sorted { $0[keyPath: keyPath] > $1[keyPath: keyPath] }
		}
	}
	
	/// 使用 KeyPath 进行自定义排序
	func sorted<T: Comparable>(by keyPath: KeyPath<Element, T>, using comparator: (T, T) -> Bool) -> [Element] {
		return sorted { comparator($0[keyPath: keyPath], $1[keyPath: keyPath]) }
	}
}

public extension Collection {
	func filled(or defaultCollection: Self) -> Self {
		isNotEmpty ? self : defaultCollection
	}
}

public extension Collection where Element: Equatable {
	/// 判断集合中所有元素是否相同
	var areAllSame: Bool {
		guard let firstElement = first else { return true } // 空集合视为相同
		return allSatisfy { $0 == firstElement }
	}
}
