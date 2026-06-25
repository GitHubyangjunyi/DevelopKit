//
//  PHAuthorizationStatus+Rx.swift
//  DevelopKit
//
//  Created by 杨俊艺 on 2026/6/25.
//

import Foundation
import AVFoundation
import RxSwift

public extension AVAuthorizationStatus {
	/// 检查当前状态并根据当前状态请求权限
	static func checkAndRequestAccess(for mediaType: AVMediaType) -> Observable<AVAuthorizationStatus> {
		currentStatusFor(mediaType).asObservable().flatMap { currentStatus in
			switch currentStatus {
			case .notDetermined:
				return AVAuthorizationStatus.requestAccess(for: mediaType).asObservable()
			default:
				return Observable.just(currentStatus)
			}
		}
	}
	
	/// 当前相机状态,不请求权限
	static var currentVideoStatus: Infallible<AVAuthorizationStatus> {
		currentStatusFor(.video).asInfallible(onErrorJustReturn: .denied)
	}
	
	/// 查询当前相机权限,如果为第一次请求则请求权限
	static var checkVideoStatus: Infallible<AVAuthorizationStatus> {
		requestAccess(for: .video).asInfallible(onErrorJustReturn: .denied)
	}
	
	/// 查询当前状态,如果为第一次请求则请求权限
	/// - Parameter mediaType: 类型
	/// - Returns: Single<AVAuthorizationStatus>
	static func requestAccess(for mediaType: AVMediaType) -> Single<AVAuthorizationStatus> {
		Single.create { observer in
			let currentStatus = AVCaptureDevice.authorizationStatus(for: mediaType)
			switch currentStatus {
			case .notDetermined:
				AVCaptureDevice.requestAccess(for: .video) { authorized in
					/// 注意:这里是非主线程
					observer(.success(authorized ? .authorized : .denied))
				}
			default:
				observer(.success(currentStatus))
			}
			return Disposables.create()
		}
		.observe(on: MainScheduler.instance)
	}
	
	/// 只查询当前状态,不请求权限
	/// - Parameter mediaType: 类型
	/// - Returns: Single<AVAuthorizationStatus>
	static func currentStatusFor(_ mediaType: AVMediaType) -> Single<AVAuthorizationStatus> {
		Single.just(AVCaptureDevice.authorizationStatus(for: mediaType))
	}
}
