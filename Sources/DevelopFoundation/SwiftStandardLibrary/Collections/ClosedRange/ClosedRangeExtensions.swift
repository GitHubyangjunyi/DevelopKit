//
//  ClosedRangeExtensions.swift
//  DevelopKit
//
//  Created by 杨俊艺 on 2026/6/23.
//

import Foundation

public extension ClosedRange {
	/// 判断左面的范围是否包含右面
	/// - Returns: 包含则返回true, 否则返回false
	static func ~=(lhs: Self, rhs: Self) -> Bool {
		/// clamped -> Always return a smaller range
		rhs.clamped(to: lhs) == rhs
	}
	
	/// 将传入的值限制在范围内部 | 过大或过小则取相应的极值
	/// - Parameter value: 需要限制的传入值
	/// - Returns: 限制过后的值
	func constrainedValue(_ value: Bound) -> Bound {
		if value < lowerBound {
			return lowerBound
		} else if value > upperBound {
			return upperBound
		} else {
			return value
		}
	}
}
