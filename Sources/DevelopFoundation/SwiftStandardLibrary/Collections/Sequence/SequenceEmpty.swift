//
//  SequenceEmpty.swift
//  DevelopKit
//
//  Created by 杨俊艺 on 2026/6/4.
//

import Foundation

public extension Sequence where Self: ExpressibleByArrayLiteral {
	/// 空序列
	static var empty: Self {
		[]
	}
}

public extension Sequence where Self: ExpressibleByDictionaryLiteral {
	/// 空字典
	static var empty: Self {
		[:]
	}
}

public extension Sequence where Self: ExpressibleByStringLiteral {
	/// 空字符串
	static var empty: Self {
		""
	}
}

public extension Sequence {
	var array: Array<Element> {
		Array(self)
	}
	
	var isNotEmpty: Bool {
		return !array.isEmpty
	}
	
	/// 根据KeyPath过滤掉重复的元素
	/// - Parameter keyPath: 元素的KeyPath
	/// - Returns: 无重复元素的数组
	func removeDuplicates<Value>(at keyPath: KeyPath<Element, Value>) -> [Element] where Value: Equatable {
		removeDuplicates { element1, element2 in
			element1[keyPath: keyPath] == element2[keyPath: keyPath]
		}
	}
	
	/// 移除重复项
	/// - Parameter includeElement: 判断是否重复的回调
	/// - Returns: 无重复元素的数组
	func removeDuplicates(includeElement: (Element, Element) -> Bool) -> [Element] {
		var results = [Element]()
		forEach { element in
			let existingElements = results.filter {
				return includeElement(element, $0)
			}
			if existingElements.count == 0 {
				results.append(element)
			}
		}
		return results
	}
	
	func with<T>(_ anything: T) -> [(Element, T)] {
		map { element in
			(element, anything)
		}
	}
	
	func `as`<T>(_ type: T.Type) -> [T] {
		compactMap { element in
			element as? T
		}
	}
}

public extension Sequence where Element: Sequence {
	/// 展开数组的数组
	var flattened: [Element.Element] {
		flatMap { $0 }
	}
}

public extension Sequence where Element: Hashable {
	/// 移除重复项(保持原有的元素顺序)
	var duplicatesRemoved: [Element] {
		/// 创建临时的Element集合
		var seen: Set<Element> = []
		/// 利用Set类型的insert方法返回的tuple: (inserted: Bool, memberAfterInsert: Element)进行过滤
		/// inserted为true, 则表示插入成功(没有重复)否则插入失败
		return filter { seen.insert($0).inserted }
	}
	
	var set: Set<Element> {
		Set(self)
	}
}
