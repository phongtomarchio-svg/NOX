import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow {
  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    // Finestra a proporzioni iPhone (anteprima telefono).
    let phoneSize = NSSize(width: 402, height: 860)
    var windowFrame = self.frame
    windowFrame.size = phoneSize
    self.contentViewController = flutterViewController
    self.setContentSize(phoneSize)
    self.setFrame(windowFrame, display: true)
    self.styleMask.remove(.resizable)
    self.title = "Nightlife — anteprima iPhone"

    RegisterGeneratedPlugins(registry: flutterViewController)

    super.awakeFromNib()
  }
}
