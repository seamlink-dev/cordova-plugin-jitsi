# cordova-plugin-jitsimeet
Cordova plugin for Jitsi Meet React Native SDK. Works with both iOS and Android, and fixes the 64-bit binary dependency issue with Android found in previous versions of this plugin.

# Summary 
This is based on the repo by findmate, but I updated the JitsiMeet SDK and WebRTC framework to the latest version, to get all features working in a Cordova app.
The original repo is here: https://github.com/findmate/cordova-plugin-jitsi

# Installation
`cordova plugin add https://github.com/seamlink-dev/cordova-plugin-jitsi`

## Android
The Jitsi Meet SDK requires a minimum SDK version of 26:
```xml
<preference name="android-minSdkVersion" value="26" />
```

### App size
The Jitsi Meet SDK ships large native libraries (WebRTC, React Native, Hermes), with one copy per CPU architecture (ABI). To keep the app small:

- **Publish an Android App Bundle (AAB).** Google Play then delivers only the native libraries for each device's ABI.
- **Native ABIs.** By default the plugin only packages `armeabi-v7a` and `arm64-v8a`, which covers real devices. `x86`/`x86_64` are mostly needed for emulators on Intel/AMD machines. To change this, set the Gradle property `jitsiAbiFilters` to a comma-separated list, or to `all`:
  ```sh
  cordova build android -- --gradleArg=-PjitsiAbiFilters=all
  # or
  cordova build android -- --gradleArg=-PjitsiAbiFilters=arm64-v8a,x86_64
  ```
  You can also set it with the environment variable `ORG_GRADLE_PROJECT_jitsiAbiFilters`.
- **Enable R8 (`minifyEnabled`/`shrinkResources`) for release builds.** It needs the keep rules below.

### ProGuard / R8 rules
If your release build uses R8/ProGuard, add Jitsi's recommended rules to your app's rules file. Without them, React Native and Jitsi classes that are only reached through reflection or JNI get removed, and the app crashes when a meeting starts. The upstream source is [jitsi-meet/android/app/proguard-rules.pro](https://github.com/jitsi/jitsi-meet/blob/master/android/app/proguard-rules.pro) (see the [Jitsi Android SDK guide](https://jitsi.github.io/handbook/docs/dev-guide/dev-guide-android-sdk/)). Check it when upgrading the SDK.

<details>
<summary>Recommended rules (from jitsi-meet, MIT license)</summary>

```proguard
# React Native

# Keep our interfaces so they can be used by other ProGuard rules.
# See http://sourceforge.net/p/proguard/bugs/466/
-keep,allowobfuscation @interface com.facebook.proguard.annotations.DoNotStrip
-keep,allowobfuscation @interface com.facebook.proguard.annotations.KeepGettersAndSetters

# Do not strip any method/class that is annotated with @DoNotStrip
-keep @com.facebook.proguard.annotations.DoNotStrip class *
-keepclassmembers class * {
    @com.facebook.proguard.annotations.DoNotStrip *;
}

-keep @com.facebook.proguard.annotations.DoNotStripAny class * {
    *;
}

-keepclassmembers @com.facebook.proguard.annotations.KeepGettersAndSetters class * {
  void set*(***);
  *** get*();
}

-keep class * implements com.facebook.react.bridge.JavaScriptModule { *; }
-keep class * implements com.facebook.react.bridge.NativeModule { *; }
-keepclassmembers,includedescriptorclasses class * { native <methods>; }
-keepclassmembers class *  { @com.facebook.react.uimanager.annotations.ReactProp <methods>; }
-keepclassmembers class *  { @com.facebook.react.uimanager.annotations.ReactPropGroup <methods>; }

-dontwarn com.facebook.react.**
-keep,includedescriptorclasses class com.facebook.react.bridge.** { *; }
-keep,includedescriptorclasses class com.facebook.react.turbomodule.core.** { *; }

# hermes
-keep class com.facebook.jni.** { *; }

# okio
-keep class sun.misc.Unsafe { *; }
-dontwarn java.nio.file.*
-dontwarn org.codehaus.mojo.animal_sniffer.IgnoreJRERequirement
-dontwarn okio.**

# yoga
-keep,allowobfuscation @interface com.facebook.yoga.annotations.DoNotStrip
-keep @com.facebook.yoga.annotations.DoNotStrip class *
-keepclassmembers class * {
    @com.facebook.yoga.annotations.DoNotStrip *;
}

# WebRTC
-dontwarn org.webrtc.Dav1dDecoder$Natives

# Jitsi Meet SDK
-keep class org.jitsi.meet.** { *; }
-keep class org.jitsi.meet.sdk.** { *; }

# Added by Jitsi when they enabled minifyEnabled
-keep class com.facebook.react.bridge.CatalystInstanceImpl { *; }
-keep class com.facebook.react.bridge.ExecutorToken { *; }
-keep class com.facebook.react.bridge.JavaScriptExecutor { *; }
-keep class com.facebook.react.bridge.ModuleRegistryHolder { *; }
-keep class com.facebook.react.bridge.ReadableType { *; }
-keep class com.facebook.react.bridge.queue.NativeRunnable { *; }
-keep class com.facebook.react.devsupport.** { *; }

-dontwarn com.facebook.react.devsupport.**
-dontwarn com.google.appengine.**
-dontwarn com.squareup.okhttp.**
-dontwarn javax.servlet.**

# Avoid build errors related to SVGs
-keep public class com.horcrux.svg.** {*;}

# This plugin's Cordova bridge class (Cordova looks it up by name from config.xml)
-keep class com.cordova.plugin.jitsi.** { *; }
```
</details>

## iOS
- **cordova-ios 8+**: the Jitsi Meet SDK is installed with Swift Package Manager (see `Package.swift`). No CocoaPods required.
- **cordova-ios < 8**: the Jitsi Meet SDK is installed with CocoaPods.

The Jitsi Meet SDK requires an iOS deployment target of 15.1 or higher:
```xml
<preference name="deployment-target" value="15.1" />
```

The SDK framework looks large on disk, but App Store thinning removes simulator slices and unused architectures. To see the real size users download, check the per-device "Download / Install size" in App Store Connect or Xcode's App Thinning Size Report, not the `.ipa` file.

# Usage
```
const roomId = 'your-custom-room-id';

jitsiplugin.join('https://meet.jit.si/', roomId, false, (data) => {
	//CONFERENCE_WILL_JOIN
    //CONFERENCE_JOINED
    //CONFERENCE_TERMINATED
    //CONFERENCE_FINISHED
    //CONFERENCE_DESTROYED
    if (["CONFERENCE_TERMINATED", "READY_TO_CLOSE"].includes(data)) {
        jitsiplugin.destroy((data) => {
            // call finished
        }, f(err) => {
            console.log(err);
        });
    }
}, (err) => {
    console.log(err);
});
```
