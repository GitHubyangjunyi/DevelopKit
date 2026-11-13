//
//  StringExtensions.swift
//  DevelopKit
//
//  Created by 杨俊艺 on 2026/6/4.
//

import Foundation

// MARK: - 针对MacAddress的单独扩展
public extension String {
	
	/// 转换安卓格式的MAC地址为iOS格式（移除冒号并转大写）| 例如：将 "AA:BB:CC:DD" 转换为 "AABBCCDD"
	var formattedMacAddress: String {
		self.replace(of: ":", with: "").uppercased()
	}
	
	/// 把本地不带冒号的mac码添加冒号
	var addSeparatorToMac: String {
		stride(from: 0, to: self.count, by: 2).map { index in
			let start = self.index(self.startIndex, offsetBy: index)
			let end = self.index(start, offsetBy: 2, limitedBy: self.endIndex) ?? self.endIndex
			return String(self[start..<end])
		}
		.joined(separator: ":")
	}
	
	/// 获取MAC地址的最后4位字符
	var lastFourCharacters: String {
		let new = self.replace(of: ":", with: "")
		guard new.count > 4 else { return new }
		return new.sub(from: new.count - 4)
	}
}

public extension String {
	var characterSet: CharacterSet {
		CharacterSet(charactersIn: self)
	}
	
	static var randomUUID: String {
		UUID().uuidString
	}
}

public extension String {
	///  2个字节的十六进制，第一个字节代表小数点前的大版本号，第二个字节代表小数点后的小版本（转为十进制，小于10需要补位0）
	var hexToDecimalString: String {
		guard self.count >= 4 else { return .empty } // 确保字符串长度至少为4，即两个字节
		let integerPart = Int(self.prefix(2), radix: 16) ?? 0
		let fractionalPart = Int(self.suffix(2), radix: 16) ?? 0
		let decimalValue = Double(integerPart) + Double(fractionalPart) / 100.0
		return String(format: "%.2f", decimalValue)
	}
}

// MARK: 使用字符串抛出错误信息 https://www.hackingwithswift.com/example-code/language/how-to-throw-errors-using-strings
extension String: @retroactive Error {}
extension String: @retroactive LocalizedError {
	public var errorDescription: String? { return self }
}

public extension String {
	/// 首字符大写
	var capitalizingFirstLetter: String {
		return prefix(1).capitalized + dropFirst()
	}
}


public extension String {
	/// 判断字符串是否满足字符集中的字符(严格匹配)
	/// - Parameters:
	///   - characterSet: 匹配的字符集
	///   - options: 匹配选项
	/// - Returns: 检查结果
	func match(_ characterSet: CharacterSet, options: CompareOptions = []) -> Bool {
		rangeOfCharacter(from: characterSet.inverted, options: options) == .none
	}
	
	/// 字符串中是否包含指定字符集中的字符
	/// - Parameters:
	///   - characterSet: 匹配的字符集
	///   - options: 匹配选项
	/// - Returns: 检查结果
	func containsCharacter(in characterSet: CharacterSet, options: CompareOptions = []) -> Bool {
		rangeOfCharacter(from: characterSet, options: options) != .none
	}
}

// MARK: - 字符串截取的操作
public extension ExpressibleByStringLiteral {
	/// 校验字符串位置是否合理，并返回String.Index
	/// - Parameter original: 位置
	/// - Returns: String.Index
	func validIndex(original: Int) -> String.Index {
		switch original {
		case ...(self as! String).startIndex.utf16Offset(in: self as! String):
			return (self as! String).startIndex
		case (self as! String).endIndex.utf16Offset(in: self as! String)...:
			return (self as! String).endIndex
		default:
			return (self as! String).index((self as! String).startIndex, offsetBy: original > (self as! String).count ? (self as! String).count : original)
		}
	}
	/// 截取字符串从开始到 index
	/// - Parameter index: 截取到的位置
	/// - Returns: 截取后的字符串
	func sub(to index: Int) -> String {
		let end_Index = validIndex(original: index)
		return String((self as! String)[(self as! String).startIndex ..< end_Index])
	}
	
	/// 截取字符串从index到结束
	/// - Parameter index: 截取结束的位置
	/// - Returns: 截取后的字符串
	func sub(from index: Int) -> String {
		let start_index = validIndex(original: index)
		return String((self as! String)[start_index ..< (self as! String).endIndex])
	}
	
	/// 获取指定位置和大小的字符串
	/// - Parameters:
	///   - start: 开始位置
	///   - length: 长度
	/// - Returns: 截取后的字符串
	func sub(start: Int, length: Int = -1) -> String {
		var len = length
		if len == -1 || (start + length) > (self as! String).count {
			len = (self as! String).count - start
		}
		let st = (self as! String).index((self as! String).startIndex, offsetBy: start)
		let en = (self as! String).index(st, offsetBy: len)
		let range = st ..< en
		return String((self as! String)[range]) // .substring(with:range)
	}
	
	/**
	 CountableClosedRange：可数的闭区间，如 0...2
	 CountableRange：可数的开区间，如 0..<2
	 ClosedRange：不可数的闭区间，如 0.1...2.1
	 Range：不可数的开居间，如 0.1..<2.1
	 */
	/// 切割字符串(区间范围 前闭后开)
	/// - Parameter range: 范围
	/// - Returns: 切割后的字符串
	func slice(_ range: CountableRange<Int>) -> String {
		// 如 slice(2..<6)
		/**
		 upperBound（上界）
		 lowerBound（下界）
		 */
		let startIndex = validIndex(original: range.lowerBound)
		let endIndex = validIndex(original: range.upperBound)
		guard startIndex < endIndex else {
			return ""
		}
		return String((self as! String)[startIndex ..< endIndex])
	}
	
	/// 返回(第一次/最后一次)出现的指定子字符串在此字符串中的索引，如果内部不存在该字符串则返回 -1
	/// - Parameters:
	///   - sub: 子字符串
	///   - backwards: 如果backwards参数设置为true，则返回最后出现的位置
	/// - Returns: 位置
	private func position(of sub: String, backwards: Bool = false) -> Int {
		var pos = -1
		if let range = (self as! String).range(of: sub, options: backwards ? .backwards : .literal) {
			if !range.isEmpty {
				pos = (self as! String).distance(from: (self as! String).startIndex, to: range.lowerBound)
			}
		}
		return pos
	}
}

public extension ExpressibleByStringLiteral {
	
	/// 字符串的长度
	var length: Int {
		let string = self as! String
		return string.count
	}
}

public extension ExpressibleByStringLiteral {
	/// 去掉所有空格
	var removeAllSapce: String {
		return (self as! String).replacingOccurrences(of: " ", with: "", options: .literal, range: nil)
	}
	
	///是否是邮箱
	var isEmailCode: Bool {
		return (self as! String).range(of: "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}", options: .regularExpression, range: nil, locale: nil) != nil
	}
	
	/// 是否是手机号
	var isPhoneCode: Bool {
		guard !(self as! String).isEmpty else { return false }
		//手机号以13-19[0-9]开头，八个 \d 数字字符
		let phoneRegix = "^((1[3-9][0-9]))\\d{8}$"
		let phoneTest = NSPredicate(format: "SELF MATCHES %@", phoneRegix)
		return phoneTest.evaluate(with: self)
	}
	
	/// 是否包含中文
	var containsChinese: Bool {
		guard let str = (self as? String), str.isNotEmpty else { return false }
		let pattern = "\\p{Script=Han}"
		let regex = try? NSRegularExpression(pattern: pattern)
		let range = NSRange(location: 0, length: str.utf16.count)
		return regex?.firstMatch(in: str, options: [], range: range) != nil
	}
	
	/// 某个字符使用某个字符替换掉
	/// - Parameters:
	///   - originalString: 原始字符
	///   - replacingString: 替换后的字符
	/// - Returns: 替换后的整体字符串
	func replace(of originalString: String, with replacingString: String = "") -> String {
		return (self as! String).replacingOccurrences(of: originalString, with: replacingString)
	}
	
	/// 字符串指定range替换
	/// - Parameters:
	///   - range: range
	///   - replacingString: 指定范围内新的字符串
	/// - Returns: 返回新的字符串
	func replacingCharacters(range: NSRange, replacingString: String = "") -> String {
		return ((self as! String) as NSString).replacingCharacters(in: range, with: replacingString)
	}
}

public extension Optional where Wrapped: ExpressibleByStringLiteral {
	var orEmpty: Wrapped { self ?? "" }
	
	var isNotEmptyString: Bool {
		return !isEmptyString
	}
	/// 判断Optional<String>类型是否为空(.none或Wrapped为空字符串)
	var isEmptyString: Bool {
		switch self {
		case .some(let wrapped): return (wrapped as! String).isEmpty
		case .none: return true
		}
	}
	
	/// 返回有效的字符串或.none
	var validStringOrNone: Self {
		isEmptyString ? .none : unsafelyUnwrapped
	}
}
