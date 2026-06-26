//
//  UIFontExtensions.swift
//  DevelopKit
//
//  Created by 杨俊艺 on 2026/6/26.
//

import UIKit

public extension UIFont {
	/// 打印所有字体
	static func printAvailableFonts() {
		for family in UIFont.familyNames {
			print("字体族: \(family)")
			for fontName in UIFont.fontNames(forFamilyName: family) {
				print(" - \(fontName)")
			}
		}
	}
}
