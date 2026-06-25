//
//  DispatchHelpers.swift
//  DevelopKit
//
//  Created by 杨俊艺 on 2026/6/24.
//

import Foundation

/// 主线程执行
/// - Parameter async: 闭包
public func MainThread(async: @escaping @Sendable () -> Void) {
	if Thread.isMainThread {
		async()
	} else {
		DispatchQueue.main.async(execute: async)
	}
}

/// 主线程延迟执行
/// - Parameters:
///   - time: 延迟时间
///   - action: 闭包
public func AsyncAfterThreadDelayTime(_ time: TimeInterval, action: @escaping @Sendable () -> Void) {
	DispatchQueue.main.asyncAfter(deadline: .now() + time) {
		action()
	}
}

/// 后台线程异步执行
/// - Parameters:
///   - qos: 默认.default
///   - async: 闭包
public func BackgroundThread(qos: DispatchQoS.QoSClass = .default, async: @escaping @Sendable () -> Void) {
	DispatchQueue.global(qos: qos).async {
		async()
	}
}

public struct Dispatch {
	
	nonisolated(unsafe) private static var tokens = Set<String>()
	
	public static func once(file: String = #file,
							function: String = #function,
							line: Int = #line,
							execute: () -> Void) {
		let token = "\(file):\(function):\(line)"
		once(token: token, execute: execute)
	}
	
	public static func once(token: String, execute: () -> Void) {
		guard !tokens.contains(token) else { return }
		objc_sync_enter(self)
		defer {
			objc_sync_exit(self)
		}
		tokens.insert(token)
		execute()
	}
	
	public static func once(for key: String, execute: () -> Void) {
		if UserDefaults.standard.value(forKey: key).isValid {
			return
		}
		UserDefaults.standard.setValue(String.randomUUID, forKey: key)
		once(token: key, execute: execute)
	}
}
