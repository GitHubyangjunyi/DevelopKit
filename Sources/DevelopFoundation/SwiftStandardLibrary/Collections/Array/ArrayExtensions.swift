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
	
	/// Range
	var indexRange: Range<Index> {
		startIndex..<endIndex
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
}

public extension Array where Element == Bool {
	/// 检查当前列表中是否有相同元素
	var checkElementState: Bool? {
		guard let firstElement = self.first else {  return nil }
		let result = self.allSatisfy { $0 == firstElement }
		return result ? firstElement : nil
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
