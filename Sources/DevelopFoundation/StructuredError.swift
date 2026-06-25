//
//  StructuredError.swift
//  DevelopKit
//
//  Created by 杨俊艺 on 2026/6/25.
//

import Foundation

// MARK: - 有结构的错误协议
public protocol StructuredError: Error {
	/// 详细的调试信息，包含技术细节 | 用于开发和调试
	var debugMessage: String { get }
	/// 用于UI显示的用户友好信息 | 终端用户看到的界面提示
	var userMessage: String { get }
	/// 底层错误链
	var underlyingErrors: [Error] { get }
	
	/// 生成错误堆栈信息
	func errorStack() -> String
	/// 查找特定错误类型
	func findError<T: Error>(_ errorType: T.Type) -> T?
	/// 便捷查找方法
	func findError<T: Error, V>(_ transform: (T) -> V?) -> V?
}

// MARK: - 默认实现
extension StructuredError {
	
	/// 默认为空
	public var underlyingErrors: [Error] { [] }
	
	/// 查找特定错误类型
	/// - Parameter errorType: 错误类型
	/// - Returns: 错误信息
	public func findError<T: Error>(_ errorType: T.Type) -> T? {
		// 广度优先搜索
		var queue: [Error] = [self]
		
		while queue.isNotEmpty {
			let current = queue.removeFirst()
			
			if let match = current as? T {
				return match
			}
			
			// 如果是 StructuredError，将其底层错误加入队列
			if let systemError = current as? StructuredError {
				queue.append(contentsOf: systemError.underlyingErrors)
			}
		}
		
		return nil
	}
	
	/// 查找特定错误类型
	/// - Parameter transform: 数据转换
	/// - Returns: 转换后的错误信息
	public func findError<T: Error, V>(_ transform: (T) -> V?) -> V? {
		findError(T.self).flatMap(transform)
	}
	
	/// 错误堆栈
	/// - Returns: 格式化的错误信息
	public func errorStack() -> String {
		formatErrorTree(error: self)
	}
	
	// MARK: - 私有方法
	private func formatErrorTree(error: Error, prefix: String = "", isLast: Bool = true) -> String {
		let errorType = String(describing: type(of: error))
		
		let (message, underlyingErrors): (String, [Error]) = {
			if let systemError = error as? StructuredError {
				return (systemError.debugMessage, systemError.underlyingErrors)
			} else {
				return ("\(error)", [])
			}
		}()
		
		let branch = prefix.isEmpty ? "" : (isLast ? "└─ " : "├─ ")
		var output = "\(prefix)\(branch)\(errorType): \"\(message)\"\n"
		
		guard !underlyingErrors.isEmpty else {
			return output
		}
		
		let childPrefix = prefix + (isLast ? "    " : "│   ")
		let lastIndex = underlyingErrors.count - 1
		
		for (index, childError) in underlyingErrors.enumerated() {
			let isLastChild = (index == lastIndex)
			output += formatErrorTree(
				error: childError,
				prefix: childPrefix,
				isLast: isLastChild
			)
		}
		
		return output
	}
}

// MARK: - 便捷扩展
extension StructuredError {
	/// 检查是否包含特定错误类型
	public func contains<T: Error>(_ errorType: T.Type) -> Bool {
		findError(errorType) != nil
	}
	
	/// 获取所有特定类型的错误
	public func findAll<T: Error>(_ errorType: T.Type) -> [T] {
		var results: [T] = []
		var visited: Set<ObjectIdentifier> = []
		
		func collect(from error: Error) {
			let id = ObjectIdentifier(error as AnyObject)
			guard !visited.contains(id) else { return }
			visited.insert(id)
			
			if let match = error as? T {
				results.append(match)
			}
			
			if let systemError = error as? StructuredError {
				systemError.underlyingErrors.forEach(collect)
			}
		}
		
		collect(from: self)
		return results
	}
}
