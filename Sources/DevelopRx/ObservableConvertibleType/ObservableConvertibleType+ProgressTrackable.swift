//
//  ObservableConvertibleType+ProgressTrackable.swift
//  DevelopKit
//
//  Created by 杨俊艺 on 2026/9/29.
//

import Foundation
import RxSwift

public extension ObservableConvertibleType where Element: ProgressTrackable {
	func trackProgress(_ tracker: any ProgressTracker) -> Observable<Element> {
		asObservable().do {
			[weak tracker] element in
			tracker?.trackProgress(element.progress)
		} onError: {
			[weak tracker] _ in
			tracker?.trackProgress(.none)
		} onCompleted: {
			[weak tracker] in
			tracker?.trackProgress(1.0)
		}
	}
}
