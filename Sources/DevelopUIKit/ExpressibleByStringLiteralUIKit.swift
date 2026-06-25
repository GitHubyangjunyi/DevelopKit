//
//  ExpressibleByStringLiteralUIKit.swift
//  DevelopKit
//
//  Created by 杨俊艺 on 2026/6/25.
//

import UIKit
import DevelopFoundation

extension String: GDCompatible {}

//MARK: -- 字符串和颜色的关系
public extension String {
	/// Hex字符串转为颜色
	var uiColor: UIColor {
		return UIColor.gd.hexString(self)
	}
}

public extension ExpressibleByStringLiteral {
	/// 十六进制字符串转十进制整数
	var decimal: Int {
		return Int(self as! String, radix: 16).orZero
	}
	
	/// 复制到粘贴板
	func copy() {
		UIPasteboard.general.string = (self as! String)
	}
}

// MARK: - 字符串UI的处理
public extension ExpressibleByStringLiteral {
	
	/// 对字符串(多行)指定出字体大小和最大的 Size，获取展示的 Size
	/// - Parameters:
	///   - font: 字体大小
	///   - size: 字符串的最大宽和高
	/// - Returns: 按照 font 和 Size 的字符的Size
	func rectSize(font: UIFont, size: CGSize) -> CGSize {
		let attributes = [NSAttributedString.Key.font: font]
		let option = NSStringDrawingOptions.usesLineFragmentOrigin
		let rect: CGRect = (self as! String).boundingRect(with: size, options: option, attributes: attributes, context: nil)
		return rect.size
	}
	
	/// 对字符串指定字体及Size，获取 (高度)
	/// - Parameters:
	///   - font: 字体的大小
	///   - size: 字体的size
	/// - Returns: 返回对应字符串的高度
	func rectHeight(font: UIFont, size: CGSize) -> CGFloat {
		return rectSize(font: font, size: size).height
	}
	
	/// 对字符串指定字体及Size，获取 (宽度)
	/// - Parameters:
	///   - font: 字体的大小
	///   - size: 字体的size
	/// - Returns: 返回对应字符串的宽度
	func rectWidth(font: UIFont, size: CGSize) -> CGFloat {
		return rectSize(font: font, size: size).width
	}
	
	/// 对字符串(单行)指定字体，获取 (Size)
	/// - Parameter font: 字体的大小
	/// - Returns: 返回单行字符串的 size
	func singleLineSize(font: UIFont) -> CGSize {
		let attrs = [NSAttributedString.Key.font: font]
		return (self as! String).size(withAttributes: attrs as [NSAttributedString.Key: Any])
	}
	
	/// 对字符串(单行)指定字体，获取 (width)
	/// - Parameter font: 字体的大小
	/// - Returns: 返回单行字符串的 width
	func singleLineWidth(font: UIFont) -> CGFloat {
		let attrs = [NSAttributedString.Key.font: font]
		return (self as! String).size(withAttributes: attrs as [NSAttributedString.Key: Any]).width
	}
	
	/// 对字符串(单行)指定字体，获取 (height)
	/// - Parameter font: 字体的大小
	/// - Returns: 返回单行字符串的 height
	func singleLineHeight(font: UIFont) -> CGFloat {
		let attrs = [NSAttributedString.Key.font: font]
		return (self as! String).size(withAttributes: attrs as [NSAttributedString.Key: Any]).height
	}
	
	/// 获取文本宽度,暂时过渡
	/// - Parameter font: font
	func getWidth(font : UIFont = UIFont.systemFont(ofSize: 17)) -> CGFloat {
		guard (self as! String).count > 0 else { return 0 }
		let size = CGSize(width:CGFloat.greatestFiniteMagnitude, height:0)
		let text = self as! NSString
		let rect = text.boundingRect(with: size, options:.usesLineFragmentOrigin, attributes: [NSAttributedString.Key.font : font], context: nil)
		return rect.size.width
	}
	
	/// 获取文本高度
	///
	/// - Parameters:
	///   - font: font
	///   - fixedWidth: fixedWidth
	func getHeight(font : UIFont = UIFont.systemFont(ofSize: 18), fixedWidth : CGFloat) -> CGFloat {
		guard (self as! String).count > 0 && fixedWidth > 0 else { return 0 }
		let size = CGSize(width:fixedWidth, height:CGFloat.greatestFiniteMagnitude)
		let text = self as! NSString
		let rect = text.boundingRect(with: size, options:.usesLineFragmentOrigin, attributes: [NSAttributedString.Key.font : font], context: nil)
		return rect.size.height
	}
}
