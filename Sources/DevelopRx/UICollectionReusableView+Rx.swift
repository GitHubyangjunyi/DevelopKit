//
//  UICollectionReusableView+Rx.swift
//  DevelopKit
//
//  Created by 杨俊艺 on 2026/6/25.
//

import UIKit
import RxSwift
import RxCocoa

extension Reactive where Base: UICollectionReusableView {
	var prepareForReuse: Observable<[Any]> {
		methodInvoked(#selector(UICollectionReusableView.prepareForReuse))
	}
}
