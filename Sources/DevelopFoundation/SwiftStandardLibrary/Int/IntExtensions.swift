//
//  IntExtensions.swift
//  DevelopKit
//
//  Created by 杨俊艺 on 2026/6/25.
//

import Foundation

// MARK: -- 整数转十六进制颜色字符串
public extension Int {
	/// 0-255整数色温（单位：100）的色温转UIColor | 例如：3000K --> #FFB16D
	var temperatureColorHex: String {
		// 计算红色通道值
		var red = 255
		if self <= 66 {
			red = 255
		} else {
			let temp = CGFloat(self) - 60
			red = Int(329.698727446 * pow(temp, -0.1332047592))
			if red < 0 {
				red = 0
			}
			if red > 255 {
				red = 255
			}
		}
		// 计算绿色通道值
		var green = 0
		if self <= 66 {
			let temp = CGFloat(self)
			green = Int(99.4708025861 * log(temp) - 161.1195681661)
			if green < 0 {
				green = 0
			}
			if green > 255 {
				green = 255
			}
		} else {
			let temp = CGFloat(self) - 60
			green = Int(288.1221695283 * pow(temp, -0.0755148492))
			if green < 0 {
				green = 0
			}
			if green > 255 {
				green = 255
			}
		}
		
		// 计算蓝色通道值
		var blue = 255
		
		if self >= 66 {
			blue = 255
		} else {
			if self <= 19 {
				blue = 0
			} else {
				let temp = CGFloat(self) - 10
				blue = Int(138.5177312231 * log(temp) - 305.0447927307)
				if blue < 0 {
					blue = 0
				}
				if blue > 255 {
					blue = 255
				}
			}
		}
		let redValue = String(format: "%02X", red)
		let greenValue = String(format: "%02X", green)
		let blueValue = String(format: "%02X", blue)
		let hexColor = "#\(redValue)\(greenValue)\(blueValue)"
		return hexColor
	}
}
