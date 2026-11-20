//
//  LogLevel.swift
//  DevelopKit
//
//  Created by 杨俊艺 on 2026/11/19.
//

import Foundation

/// 日志级别
public enum LogLevel: Int, Sendable, Comparable {
	case debug
	case info
	case warning
	case error
	
	var tag: String {
		switch self {
		case .debug, .info: ""
		case .warning: "⚠️"
		case .error: "❌"
		}
	}
	
	public static func < (lhs: LogLevel, rhs: LogLevel) -> Bool {
		lhs.rawValue < rhs.rawValue
	}
}
