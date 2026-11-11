//
//  CharacterSetExtensions.swift
//  DevelopKit
//
//  Created by 杨俊艺 on 2026/6/6.
//

import Foundation

extension CharacterSet: @retroactive ExpressibleByStringLiteral {
	public typealias StringLiteralType = String
	
	public init(stringLiteral value: StringLiteralType) {
		self.init(charactersIn: value)
	}
}

public extension CharacterSet {
	static func + (lhs: CharacterSet, rhs: CharacterSet) -> CharacterSet {
		lhs.union(rhs)
	}
	
	static func + (lhs: String, rhs: CharacterSet) -> CharacterSet {
		lhs.characterSet.union(rhs)
	}
	
	static func + (lhs: CharacterSet, rhs: String) -> CharacterSet {
		lhs.union(rhs.characterSet)
	}
	
	static func ~= (lhs: Character, rhs: CharacterSet) -> Bool {
		rhs.contains(lhs)
	}
	
	/// 检查字符是否存在于字符集中
	/// - Parameter character: 字符
	/// - Returns: 是否包含
	func contains(_ character: Character) -> Bool {
		character.unicodeScalars.allSatisfy(contains)
	}
	
	/// 阿拉伯数字 | 0-9
	static let arabicNumbers = CharacterSet(charactersIn: "0123456789")
	
	/// 点 | 小数点 | 英文句号
	static let dot = CharacterSet(charactersIn: ".")
	
	/// 整数(正整数\0\负整数) | 阿拉伯数字 + 负号("-")
	static let integer = arabicNumbers.union("-")
}
