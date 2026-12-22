import Flutter
import HealthKit
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private var healthKitBridge: HealthKitBridge?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    let started = super.application(application, didFinishLaunchingWithOptions: launchOptions)
    if healthKitBridge == nil,
       let controller = window?.rootViewController as? FlutterViewController {
      healthKitBridge = HealthKitBridge(messenger: controller.binaryMessenger)
    }
    return started
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    if healthKitBridge == nil {
      healthKitBridge = HealthKitBridge(messenger: engineBridge.applicationRegistrar.messenger())
    }
  }
}

private final class HealthKitBridge {
  private static let channelName = "ultima_companion/health_sync"

  private let healthStore = HKHealthStore()
  private let channel: FlutterMethodChannel

  init(messenger: FlutterBinaryMessenger) {
    channel = FlutterMethodChannel(name: Self.channelName, binaryMessenger: messenger)
    channel.setMethodCallHandler { [weak self] call, result in
      self?.handle(call: call, result: result)
    }
  }

  private func handle(call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "isAppleHealthAvailable":
      result(HKHealthStore.isHealthDataAvailable())
    case "connectAppleHealth":
      connect(result: result)
    case "syncAppleHealth":
      let args = call.arguments as? [String: Any]
      let days = args?["days"] as? [[String: Any]] ?? []
      sync(days: days, result: result)
    case "disconnectAppleHealth":
      result(nil)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func shareTypes() -> Set<HKSampleType> {
    var types = Set<HKSampleType>()
    let quantityIds: [HKQuantityTypeIdentifier] = [
      .stepCount,
      .activeEnergyBurned,
      .distanceWalkingRunning,
      .heartRate,
    ]
    for id in quantityIds {
      if let type = HKObjectType.quantityType(forIdentifier: id) {
        types.insert(type)
      }
    }
    if let sleepType = HKObjectType.categoryType(forIdentifier: .sleepAnalysis) {
      types.insert(sleepType)
    }
    return types
  }

  private func readTypes() -> Set<HKObjectType> {
    Set(shareTypes().map { $0 as HKObjectType })
  }

  private func errorCode(for error: Error, fallback: String) -> String {
    let description = error.localizedDescription.lowercased()
    if description.contains("entitlement") || description.contains("com.apple.developer.healthkit") {
      return "healthkit_entitlement"
    }
    return fallback
  }

  private func connect(result: @escaping FlutterResult) {
    guard HKHealthStore.isHealthDataAvailable() else {
      result(
        FlutterError(
          code: "unavailable",
          message: "Apple Health is not available on this device.",
          details: nil
        )
      )
      return
    }
    healthStore.requestAuthorization(toShare: shareTypes(), read: readTypes()) { success, error in
      DispatchQueue.main.async {
        if let error = error {
          result(
            FlutterError(
              code: self.errorCode(for: error, fallback: "healthkit_auth"),
              message: error.localizedDescription,
              details: nil
            )
          )
          return
        }
        result(success)
      }
    }
  }

  private func sync(days: [[String: Any]], result: @escaping FlutterResult) {
    guard HKHealthStore.isHealthDataAvailable() else {
      result(
        FlutterError(
          code: "unavailable",
          message: "Apple Health is not available on this device.",
          details: nil
        )
      )
      return
    }
    let samples = buildSamples(days: days)
    if samples.isEmpty {
      result(0)
      return
    }
    healthStore.save(samples) { success, error in
      DispatchQueue.main.async {
        if let error = error {
          result(
            FlutterError(
              code: self.errorCode(for: error, fallback: "healthkit_sync"),
              message: error.localizedDescription,
              details: nil
            )
          )
          return
        }
        result(success ? days.count : 0)
      }
    }
  }

  private func buildSamples(days: [[String: Any]]) -> [HKSample] {
    var samples: [HKSample] = []

    for day in days {
      guard let dateEpochMs = (day["dateEpochMs"] as? NSNumber)?.doubleValue else {
        continue
      }
      let dayStart = Date(timeIntervalSince1970: dateEpochMs / 1000.0)
      let dayEnd = dayStart.addingTimeInterval(86_399)

      if let steps = (day["steps"] as? NSNumber)?.doubleValue, steps > 0,
         let stepType = HKObjectType.quantityType(forIdentifier: .stepCount) {
        samples.append(
          HKQuantitySample(
            type: stepType,
            quantity: HKQuantity(unit: .count(), doubleValue: steps),
            start: dayStart,
            end: dayEnd
          )
        )
      }

      if let calories = (day["calories"] as? NSNumber)?.doubleValue, calories > 0,
         let energyType = HKObjectType.quantityType(forIdentifier: .activeEnergyBurned) {
        samples.append(
          HKQuantitySample(
            type: energyType,
            quantity: HKQuantity(unit: .kilocalorie(), doubleValue: calories),
            start: dayStart,
            end: dayEnd
          )
        )
      }

      if let distance = (day["distanceMeters"] as? NSNumber)?.doubleValue, distance > 0,
         let distanceType = HKObjectType.quantityType(forIdentifier: .distanceWalkingRunning) {
        samples.append(
          HKQuantitySample(
            type: distanceType,
            quantity: HKQuantity(unit: .meter(), doubleValue: distance),
            start: dayStart,
            end: dayEnd
          )
        )
      }

      if let heartRaw = day["heartSamples"] as? [[String: Any]],
         let hrType = HKObjectType.quantityType(forIdentifier: .heartRate) {
        let bpmUnit = HKUnit.count().unitDivided(by: .minute())
        for entry in heartRaw {
          guard let epochMs = (entry["epochMs"] as? NSNumber)?.doubleValue,
                let bpm = (entry["bpm"] as? NSNumber)?.doubleValue,
                bpm > 0 else {
            continue
          }
          let timestamp = Date(timeIntervalSince1970: epochMs / 1000.0)
          samples.append(
            HKQuantitySample(
              type: hrType,
              quantity: HKQuantity(unit: bpmUnit, doubleValue: bpm),
              start: timestamp,
              end: timestamp
            )
          )
        }
      }

      if let sleepStartMs = (day["sleepStartEpochMs"] as? NSNumber)?.doubleValue,
         let sleepEndMs = (day["sleepEndEpochMs"] as? NSNumber)?.doubleValue,
         sleepEndMs > sleepStartMs,
         let sleepType = HKObjectType.categoryType(forIdentifier: .sleepAnalysis) {
        let sleepStart = Date(timeIntervalSince1970: sleepStartMs / 1000.0)
        let sleepEnd = Date(timeIntervalSince1970: sleepEndMs / 1000.0)
        let sleepSamples = buildSleepSamples(
          sleepType: sleepType,
          start: sleepStart,
          end: sleepEnd,
          deepMinutes: (day["deepMinutes"] as? NSNumber)?.doubleValue ?? 0,
          lightMinutes: (day["lightMinutes"] as? NSNumber)?.doubleValue ?? 0,
          remMinutes: (day["remMinutes"] as? NSNumber)?.doubleValue ?? 0,
          awakeMinutes: (day["awakeMinutes"] as? NSNumber)?.doubleValue ?? 0
        )
        samples.append(contentsOf: sleepSamples)
      }
    }

    return samples
  }

  private func buildSleepSamples(
    sleepType: HKCategoryType,
    start: Date,
    end: Date,
    deepMinutes: Double,
    lightMinutes: Double,
    remMinutes: Double,
    awakeMinutes: Double
  ) -> [HKCategorySample] {
    var result: [HKCategorySample] = []
    var cursor = start

    let chunks: [(Double, Int)]
    if #available(iOS 16.0, *) {
      chunks = [
        (deepMinutes, HKCategoryValueSleepAnalysis.asleepDeep.rawValue),
        (lightMinutes, HKCategoryValueSleepAnalysis.asleepCore.rawValue),
        (remMinutes, HKCategoryValueSleepAnalysis.asleepREM.rawValue),
        (awakeMinutes, HKCategoryValueSleepAnalysis.awake.rawValue),
      ]
    } else {
      chunks = [
        (deepMinutes + lightMinutes + remMinutes, HKCategoryValueSleepAnalysis.asleep.rawValue),
        (awakeMinutes, HKCategoryValueSleepAnalysis.awake.rawValue),
      ]
    }

    for (minutes, value) in chunks {
      guard minutes > 0, cursor < end else {
        continue
      }
      let next = min(cursor.addingTimeInterval(minutes * 60.0), end)
      if next > cursor {
        result.append(
          HKCategorySample(
            type: sleepType,
            value: value,
            start: cursor,
            end: next
          )
        )
        cursor = next
      }
    }

    if result.isEmpty {
      let fallbackValue: Int
      if #available(iOS 16.0, *) {
        fallbackValue = HKCategoryValueSleepAnalysis.asleepUnspecified.rawValue
      } else {
        fallbackValue = HKCategoryValueSleepAnalysis.asleep.rawValue
      }
      result.append(
        HKCategorySample(
          type: sleepType,
          value: fallbackValue,
          start: start,
          end: end
        )
      )
    }

    return result
  }
}
