//
//  KeyedDecodingContainer+Decode.swift
//  DevelopKit
//
//  Created by 杨俊艺 on 2026/7/3.
//

import Foundation

// MARK: - 可变参数的解码
public extension KeyedDecodingContainer {
	/// 可变参数的解码，用于不同模型不同属性的解码
	/// - Parameters:
	///   - type: 解码的对象或者属性
	///   - keys: 解码的Keys
	/// - Returns: 解码后的数据，如果解码失败则数据为空
	func decode<T: Decodable>(_ type: T.Type, forKeys keys: Key...) -> T? {
		for key in keys {
			guard let value = try? decode(T.self, forKey: key) else { continue }
			return value
		}
		print("数据解析出错")
		return nil
	}
}
