import Flutter
import UIKit
import Firebase
import WidgetKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private let questionWidgetChannelName = "com.turskyi.lifecoach/question_widget"
  private var questionWidgetChannelConfigured = false

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    FirebaseApp.configure()
    let didLaunch = super.application(application, didFinishLaunchingWithOptions: launchOptions)
    configureQuestionWidgetChannel()
    return didLaunch
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
  }

  private func configureQuestionWidgetChannel() {
    guard !questionWidgetChannelConfigured,
          let controller = window?.rootViewController as? FlutterViewController else {
      return
    }
    questionWidgetChannelConfigured = true
    let channel = FlutterMethodChannel(
      name: questionWidgetChannelName,
      binaryMessenger: controller.binaryMessenger
    )
    channel.setMethodCallHandler { call, result in
      guard call.method == "syncLanguage" else {
        result(FlutterMethodNotImplemented)
        return
      }
      guard let language = call.arguments as? String,
            QuestionWidgetStore().setLanguage(language) else {
        result(FlutterError(
          code: "widget_state_unavailable",
          message: "Unable to write the selected language to the Life Coach widget App Group.",
          details: nil
        ))
        return
      }
      WidgetCenter.shared.reloadAllTimelines()
      result(nil)
    }
  }
}
