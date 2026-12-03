# FlashTube - R8 rules for the release build (minifyEnabled + shrinkResources).
#
# Strategy: SHRINK, do not obfuscate or optimize. Dead library code and unused resources are
# removed (that is where the size goes), but every name stays and R8 does not rewrite method
# bodies, because the app reflects over names in several places (see the sections below). If a
# release build misbehaves, build with -PnoMinify to get the un-shrunk APK and compare.

-dontobfuscate
-dontoptimize
# Warnings about optional/missing library classes must not fail the build (they are listed
# below where known); the CI also produces an un-shrunk fallback APK.
-ignorewarnings

-keepattributes SourceFile,LineNumberTable,Signature,*Annotation*,InnerClasses,EnclosingMethod,Exceptions
-keepattributes RuntimeVisibleAnnotations,RuntimeVisibleParameterAnnotations

# --- The app and its own modules -------------------------------------------------------------
# Gson/JsonPath models, Retrofit interfaces, Class.forName, SharedPreferences-backed beans,
# reflection (Helpers.setField, ProxyManager, UhdHelper) and the dynamic add-ons (Discord,
# Karaoke) all reach these by name. Kept whole: they are small next to the libraries.
-keep class com.liskovsoft.** { *; }
-keep interface com.liskovsoft.** { *; }
-keep class com.newtube.** { *; }
-keep class com.github.vkay94.dtpv3.** { *; }
-keep class com.r0adkll.slidr.** { *; }
-keep class arte.programar.materialfile.** { *; }
-keep class io.yash.meetube.** { *; }

# --- Media3 / ExoPlayer ----------------------------------------------------------------------
# LiveDashManifestParser rewrites private fields by NAME (Helpers.setField): Period.startMs,
# SegmentBase.presentationTimeOffset, MultiSegmentBase.startNumber, DashManifest.publishTimeMs.
# Keeping the whole manifest package keeps those fields (and their classes) intact.
-keep class androidx.media3.exoplayer.dash.manifest.** { *; }
-keep class androidx.media3.exoplayer.dash.** { *; }
-keep class androidx.media3.exoplayer.hls.** { *; }
# Renderers that DefaultRenderersFactory creates by class name (FFmpeg for Dolby/DTS).
-keep class androidx.media3.decoder.** { *; }
-keep class org.jellyfin.media3.** { *; }
-dontwarn androidx.media3.**

# --- Native / JNI engines --------------------------------------------------------------------
-keepclasseswithmembernames,includedescriptorclasses class * { native <methods>; }
-keep class com.eclipsesource.v8.** { *; }          # J2V8 (JS signature solver)
-keep class app.cash.quickjs.** { *; }
-keep class com.squareup.duktape.** { *; }
-keep class org.mozilla.javascript.** { *; }
-dontwarn org.mozilla.javascript.**
-dontwarn javax.script.**
-dontwarn java.beans.**
-keep class org.chromium.** { *; }                  # embedded Cronet (JNI)
-keep class com.google.net.cronet.** { *; }
-dontwarn org.chromium.**
-keep class org.conscrypt.** { *; }
-dontwarn org.conscrypt.**

# --- Networking and JSON ---------------------------------------------------------------------
-keep class com.google.gson.** { *; }
-keep class * extends com.google.gson.reflect.TypeToken
-keep class * implements com.google.gson.TypeAdapterFactory
-keep class * implements com.google.gson.JsonSerializer
-keep class * implements com.google.gson.JsonDeserializer
-keepclassmembers,allowobfuscation class * { @com.google.gson.annotations.SerializedName <fields>; }
-keep class com.jayway.jsonpath.** { *; }
-keep class net.minidev.json.** { *; }
-keep class com.grack.nanojson.** { *; }
-dontwarn com.jayway.jsonpath.**
-dontwarn net.minidev.json.**
-keepclassmembers,allowshrinking,allowobfuscation interface * { @retrofit2.http.* <methods>; }
-dontwarn retrofit2.**
-dontwarn okhttp3.**
-dontwarn okio.**
-dontwarn org.brotli.**
-dontwarn org.xbill.DNS.**
-dontwarn org.bouncycastle.**
-dontwarn org.openjsse.**
-dontwarn org.slf4j.**
-dontwarn org.codehaus.mojo.animal_sniffer.IgnoreJRERequirement
-dontwarn javax.annotation.**
-dontwarn kotlin.**
-dontwarn io.reactivex.rxjava3.**

# --- Protobuf-lite (SABR): fields are looked up by name from the generated message info -------
-keep class * extends com.google.protobuf.GeneratedMessageLite { *; }
-keepclassmembers class * extends com.google.protobuf.GeneratedMessageLite { <fields>; }
-dontwarn com.google.protobuf.**

# --- Glide (+ animated WebP) -----------------------------------------------------------------
-keep public class * implements com.bumptech.glide.module.GlideModule
-keep class * extends com.bumptech.glide.module.AppGlideModule { <init>(...); }
-keep public enum com.bumptech.glide.load.ImageHeaderParser$** { **[] $VALUES; public *; }
-keep class com.bumptech.glide.load.data.ParcelFileDescriptorRewinder$InternalRewinder { *** rewind(); }
-keep class com.bumptech.glide.integration.webp.** { *; }
-keep class com.zjupure.webp.** { *; }

# --- Java platform patterns ------------------------------------------------------------------
-keepclassmembers class * implements java.io.Serializable {
    static final long serialVersionUID;
    private static final java.io.ObjectStreamField[] serialPersistentFields;
    private void writeObject(java.io.ObjectOutputStream);
    private void readObject(java.io.ObjectInputStream);
    java.lang.Object writeReplace();
    java.lang.Object readResolve();
}
-keepclassmembers enum * {
    public static **[] values();
    public static ** valueOf(java.lang.String);
}
-keep class android.support.** { *; }
-keep class androidx.swiperefreshlayout.widget.SwipeRefreshLayout { *; }  # HapticSwipeRefreshLayout reads its fields
-keep class androidx.work.** { *; }
