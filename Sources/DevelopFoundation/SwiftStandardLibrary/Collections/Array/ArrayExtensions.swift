//
//  ArrayExtensions.swift
//  DevelopKit
//
//  Created by 杨俊艺 on 2026/6/24.
//

import Foundation

public extension Array {
	var toJson: String? {
		if let jsonData = try? JSONSerialization.data(withJSONObject: self, options: .prettyPrinted) {
			return String(data: jsonData, encoding: .utf8)
		}
		return nil
	}
}

public extension Array {
	/// 安全的添加元素
	/// - Parameter element: 要添加的元素
	/// - Parameter index: 元素位置
	mutating func safeInsert(_ element: Element, at index: Int) {
		if index >= count {
			append(element)
		} else {
			insert(element, at: index)
		}
	}
	
	/// 安全的删除元素
	/// - Parameter element: 要删除的元素
	/// - Parameter index: 元素位置
	mutating func safeRemove(at index: Int) {
		if index >= count { return }
		remove(at: index)
	}
}

public extension Array {
	/// 扩展数组
	/// - Parameters:
	///   - length: 数组长度
	///   - element: 元素
	/// - Returns: 处理后的数据
	func padding(toLength length: Int, with element: Element) -> [Element] {
		guard count < length else { return self }
		return self + Array(repeating: element, count: length - count)
	}
}

public extension Array where Element: Equatable {
	/// 下标方式获取指定位置的元素
	subscript (itemAt index: Index) -> Element? {
		itemAt(index)
	}
	
	/// 获取指定位置的元素
	/// - Parameter index: 元素位置
	/// - Returns: 如果下标合规则返回相应元素
	func itemAt(_ index: Index) -> Element? {
		guard isValidIndex(index) else { return nil }
		return self[index]
	}
	
	@discardableResult
	/// 移除指定元素
	/// - Parameter element: 要移除的元素
	/// - Returns: 更新后的数组
	mutating func remove(_ element: Element) -> Array {
		if let foundIndex = firstIndex(of: element) {
			remove(at: foundIndex)
		}
		return self
	}
	
	/// 安全移除指定位置的元素
	/// - Parameter index: 元素位置
	/// - Returns: 如果存在,则返回被移除的元素
	mutating func safeRemove(at index: Int) -> Element? {
		guard isValidIndex(index) else { return nil }
		return remove(at: index)
	}
	
	/// Range
	var indexRange: Range<Index> {
		startIndex..<endIndex
	}
	
	/// 交换数组中的元素
	/// - Parameters:
	///   - nums: 原数组
	///   - a: 下标
	///   - b: 下标
	func exchangeValue<T>(_ nums: inout [T], _ a: Int, _ b: Int) {
		guard a >= 0, a < nums.count, b >= 0, b < nums.count else {
			return
		}
		(nums[a], nums[b]) = (nums[b], nums[a])
	}
	
	/// 数组去重 当然也可以使用Set去重
	/// - Parameter filter: 过滤
	/// - Returns: [Element]
	func filterDuplicates<E: Equatable>(_ filter: (Element) -> E) -> [Element] {
		var result = [Element]()
		for value in self {
			let key = filter(value)
			if !result.map({filter($0)}).contains(key) {
				result.append(value)
			}
		}
		return result
	}
	
	private func isValidIndex(_ index: Index) -> Bool {
		indexRange ~= index
	}
}

//MARK: - 去重
public extension Array where Element: Hashable {
	/// 无序去重
	var duplicates: [Element] {
		let set = Set(self)
		return Array(set)
	}
	
	/// 有序去重
	var orderedDuplicates: [Element] {
		var uniqueElements = [Element]()
		var encountered = Set<Element>()
		for element in self {
			if !encountered.contains(element) {
				uniqueElements.append(element)
				encountered.insert(element)
			}
		}
		return uniqueElements
	}
}

public extension Array where Element == Bool {
	/// 检查当前列表中是否有相同元素
	var checkElementState: Bool? {
		guard let firstElement = self.first else {  return nil }
		let result = self.allSatisfy { $0 == firstElement }
		return result ? firstElement : nil
	}
}

public extension Array where Element: Equatable {
	mutating func addIfNotExists(_ element: Element) {
		if !self.contains(element) {
			self.append(element)
		}
	}
}

public extension Array {
	subscript(safe index: Index) -> Element? {
		return indices.contains(index) ? self[index] : nil
	}
}

public extension Array where Element: Encodable {
	var JSONString: String? {
		do {
			let jsonData = try JSONEncoder().encode(self)
			if let jsonString = String(data: jsonData, encoding: .utf8) {
				return jsonString
			}
			return nil
		} catch {
			return nil
		}
	}
}
