//
//  ObservableConvertibleType+BindErrorIgnored.swift
//  DevelopKit
//
//  Created by 杨俊艺 on 2026/9/29.
//

import Foundation
import RxSwift

public extension ObservableType {
	/// 绑定忽略Error事件的序列
	/// 错误事件由上层调用.trackError(ErrorTracker)处理错误
	/// - Parameter observers: 观察者们
	/// - Returns: Disposable
	func bindErrorIgnored<Observer: ObserverType>(to observers: Observer...) -> Disposable where Observer.Element == Element {
		subscribe { nextElement in
			observers.forEach { observer in
				observer.onNext(nextElement)
			}
		} onError: { error in
			print("Bind ignored error: \(error)")
		}
	}
}
