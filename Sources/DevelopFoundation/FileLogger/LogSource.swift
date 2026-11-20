//
//  LogSource.swift
//  DevelopKit
//
//  Created by 杨俊艺 on 2026/11/19.
//

import Foundation

/// 日志分类来源
public struct LogSource: Sendable, Hashable {
	
	public let name: String
	
	public init(_ name: String) {
		self.name = name
	}
}

/// 支持字面量初始化
extension LogSource: ExpressibleByStringLiteral {
	public init(stringLiteral value: String) {
		self.init(value)
	}
}
