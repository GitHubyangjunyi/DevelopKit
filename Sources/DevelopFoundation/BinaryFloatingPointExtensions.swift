//
//  BinaryFloatingPointExtensions.swift
//  DevelopKit
//
//  Created by 杨俊艺 on 2026/6/6.
//

import Foundation

// MARK: - 所有浮点型的扩展，Float/CGFloat/Double
public extension BinaryFloatingPoint {
	/// 将浮点数转换为 Int 类型 ⚠️：如果当前浮点数不在Int的范围内，那么只能转换为Int的max或者min
	var int: Int {
		// 将 Self 转换为 Double 进行范围检查
		let value = Double(self)
		// 检查值是否在 Int 的可表示范围内
		if value < Double(Int.min) {
			return Int.min // 或者根据需求返回其他值
		} else if value > Double(Int.max) {
			return Int.max // 或者根据需求返回其他值
		} else {
			return Int(self)
		}
	}
	
	/// 返回当前值的一半
	/// - Returns: 与原类型相同的浮点数
	var half: Self {
		self / 2.0
	}
	/// 将浮点数转换为字符串
	/// 默认保留一位小数
	var string: String {
		return String(format: "%.1f", Double(self))
	}
	
	var float: Float {
		return Float(self)
	}
	
	var cgFloat: CGFloat {
		return CGFloat(self)
	}
	
	var double: Double {
		return Double(self)
	}
	
	var toRounded: Float {
		return Float(self.rounded())
	}
	
	/// 返回当前值的绝对值
	var abs: CGFloat {
		return CGFloat(Swift.abs(self))
	}
}
