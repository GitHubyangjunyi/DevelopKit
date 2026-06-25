//
//  UIColorExtensions.swift
//  DevelopKit
//
//  Created by 杨俊艺 on 2026/6/25.
//

import UIKit
import DevelopFoundation

public extension UIColor {
	/// 根据 RGBA 设置颜色颜色
	/// - Parameters:
	///   - r: red 颜色值
	///   - g: green颜色值
	///   - b: blue颜色值
	///   - alpha: 透明度
	convenience init(r: CGFloat, g: CGFloat, b: CGFloat, alpha: CGFloat = 1.0) {
		self.init(red: r / 255.0, green: g / 255.0, blue: b / 255.0, alpha: alpha)
	}
}

// MARK: - 色域图XY转Color
public extension UIColor {
	/// XY坐标创建颜色
	/// - Parameters:
	///   - x: 0...0.8
	///   - y: 0...0.9
	public convenience init(x: Double, y: Double) {
		let z = 1.0 - x - y
		let Y = 1.0
		let X = (Y / y) * x
		let Z = (Y / y) * z
		/// sRGB D65 CONVERSION
		var r = X  * 3.2406 - Y * 1.5372 - Z * 0.4986
		var g = -X * 0.9689 + Y * 1.8758 + Z * 0.0415
		var b = X  * 0.0557 - Y * 0.2040 + Z * 1.0570
		
		if r > b && r > g && r > 1.0 {
			// red is too big
			g = g / r
			b = b / r
			r = 1.0
		} else if g > b && g > r && g > 1.0 {
			// green is too big
			r = r / g
			b = b / g
			g = 1.0
		} else if b > r && b > g && b > 1.0 {
			// blue is too big
			r = r / b
			g = g / b
			b = 1.0
		}
		// Apply gamma correction
		r = r <= 0.0031308 ? 12.92 * r : (1.0 + 0.055) * pow(r, (1.0 / 2.4)) - 0.055
		g = g <= 0.0031308 ? 12.92 * g : (1.0 + 0.055) * pow(g, (1.0 / 2.4)) - 0.055
		b = b <= 0.0031308 ? 12.92 * b : (1.0 + 0.055) * pow(b, (1.0 / 2.4)) - 0.055
		if r > b && r > g {
			// red is biggest
			if (r > 1.0) {
				g = g / r
				b = b / r
				r = 1.0
			}
		} else if g > b && g > r {
			// green is biggest
			if g > 1.0 {
				r = r / g
				b = b / g
				g = 1.0
			}
		} else if b > r && b > g {
			// blue is biggest
			if b > 1.0 {
				r = r / b
				g = g / b
				b = 1.0
			}
		}
		/// 限制在0...1范围内避免出现负值导致错误
		let range = (0.0...1.0)
		let cr = range.constrainedValue(r)
		let cg = range.constrainedValue(g)
		let cb = range.constrainedValue(b)
		self.init(red: cr, green: cg, blue: cb, alpha: 1.0)
	}
}

public extension UIColor {
	/// UIColor 转  十六进制颜色的字符串
	var hexString: String? {
		var red: CGFloat = 0
		var green: CGFloat = 0
		var blue: CGFloat = 0
		var alpha: CGFloat = 0
		
		let multiplier = CGFloat(255.999999)
		
		guard self.getRed(&red, green: &green, blue: &blue, alpha: &alpha) else {
			return nil
		}
		
		if alpha == 1.0 {
			return String(
				format: "#%02lX%02lX%02lX",
				Int(red * multiplier),
				Int(green * multiplier),
				Int(blue * multiplier)
			)
		} else {
			return String(
				format: "#%02lX%02lX%02lX%02lX",
				Int(red * multiplier),
				Int(green * multiplier),
				Int(blue * multiplier),
				Int(alpha * multiplier)
			)
		}
	}
	
	/// 随机色
	static var randomColor: UIColor {
		return UIColor(r: CGFloat(arc4random()%256), g: CGFloat(arc4random()%256), b: CGFloat(arc4random()%256), alpha: 1.0)
	}
}

public extension UIColor {
	/// 返回HSBA模式颜色值
	var hsba: (hue: CGFloat, saturation: CGFloat, brightness: CGFloat, alpha: CGFloat) {
		var h: CGFloat = 0
		var s: CGFloat = 0
		var b: CGFloat = 0
		var a: CGFloat = 0
		self.getHue(&h, saturation: &s, brightness: &b, alpha: &a)
		return (h * 360, s * 100, b, a)
	}
	
	/// Int类型 Hue | Sat
	var intHSB: (hue: Int, sat: Int) {
		return (
			hsba.hue.rounded().int,
			hsba.saturation.rounded().int
		)
	}
}

/// GodoxKNOWLED  颜色扩展
public struct ARGB {
	var alpha: CGFloat = 1.0
	var red: CGFloat
	var green: CGFloat
	var blue: CGFloat
}

public extension Int {
	/// 使用方式  0xFFFFFF.cgColor
	var cgColor: CGColor {
		return uiColor.cgColor
	}
	/// 使用方式  0xFFFFFF.uiColor
	var uiColor: UIColor {
		guard let aRGB else { return .clear }
		return UIColor(red: aRGB.red, green: aRGB.green, blue: aRGB.blue, alpha: aRGB.alpha)
	}
	
	/// 整型 -> ARGB
	var aRGB: ARGB? {
		let maxRGB = 0xFF_FF_FF
		let maxARGB = 0xFF_FF_FF_FF
		switch self {
		case 0...maxRGB:
			/// 不带透明度的情况
			let red     = CGFloat((self & 0xFF_00_00) >> 16) / 0xFF
			let green   = CGFloat((self & 0x00_FF_00) >>  8) / 0xFF
			let blue    = CGFloat( self & 0x00_00_FF       ) / 0xFF
			return ARGB(red: red, green: green, blue: blue)
		case maxRGB.number...maxARGB:
			/// 带透明度的情况
			let alpha   = CGFloat((self & 0xFF_00_00_00) >> 24) / 0xFF
			let red     = CGFloat((self & 0x00_FF_00_00) >> 16) / 0xFF
			let green   = CGFloat((self & 0x00_00_FF_00) >>  8) / 0xFF
			let blue    = CGFloat( self & 0x00_00_00_FF       ) / 0xFF
			return ARGB(alpha: alpha, red: red, green: green, blue: blue)
		default:
			/// 其他情况
			return nil
		}
	}
}

private extension UIColor {
	/// 根据 十六进制字符串 颜色获取 RGB
	/// - Parameter hexString: 十六进制颜色的字符串，如：#3CB371 或者 ##3CB371 -> 60,179,113
	/// - Returns: 返回 RGB
	static func hexStringToColorRGB(hexString: String) -> (r: CGFloat, g: CGFloat, b: CGFloat) {
		// 1、判断字符串的长度是否符合
		guard hexString.count >= 6 else {
			return (0, 0, 0)
		}
		// 2、将字符串转成大写
		var tempHex = hexString.uppercased()
		// 检查字符串是否拥有特定前缀
		// hasPrefix(prefix: String)
		// 检查字符串是否拥有特定后缀。
		// hasSuffix(suffix: String)
		// 3、判断开头： 0x/#/##
		if tempHex.hasPrefix("0x") || tempHex.hasPrefix("0X") || tempHex.hasPrefix("##") {
			tempHex = String(tempHex[tempHex.index(tempHex.startIndex, offsetBy: 2)..<tempHex.endIndex])
		}
		if tempHex.hasPrefix("#") {
			tempHex = String(tempHex[tempHex.index(tempHex.startIndex, offsetBy: 1)..<tempHex.endIndex])
		}
		// 4、分别取出 RGB
		// FF --> 255
		var range = NSRange(location: 0, length: 2)
		let rHex = (tempHex as NSString).substring(with: range)
		range.location = 2
		let gHex = (tempHex as NSString).substring(with: range)
		range.location = 4
		let bHex = (tempHex as NSString).substring(with: range)
		// 5、将十六进制转成 255 的数字
		var r: UInt64 = 0, g: UInt64 = 0, b: UInt64 = 0
		Scanner(string: rHex).scanHexInt64(&r)
		Scanner(string: gHex).scanHexInt64(&g)
		Scanner(string: bHex).scanHexInt64(&b)
		return (r: CGFloat(r), g: CGFloat(g), b: CGFloat(b))
	}
	
	/// 根据 十六进制值 颜色获取 RGB， 如：0x3CB371 -> 60,179,113
	/// - Parameter hexInt: 十六进制值，如：0x3CB37
	/// - Returns: 返回 RGB
	static func hexIntToColorRGB(hexInt: Int) -> (r: CGFloat, g: CGFloat, b: CGFloat) {
		let red: CGFloat = CGFloat(hexInt >> 16)
		let green: CGFloat = CGFloat((hexInt & 0xFF00) >> 8)
		let blue: CGFloat = CGFloat(hexInt & 0xFF)
		return (red, green, blue)
	}
}

public extension UIColor {
	/// 基于亮度的对比色（自动选择黑或白）
	public var contrastColor: UIColor {
		var red: CGFloat = 0
		var green: CGFloat = 0
		var blue: CGFloat = 0
		var alpha: CGFloat = 0
		
		if getRed(&red, green: &green, blue: &blue, alpha: &alpha) {
			// 计算亮度（感知亮度公式）
			let brightness = (red * 299 + green * 587 + blue * 114) / 1000
			return brightness > 0.5 ? .black : .white
		}
		
		var white: CGFloat = 0
		if getWhite(&white, alpha: &alpha) {
			return white > 0.5 ? .black : .white
		}
		return .black // 默认返回黑色
	}
}

extension UIColor: GDCompatible {}

public extension GD where Base: UIColor {
	/// Hex字符串转颜色
	/// - Parameters:
	///   - hexString: hexString
	///   - alpha: 透明度
	static func hexString(_ hexString: String, _ alpha: CGFloat = 1.0) -> UIColor {
		let rgb = UIColor.hexStringToColorRGB(hexString: hexString)
		return UIColor(r: rgb.r, g: rgb.g, b: rgb.b, alpha: alpha)
	}
}
