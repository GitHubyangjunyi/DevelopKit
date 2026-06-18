//
//  NibLoadable.swift
//  DevelopKit
//
//  Created by 杨俊艺 on 2026/6/12.
//

import UIKit

/// 加载Nib View
protocol NibLoadable { }

/// 加载xib
extension NibLoadable where Self: UIView {
	static func loadFromNib(_ nibname: String? = nil, index: Int = 0) -> Self {
		let loadName = nibname == nil ? "\(Self.self)" : nibname!
		return Bundle.main.loadNibNamed(loadName, owner: nil, options: nil)![index] as! Self
	}
}
