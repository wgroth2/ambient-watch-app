# ProGuard rules for Ambient Weather Watch App (kotlinx.serialization + OkHttp)
-keepattributes *Annotation*, InnerClasses
-dontnote kotlinx.serialization.AnnotationsKt

-keepclassmembers class kotlinx.serialization.json.** {
    *** Companion;
}
-keepclasseswithmembers class kotlinx.serialization.json.** {
    kotlinx.serialization.KSerializer serializer(...);
}

-keep,includedescriptorclasses class com.billroth.ambientwatch.data.**$$serializer { *; }
-keepclassmembers class com.billroth.ambientwatch.data.** {
    *** Companion;
}
-keepclasseswithmembers class com.billroth.ambientwatch.data.** {
    kotlinx.serialization.KSerializer serializer(...);
}
