//
//  DateExtensions.swift
//  DevelopKit
//
//  Created by 杨俊艺 on 2026/6/6.
//

import Foundation

public enum TimeBarType {
	// 默认格式，如 9秒：09，66秒：01：06，
	case normal
	case second
	case minute
	case hour
	case day
	case hmss
	
	public var format: String {
		switch self {
		case .normal:
			return "yyyy-MM-dd HH:mm:ss.SSS"
		case .second:
			return "yyyy-MM-dd HH:mm:ss"
		case .minute:
			return "yyyy-MM-dd HH:mm"
		case .hour:
			return "yyyy-MM-dd HH"
		case .day:
			return "yyyy-MM-dd"
		case .hmss:
			return "HH:mm:ss.SSS"
		}
	}
}

public extension Date {
	/// 获取当前的时间 Date
	static var now: Date {
		return Date()
	}
	
	/// 获取当前 毫秒级 时间戳 - 13 位
	static var milliStamp: String {
		let timeInterval: TimeInterval = Date().timeIntervalSince1970
		let millisecond = CLongLong(round(timeInterval*1_000))
		return "\(millisecond)"
	}
	
	/// 获取当前 微秒级 时间戳 - 16 位
	static var microsecondTimestamp: Int64 {
		return Int64(Date().timeIntervalSince1970 * 1_000_000)
	}
	
	/// 从当前时间获取时间字符串
	/// - Parameter formatType: 时间字符串类型
	/// - Returns: 转换后的时间
	static func timeString(for formatType: TimeBarType = .normal) -> String {
		gd_formatter.dateFormat = formatType.format
		return gd_formatter.string(from: now)
	}
	
	/// 字符串转Date
	/// - Parameters:
	///   - dateString: 字符串
	///   - formatType: 时间格式
	/// - Returns: date
	static func stringToDate(_ dateString: String, formatType: TimeBarType = .normal) -> Date? {
		gd_formatter.dateFormat = formatType.format
		guard let date = gd_formatter.date(from: dateString) else { return nil }
		return date
	}
	
	/// 从 Date 获取年份
	var year: Int {
		return Calendar.current.component(Calendar.Component.year, from: self)
	}
	
	/// 从 Date 获取年份
	var month: Int {
		return Calendar.current.component(Calendar.Component.month, from: self)
	}
	
	/// 从 Date 获取 日
	var day: Int {
		return Calendar.current.component(.day, from: self)
	}
	
	/// 从 Date 获取 日
	var hour: Int {
		return Calendar.current.component(.hour, from: self)
	}
	
	/// 从 Date 获取 分钟
	var minute: Int {
		return Calendar.current.component(.minute, from: self)
	}
	
	/// 从 Date 获取 秒
	var second: Int {
		return Calendar.current.component(.second, from: self)
	}
	
	/// 从 Date 获取 毫秒
	var nanosecond: Int {
		return Calendar.current.component(.nanosecond, from: self)
	}
	
	/// 日期的加减操作
	/// - Parameter day: 天数变化
	/// - Returns: date
	private func adding(day: Int) -> Date? {
		return Calendar.current.date(byAdding: DateComponents(day:day), to: self)
	}
}

fileprivate let gd_formatter = DateFormatter()

public extension DateFormatter {
	/// 格式化快捷方式
	/// - Parameter format: 格式
	convenience init(format: String) {
		self.init()
		dateFormat = format
	}
}
