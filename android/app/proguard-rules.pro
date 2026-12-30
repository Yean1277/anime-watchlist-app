# ML Kit discovers these components by name and invokes no-argument
# constructors via reflection. AGP 9 otherwise removes the constructors.
-keep class com.google.mlkit.** implements com.google.firebase.components.ComponentRegistrar {
    public <init>();
}
