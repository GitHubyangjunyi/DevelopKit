//
//  StringExtensions.swift
//  DevelopKit
//
//  Created by 杨俊艺 on 2026/6/4.
//

import Foundation

public extension String {
	var characterSet: CharacterSet {
		CharacterSet(charactersIn: self)
	}
	
	/// base64 解码
	var base64Decode: String? {
		guard let data = Data(base64Encoded: self) else { return nil }
		return String(data: data, encoding: .utf8)
	}
	
	/// base64 编码
	var base64Encode: String {
		return Data(utf8).base64EncodedString()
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
	
	mutating func capitalizeFirstLetter() {
		self = self.capitalizingFirstLetter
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
	
	/// 子字符串第一次出现的位置
	/// - Parameter sub: 子字符串
	/// - Returns: 返回字符串的位置（如果内部不存在该字符串则返回 -1）
	func positionFirst(of sub: String) -> Int {
		return position(of: sub)
	}
	
	/// 子字符串第一次出现的位置
	/// - Parameter sub: 子字符串
	/// - Returns: 返回字符串的位置（如果内部不存在该字符串则返回 -1）
	func positionLast(of sub: String) -> Int {
		return position(of: sub, backwards: true)
	}
	
	/// 获取某个位置的字符串
	/// - Parameter index: 位置
	/// - Returns: 某个位置的字符串
	func indexString(index: Int) -> String  {
		return slice((index ..< index + 1))
	}
	
	/// 字符串拆分为字符串数组
	/// - Parameter length: 步长
	/// - Returns: description
	func splitStringArray(length: Int) -> [String] {
		let string = (self as! String)
		var subStrings: [String] = []
		guard string.count > length else {
			return subStrings
		}
		// 当前截取的位置
		var currentLength = 0
		while currentLength < string.count {
			if (currentLength + length) > string.count {
				subStrings.append(string.sub(from: currentLength))
			} else {
				let value = string.sub(start: currentLength, length: length)
				subStrings.append(value)
			}
			currentLength = currentLength + 2
		}
		return subStrings
	}
	
	/// 字符串长度不足前面补0
	func prefixAddZero(_ length: Int) -> String {
		return insufficientLengthAdZero(length)
	}
	
	/// 字符串长度不足后面补0
	func suffixAddZero(_ length: Int) -> String {
		return insufficientLengthAdZero(length, isPrefixAddZer: false)
	}
	
	// MARK: 字符串长度不足补0
	/// 字符串长度不足后面补0
	private func insufficientLengthAdZero(_ length: Int, isPrefixAddZer: Bool = true) -> String {
		let string = self as! String
		guard string.count < length else {
			return string
		}
		let zero = String(repeating: "0", count: length - string.count)
		return isPrefixAddZer ? (zero + string) : (string + zero)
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
	
	/// 判断是否包含某个子串
	/// - Parameter find: 子串
	/// - Returns: Bool
	func contains(_ find: String) -> Bool {
		return (self as? String)?.range(of: find) != nil
	}
	
	///  判断是否包含某个子串 -- 忽略大小写
	/// - Parameter find: 子串
	/// - Returns: Bool
	func containsIgnoringCase(_ find: String) -> Bool {
		return (self as? String)?.range(of: find, options: .caseInsensitive) != nil
	}
	
	/// 将16进制字符串转为Int
	var hexInt: Int {
		return Int(self as! String, radix: 16) ?? 0
	}
	
	/// 字符串根据某个字符进行分隔成数组
	/// - Parameter char: 分隔符
	/// - Returns: 分隔后的数组
	func separatedByString(with char: String) -> Array<String> {
		let arraySubstrings = (self as! String).components(separatedBy: char)
		let arrayStrings: [String] = arraySubstrings.compactMap { "\($0)" }
		return arrayStrings
	}
	
	/// 每 n 个字符后插入一些字符或字符串
	/// - Parameters:
	///   - length:  n 个字符
	///   - separator:  插入的字符或字符串
	/// - Returns: 格式化后的字符
	func splitByLength(length: Int, withSeparator separator: String) -> String {
		let content = (self as! String)
		var result: [String] = []
		var startIndex = content.startIndex
		while startIndex < content.endIndex {
			let endIndex = content.index(startIndex, offsetBy: length, limitedBy: content.endIndex) ?? content.endIndex
			result.append(String(content[startIndex..<endIndex]))
			startIndex = endIndex
		}
		return result.joined(separator: separator)
	}
}

public extension ExpressibleByStringLiteral {
	
	/// 去除字符串前后的 空格
	var removeBeginEndAllSapcefeed: String {
		let resultString = (self as! String).trimmingCharacters(in: CharacterSet.whitespaces)
		return resultString
	}
	
	/// 去除字符串前后的 换行
	var removeBeginEndAllLinefeed: String {
		let resultString = (self as! String).trimmingCharacters(in: CharacterSet.newlines)
		return resultString
	}
	
	/// 去除字符串前后的 换行和空格
	var removeBeginEndAllSapceAndLinefeed: String {
		var resultString = (self as! String).trimmingCharacters(in: CharacterSet.whitespaces)
		resultString = resultString.trimmingCharacters(in: CharacterSet.newlines)
		return resultString
	}
	
	/// 去掉所有空格
	var removeAllSapce: String {
		return (self as! String).replacingOccurrences(of: " ", with: "", options: .literal, range: nil)
	}
	
	/// 去掉所有换行
	var removeAllLinefeed: String {
		return (self as! String).replacingOccurrences(of: "\n", with: "", options: .literal, range: nil)
	}
	
	/// 去掉所有的空格 和 换行
	var removeAllLineAndSapcefeed: String {
		// 去除所有的空格
		var resultString = (self as! String).replacingOccurrences(of: " ", with: "", options: .literal, range: nil)
		// 去除所有的换行
		resultString = resultString.replacingOccurrences(of: "\n", with: "", options: .literal, range: nil)
		return resultString
	}
	
	/// 是否是 0-9 的数字，也不包含小数点
	/// - Returns: 结果
	func isValidNumber() -> Bool {
		/// 0-9的数字，也不包含小数点
		let rst: String = (self as! String).trimmingCharacters(in: .decimalDigits)
		if rst.count > 0 {
			return false
		}
		return true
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
	
	/// url 进行编码
	/// - Returns: 返回对应的URL
	func urlEncode() -> String {
		// 为了不把url中一些特殊字符也进行转换(以%为例)，自己添加到字符集中
		var charSet = CharacterSet.urlQueryAllowed
		charSet.insert(charactersIn: "%")
		return (self as! String).addingPercentEncoding(withAllowedCharacters: charSet) ?? ""
	}
	
	/// url解码
	func urlDecode() -> String {
		return (self as! String).removingPercentEncoding ?? ""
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
	
	/// 删除指定的字符
	/// - Parameter characterString: 指定的字符
	/// - Returns: 返回删除后的字符
	func removeCharacter(characterString: String) -> String {
		let characterSet = CharacterSet(charactersIn: characterString)
		return (self as! String).trimmingCharacters(in: characterSet)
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
	/// 返回有效的字符串或空字符串
	var validString: Wrapped {
		isEmptyString ? "" : unsafelyUnwrapped
	}
	
	func validStringOr(_ defaultValue: Wrapped) -> Wrapped {
		validStringOrNone.or(defaultValue)
	}
	
	/// 返回有效的字符串或.none
	var validStringOrNone: Self {
		isEmptyString ? .none : unsafelyUnwrapped
	}
}
