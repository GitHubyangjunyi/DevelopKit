//
//  Encodable+Pretty.swift
//  DevelopKit
//
//  Created by 杨俊艺 on 2026/7/3.
//

import Foundation

public extension Encodable {
	/// 方便打印查看的JSON数据
	var prettyJSON: String {
		let encoder = JSONEncoder()
		encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
		if let data = try? encoder.encode(self),
		   let string = String(data: data, encoding: .utf8) {
			return string
		}
		return "{}"
	}
}
