//
//  UIScreenExtensions.swift
//  DevelopKit
//
//  Created by 杨俊艺 on 2026/6/6.
//

import UIKit
import DevelopFoundation

extension UIScreen: GDCompatible {}

// MARK: - 当前屏幕的宽和高，避免和系统的属性冲突，采用命名空间处理
public extension GD where Base: UIScreen {
	/// 获取屏幕的宽度
	static var width: CGFloat {
		return UIScreen.main.bounds.size.width
	}
	
	/// 获取屏幕的高度
	static var height: CGFloat {
		return UIScreen.main.bounds.size.height
	}
}

public extension UIScreen {
	/// 导航栏高度
	static var navBarHeight: CGFloat {
		return 44.0
	}
	
	/// 底部导航栏高度
	static var tabBarHeight: CGFloat {
		return 49.0
	}
}

public extension UIScreen {
	/// 是否横屏
	static var isLandscape: Bool {
		return UIApplication.shared.windows.first?.windowScene?.interfaceOrientation.isLandscape ?? false
	}
}
