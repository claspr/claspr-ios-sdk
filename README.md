# Claspr iOS SDK

SDK 1.2.0. iOS 17 or later, Xcode 27.2 or later. Questions: hello@claspr.io.

Claspr gives you an app ID and an SDK secret for your app.

## Integrate with a coding agent

The [Claspr Agent Skill](https://github.com/claspr/agent-skills/tree/v1.2.0) helps Claude Code and Codex
add the SDK or review an integration. Run this command in your app’s project directory, select your agent
and open a new session.

```sh
npx skills@1.10.1 add claspr/agent-skills@v1.2.0 --skill claspr
```

Try “Check whether my app passes its saved sharing choice at startup and reports changes to Claspr.”
The agent can review the code without access to your Claspr account.

## 1. Add the package

In Xcode: File → Add Package Dependencies… → `https://github.com/claspr/claspr-ios-sdk` → Dependency Rule:
Up to Next Major Version, from `1.2.0` → Add Package. Add the `ClasprSDK` library to your app target.

Or in `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/claspr/claspr-ios-sdk", from: "1.2.0"),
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

For per-install choices, use the `startClaspr` example below instead of the basic startup call.
Otherwise add this code with your app ID and SDK secret. Run it on the main actor once per launch, as early as you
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

### Control conversion uploads per installation

Your app asks the user and keeps the evidence. Supply the current `Claspr.AdNetworkSharingConsent` on the
main actor at each launch. In the example, `savedChoice` is your app's optional saved value for this install.
Use `savedChoice ?? .denied` if you need to wait for an answer. This holds even the install on first launch.
Only start the SDK when collection and attribution are permitted. They continue while uploads are held.

```swift
import ClasprSDK

@MainActor
func startClaspr(appID: String, secret: String, savedChoice: Claspr.AdNetworkSharingConsent?) throws {
    try Claspr.configure(
        appID: appID,
        secret: secret,
        adNetworkSharingConsent: savedChoice ?? .denied
    )
}

@MainActor
func choiceDidChange(_ choice: Claspr.AdNetworkSharingConsent) {
    // Call this after your app has saved the new choice for the next launch.
    Claspr.setAdNetworkSharingConsent(choice)
}
```

- An explicit value at startup replaces the previous choice. `Claspr.Configuration` accepts the same
  parameter. A second `configure` in one process is ignored. Use the setter after startup.
- Omitting the parameter or passing `nil` keeps the last choice. Where none was ever supplied, including
  with older SDKs, enabled uploads proceed under your general assurance that both purposes are permitted.
  Keep uploads off if you cannot give that assurance for installations without a choice.
- Use `.granted` only when permission covers both ad measurement and personalisation for past and future
  events across all enabled networks. It releases eligible queued conversions with their original times.
  Use `.denied` for partial permission. The SDK never derives a choice from ATT.
- A later `.denied` holds events occurring at or after the change. Repeating it preserves the original
  cutoff. A purchase at 10:03 can still go out at 10:10 after a denial at 10:05. A purchase at 10:05
  is held even if the webhook arrives later. The server applies changes once received. Offline changes
  are retried. Requests already in flight cannot be recalled.
- The choice belongs to the installation credited for the event. Reinstalling creates a new installation.
  A renewal can still use the old installation's choice. For a wider withdrawal, pause the affected uploads
  and contact support. Request deletion separately, including from recipients when needed.
- `consent_hold` in the conversions API means an event is waiting for permission. It expires 89 days
  after the click for Google and Yahoo Japan or 168 hours after the event for Meta. A grant does not
  extend a deadline, re-send delivered events or backfill events that were never configured for upload.

## 4. Pass the user ID

Use exactly the app user ID that your subscription platform (RevenueCat, Adapty, Apphud or Superwall) has for
the user, in the same letter case. Keep one ID per install that never changes, for example a random UUID that
your app creates at its first launch. Don't use names, email addresses or phone numbers.

Pass the ID on the main actor as soon as your app knows it, before or after step 3:

```swift
try? Claspr.setUserID(userID)
```

From code outside the main actor, use `Task { @MainActor in try? Claspr.setUserID(userID) }`.

## 5. Ask for tracking permission when required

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

## 6. Review privacy disclosures

The SDK sends an optional sharing choice, revision and clock readings to `api.claspr.io` and stores
the latest choice with the install on device. Review your app archive’s privacy report and App Privacy
answers for this interaction and your own collection of evidence. A hold leaves internal attribution
and the rest of the SDK running. Contact legal@claspr.io for deletion requests.
