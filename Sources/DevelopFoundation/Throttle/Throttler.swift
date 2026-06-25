//
//  Throttler.swift
//  DevelopKit
//
//  Created by 杨俊艺 on 2026/6/25.
//

import Foundation

/// 节流函数（Throttle）
public class Throttler {
	private var workItem: DispatchWorkItem?
	private var lastRunTime: Date = Date.distantPast
	private let queue: DispatchQueue
	private let delay: TimeInterval
	
	/// 初始化节流器
	/// - Parameters:
	///   - delay: 节流时间间隔
	///   - queue: 执行队列，默认为主队列
	init(delay: TimeInterval, queue: DispatchQueue = .main) {
		self.delay = delay
		self.queue = queue
	}
	
	/// 执行节流操作
	/// - Parameter block: 需要执行的代码块
	func throttle(_ block: @escaping () -> Void) {
		workItem?.cancel()
		
		let newWorkItem = DispatchWorkItem { [weak self] in
			self?.lastRunTime = Date()
			block()
		}
		
		workItem = newWorkItem
		
		// 计算延迟时间
		let delayInSeconds = delay - Date().timeIntervalSince(lastRunTime)
		let executeDelay = max(0, delayInSeconds)
		
		if executeDelay == 0 {
			queue.async(execute: newWorkItem)
		} else {
			queue.asyncAfter(deadline: .now() + executeDelay, execute: newWorkItem)
		}
	}
	
	/// 取消等待中的节流操作
	func cancel() {
		workItem?.cancel()
		workItem = nil
	}
}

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
