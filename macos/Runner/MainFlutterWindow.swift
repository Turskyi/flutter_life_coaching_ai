import Cocoa
import FlutterMacOS
import WidgetKit

class MainFlutterWindow: NSWindow {
  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    let windowFrame = self.frame
    self.contentViewController = flutterViewController
    self.setFrame(windowFrame, display: true)

    RegisterGeneratedPlugins(registry: flutterViewController)
    configureQuestionWidgetChannel(for: flutterViewController)

    super.awakeFromNib()
  }

  private func configureQuestionWidgetChannel(for controller: FlutterViewController) {
    let channel = FlutterMethodChannel(
      name: "com.turskyi.lifecoach/question_widget",
      binaryMessenger: controller.engine.binaryMessenger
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
