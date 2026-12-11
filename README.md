# Claspr iOS SDK

SDK 1.1.1. iOS 17 or later, Xcode 27.2 or later. Questions: hello@claspr.io.

Claspr gives you an app ID and an SDK secret for your app.

## Integrate with a coding agent

The [Claspr Agent Skill](https://github.com/claspr/agent-skills) helps Claude Code and Codex add the SDK or review an existing integration. From the app's project directory, install the skill and open a new agent session.

```sh
npx skills@1.10.1 add claspr/agent-skills@v1.0.0 --skill claspr
```

Try “Check where this app initializes Claspr and whether it sends the same user ID as our subscription platform.” A source review needs only the app code.

## 1. Add the package

In Xcode: File → Add Package Dependencies… → `https://github.com/claspr/claspr-ios-sdk` → Dependency Rule:
Up to Next Major Version, from `1.1.1` → Add Package. Add the `ClasprSDK` library to your app target.

Or in `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/claspr/claspr-ios-sdk", from: "1.1.1"),
],
targets: [
    .target(
        name: "App",
        dependencies: [.product(name: "ClasprSDK", package: "claspr-ios-sdk")]
    ),
]
```

## 2. Add the Info.plist entry

Add this to your app target's Info.plist. If it already has `NSAppTransportSecurity` or
`NSExceptionDomains`, add the `static.claspr.io` entry inside them and keep the other entries.

```xml
<key>NSAppTransportSecurity</key>
<dict>
    <key>NSExceptionDomains</key>
    <dict>
        <key>static.claspr.io</key>
        <dict>
            <key>NSExceptionAllowsInsecureHTTPLoads</key>
            <true/>
        </dict>
    </dict>
</dict>
```

## 3. Start the SDK

Add this code with your app ID and SDK secret. Run it on the main actor once per launch, as early as you
can: in your SwiftUI `App` initializer, or in `application(_:didFinishLaunchingWithOptions:)`. If the user
must consent before the SDK runs, run it only after the consent.

```swift
import ClasprSDK

do {
    try Claspr.configure(
        appID: "a_…",  // your app ID
        secret: "…"  // your SDK secret; keep it out of your source repository
    )
} catch {
    print("Claspr is not configured: \(error)")
}
```

Use a new SDK secret no earlier than one minute after Claspr issues it. If the app ran with it earlier, delete
the app and run it again.

## 4. Pass the user ID

Use exactly the app user ID that your subscription platform (RevenueCat, Adapty, Apphud or Superwall) has for
the user, in the same letter case. Keep one ID per install that never changes, for example a random UUID that
your app creates at its first launch. Don't use names, email addresses or phone numbers.

Pass the ID on the main actor as soon as your app knows it, before or after step 3:

```swift
try? Claspr.setUserID(userID)
```

From code outside the main actor, use `Task { @MainActor in try? Claspr.setUserID(userID) }`.

## 5. Ask for tracking permission (optional)

The SDK has no method for the App Tracking Transparency prompt and never shows it. If your app shows the
prompt, the SDK picks up the answer by itself: once the user allows tracking, it sends the IDFA. Without the
permission it doesn't read the IDFA.

Add `NSUserTrackingUsageDescription` to your app target's Info.plist with your text for the prompt, for
example:

```xml
<key>NSUserTrackingUsageDescription</key>
<string>We use this to measure which ads bring people to the app.</string>
```

Ask when your app is active and on screen, for example after onboarding, before or after step 3. A request from
your `App` initializer or from `application(_:didFinishLaunchingWithOptions:)` shows no prompt.

```swift
import AppTrackingTransparency

if ATTrackingManager.trackingAuthorizationStatus == .notDetermined {
    ATTrackingManager.requestTrackingAuthorization { _ in }
}
```
