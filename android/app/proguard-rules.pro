# Remove development-only Android logs from optimised release builds.
# Warning and error messages must not contain sensitive information.
-assumenosideeffects class android.util.Log {
    public static int v(...);
    public static int d(...);
    public static int i(...);
}
