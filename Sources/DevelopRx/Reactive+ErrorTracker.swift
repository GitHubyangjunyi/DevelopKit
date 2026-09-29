//
//  Reactive+ErrorTracker.swift
//  DevelopKit
//
//  Created by 杨俊艺 on 2026/9/29.
//

import Foundation
import RxSwift
import RxCocoa

public extension Reactive where Base: ErrorTracker {
	var errorConsumer: Binder<Error?> {
		Binder(base, scheduler: MainScheduler.asyncInstance) { weakBase, error in
			weakBase.trackError(error, isFatal: false)
		}
	}
	
	var fatalErrorConsumer: Binder<Error?> {
		Binder(base, scheduler: MainScheduler.asyncInstance) { weakBase, error in
			weakBase.trackError(error, isFatal: true)
		}
	}
}
