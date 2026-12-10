# Release builds are shrunk by R8. These classes are only ever reached by name (reflection), so R8 cannot
# see that they are used and removes or renames them. Without these rules the app dies before its first
# screen on every Android version (10 Dec 2026: "Unable to get provider androidx.startup.InitializationProvider
# ... NoSuchMethodException: androidx.work.impl.WorkDatabase_Impl.<init>"). WorkManager comes in through the
# home-screen widget package (flow_widget).

# Room makes its database from the generated <Name>_Impl class and its no-argument constructor.
-keep class * extends androidx.room.RoomDatabase { <init>(); }
-keep class androidx.work.impl.WorkDatabase_Impl { *; }

# androidx.startup makes each initializer named in the manifest by its no-argument constructor.
-keep class * implements androidx.startup.Initializer { <init>(); }

# WorkManager makes workers by class name.
-keep class * extends androidx.work.ListenableWorker {
    <init>(android.content.Context, androidx.work.WorkerParameters);
}
