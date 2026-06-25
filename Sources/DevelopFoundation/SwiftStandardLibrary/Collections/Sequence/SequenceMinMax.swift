//
//  SequenceMinMax.swift
//  DevelopKit
//
//  Created by 杨俊艺 on 2026/6/24.
//

import Foundation

// MARK: - 根据key path获取最大最小元素
public extension Sequence {
	/// 根据key path获取最小元素
	func min<T: Comparable>(
		on keyPath: KeyPath<Element, T>,
		by areInIncreasingOrder: (T, T) -> Bool = (<)
	) -> Element? {
		self.min(by: { areInIncreasingOrder($0[keyPath: keyPath], $1[keyPath: keyPath]) })
	}
	
	/// 根据key path获取最大元素
	func max<T: Comparable>(
		on keyPath: KeyPath<Element, T>,
		by areInIncreasingOrder: (T, T) -> Bool = (<)
	) -> Element? {
		self.max(by: { areInIncreasingOrder($0[keyPath: keyPath], $1[keyPath: keyPath]) })
	}
	
	/// 根据key path获取最大元素，当keyPath值相等时取最后一个元素
	func maxWithLastPrecedence<T: Comparable>(
		on keyPath: KeyPath<Element, T>,
		by areInIncreasingOrder: (T, T) -> Bool = (<)
	) -> Element? {
		reversed().max(by: { areInIncreasingOrder($0[keyPath: keyPath], $1[keyPath: keyPath]) })
	}
}
