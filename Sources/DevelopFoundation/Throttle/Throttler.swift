//
//  Throttler.swift
//  DevelopKit
//
//  Created by 杨俊艺 on 2026/6/25.
//

import Foundation

// MARK: - 限流器
public struct Throttle {
	nonisolated(unsafe) private static var lastTime: TimeInterval = 0
	private static let lock = NSLock()
	
	/// 检查是否允许执行（限流检查）
	/// - Parameter interval: 最小时间间隔，默认80ms
	/// - Returns: 是否允许执行
	public static func allow(interval: TimeInterval = 80) -> Bool {
		lock.lock()
		defer { lock.unlock() }
		
		let now = Date().timeIntervalSince1970 * 1000
		
		if now - lastTime >= interval {
			lastTime = now
			return true
		}
		return false
	}
	
	/// 重置限流状态
	public static func reset() {
		lock.lock()
		defer { lock.unlock() }
		lastTime = 0
	}
}
