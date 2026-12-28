# LW014-WB iOS SDK & UI Guide (Swift)

* This package only supports devices based on LW014-WB.
* It is the Swift version of the Objective-C module `MKLoRaWAN-WB`, and contains **both the SDK layer and the UI layer**.

## Contents

| Folder | Description |
| --- | --- |
| `Sources/MKLoRaWANSwiftWB/SDK` | SDK layer: scanning, connection, data reading and device configuration |
| `Sources/MKLoRaWANSwiftWB/Common` | Shared objects: bundle resource, connect model, notification names |
| `Sources/MKLoRaWANSwiftWB/Pages` | UI layer: scan page, tab bar page, settings pages |
| `Sources/MKLoRaWANSwiftWB/Assets` | Image resources (`wb_*`) |

## Design instructions

* We divide the communications between SDK and devices into two stages: Scanning stage, Connection stage.
* For ease of understanding, let's take a look at the related classes and the relationships between them.

`MKWBSwiftCentralManager`: global manager, check system's bluetooth status, listen status changes, the most important is scan and connect to devices;

`MKWBSwiftInterface`: when the device is successfully connected, the device data can be read and configured through the interfaces declared in the SDK layer.

## Scanning Stage

In this stage, `MKWBSwiftCentralManager` will scan and analyze the advertisement data of LW014-WB devices.
Each scanned device is reported as a dictionary, all the keys and the parsing rules are documented in the `MKWBSwiftCentralManager+BLE` file.

## Connection Stage

The device broadcast information includes whether a password is required when connecting.

1. Enter the password to connect, then call the following method to connect:
   `connectPeripheral(_:password:sucBlock:failedBlock:)`
2. You do not need to enter a password to connect, call the following method to connect:
   `connectPeripheral(_:sucBlock:failedBlock:)`

# Get Started

### Development environment

* Xcode 16 or higher;
* iOS 18.0 or higher (the package declares `platforms: [.iOS(.v18)]`).

### Import to Project

Swift Package Manager

`MKLoRaWANSwiftWB` is available through Swift Package Manager. Add the following line to your `Package.swift` dependencies:

```swift
.package(url: "https://github.com/MKLoRa/MKLoRa-LW014-WB-Swift.git", branch: "main")
```

Or add it via Xcode: File -> Add Package Dependencies... and enter the repository URL.

Then import the module:

```swift
import MKLoRaWANSwiftWB
```

Add the bluetooth usage description to your `Info.plist`:

```xml
<key>NSBluetoothAlwaysUsageDescription</key>
<string>Bluetooth is required to communicate with the device.</string>
```

## Dependencies

| Package | Purpose |
| --- | --- |
| `SnapKit` | Auto layout |
| `MKBaseSwiftModule` | Macros / helpers (font, color, layout, validation) |
| `MKSwiftCustomUI` | Base view controller, base table view, cells, alert, picker, HUD |
| `MKSwiftBleModule` | BLE base central manager |
| `MKLoRaSwiftCommonModule` | Shared LoRa pages (LoRa settings, BLE settings, device info, debugger, OTA, about) |
| `IQKeyboardManager` | Keyboard avoiding |

## Start Developing (SDK)

### Get the shared instance of the manager

```swift
let manager = MKWBSwiftCentralManager.shared
```

### 1. Start scanning task to find devices around you

```swift
manager.delegate = self
manager.startScan()
```

```swift
extension ViewController: MKWBSwiftCentralManagerScanDelegate {

    func receiveDevice(_ deviceModel: [String: Any]) {
        // deviceModel keys are documented in the MKWBSwiftCentralManager+BLE file
    }
}
```

### 2. Connect to device

```swift
let peripheral = deviceModel["peripheral"] as? CBPeripheral
MKWBSwiftCentralManager.shared.connectPeripheral(peripheral,
                                        password: "12345678",
                                        sucBlock: { peripheral in
    // connected
}, failedBlock: { error in
    // handle error
})
```

Disconnect the device:

```swift
MKWBSwiftCentralManager.shared.disconnect()
```

### 3. Notifications

* `mk_wb_popToRootViewControllerNotification`
* `mk_wb_centralDeallocNotification`
* `mk_wb_startDfuProcessNotification`
* `mk_wb_startDebuggerMode`
* `mk_wb_stopDebuggerMode`
* `mk_wb_needDismissAlert`

### 4. Read / configure data

Interfaces are declared in `MKWBSwiftInterface+Config.swift`, `MKWBSwiftInterface.swift`.
All interfaces use the same callback style:

```swift
MKWBSwiftInterface.wb_readDeviceModel(sucBlock: { returnData in
    // handle the result
}, failedBlock: { error in
    // handle error
})
```

## Pages

| Page | Controller |
| --- | --- |
| AlarmFunctionPage | `MKWBSwiftAlarmFunctionController`, `MKWBSwiftAlarmFunctionOptionsController`, `MKWBSwiftAlarmFunctionV107Controller` |
| DeviceModePage | `MKWBSwiftDeviceModeController` |
| DeviceSettingPage | `MKWBSwiftDeviceSettingController` |
| GeneralPage | `MKWBSwiftGeneralController` |
| IndicatorSettingsPage | `MKWBSwiftIndicatorSettingsController` |
| ManDownPage | `MKWBSwiftManDownController` |
| MessageTypePage | `MKWBSwiftMessageTypeController` |
| OnOffSettingsPage | `MKWBSwiftOnOffSettingsController` |
| PositionPage | `MKWBSwiftPositionController` |
| ScanPage | `MKWBSwiftScanController` |
| SelftestPage | `MKWBSwiftSelftestController` |
| TabBarPage | `MKWBSwiftTabBarController` |

## Start Developing (UI)

`MKWBSwiftModuleRouter` replaces the Objective-C `CTMediator` target:

```swift
let scanController = MKWBSwiftModuleRouter.scanController()
let aboutController = MKWBSwiftModuleRouter.aboutController()
```


## Changelog

### 1.0.0

* First Swift release, converted from the Objective-C module `MKLoRaWAN-WB`.
* SDK layer and UI layer are both included, the behavior is aligned with the Objective-C implementation.
