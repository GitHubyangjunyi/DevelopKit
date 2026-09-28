//
//  Debouncer.swift
//  DevelopKit
//
//  Created by 杨俊艺 on 2026/6/25.
//

import Foundation

public class Debouncer: @unchecked Sendable {
	
	private let delay: TimeInterval
	private let queue: DispatchQueue
	private var workItem: DispatchWorkItem?
	
	/// 初始化防抖器
	/// - Parameters:
	///   - delay: 延迟时间（秒）
	///   - queue: 执行队列，默认为主队列
	public init(delay: TimeInterval, queue: DispatchQueue = .main) {
		self.delay = delay
		self.queue = queue
	}
	
	/// 触发防抖操作
	/// - Parameter action: 要执行的操作
	public func debounce(action: @escaping () -> Void) {
		// 取消之前的任务
		workItem?.cancel()
		
		// 创建新的任务
		let workItem = DispatchWorkItem(block: action)
		self.workItem = workItem
		
		// 延迟执行
		queue.asyncAfter(deadline: .now() + delay, execute: workItem)
	}
	
	/// 取消防抖操作
	public func cancel() {
		workItem?.cancel()
		workItem = nil
	}
}
