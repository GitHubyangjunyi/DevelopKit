//
//  DictionaryExtensions.swift
//  DevelopKit
//
//  Created by 杨俊艺 on 2026/6/24.
//

import Foundation

public extension Dictionary {
	
	/// 检查字典里面是否有某个 key
	func has(_ key: Key) -> Bool {
		return index(forKey: key) != nil
	}
	
	/// 检验 Dictionary 中是否存在某个key的值
	/// - Parameter key: 待检验的 key
	/// - Returns: 检验结果的布尔值
	func hasValue(key: Key) -> Bool {
		return self[key] != nil
	}
	
	/// 字典的key或者value组成的数组
	/// - Parameter map: map
	/// - Returns: 数组
	func toArray<V>(_ map: (Key, Value) -> V) -> [V] {
		return self.map(map)
	}
	
	/// 字典里面所有的key
	/// - Returns: key 数组
	func allKeys() -> [Key] {
		/*
		 shuffled：不会改变原数组，返回一个新的随机化的数组。  可以用于let 数组
		 */
		return self.keys.shuffled()
	}
	
	/// 字典里面所有的value
	/// - Returns: value 数组
	func allValues() -> [Value] {
		return self.values.shuffled()
	}
	
	///设置value
	subscript<Result>(key: Key, as type: Result.Type) -> Result? {
		get {
			return self[key] as? Result
		}
		set {
			// 如果传⼊ nil, 就删除现存的值。
			guard let value = newValue else {
				self[key] = nil
				return
			}
			// 如果类型不匹配，就忽略掉。
			guard let value2 = value as? Value else {
				return
			}
			self[key] = value2
		}
	}
	
	/// 设置value
	/// - Parameters:
	///   - keys: key链
	///   - newValue: 新的value
	@discardableResult
	mutating func setValue(keys: [String], newValue: Any) -> Bool {
		guard keys.count > 1 else {
			guard keys.count == 1, let key = keys[0] as? Dictionary<Key, Value>.Keys.Element else {
				return false
			}
			self[key] = (newValue as! Value)
			return true
		}
		guard let key = keys[0] as? Dictionary<Key, Value>.Keys.Element, self.keys.contains(key), var value1 = self[key] as? [String: Any] else {
			return false
		}
		let result = Dictionary<String, Any>.value(keys: Array(keys[1..<keys.count]), oldValue: &value1, newValue: newValue)
		self[key] = (value1 as! Value)
		return result
	}
	
	/// 字典深层次设置value
	/// - Parameters:
	///   - keys: key链
	///   - oldValue: 字典
	///   - newValue: 新的值
	@discardableResult
	private static func value(keys: [String], oldValue: inout [String: Any], newValue: Any) -> Bool {
		guard keys.count > 1 else {
			oldValue[keys[0]] = newValue
			return true
		}
		guard var value1 = oldValue[keys[0]] as? [String : Any] else { return false}
		let key = Array(keys[1..<keys.count])
		let result = value(keys: key, oldValue: &value1, newValue: newValue)
		oldValue[keys[0]] = value1
		return result
	}
}

public extension Dictionary {
	/// 转json字符串
	var toJson: String? {
		if let jsonData = try? JSONSerialization.data(withJSONObject: self, options: .prettyPrinted) {
			return String(data: jsonData, encoding: .utf8)
		}
		return nil
	}
}
