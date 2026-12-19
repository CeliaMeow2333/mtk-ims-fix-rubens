.class public Lcom/antigravity/mtkimsfix/MainHook;
.super Ljava/lang/Object;
.implements Lde/robv/android/xposed/IXposedHookLoadPackage;

.method public constructor <init>()V
    .locals 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    return-void
.end method

.method private hookAll(Ljava/lang/ClassLoader;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V
    .locals 3
    :try_start_0
    invoke-static {p2, p1}, Lde/robv/android/xposed/XposedHelpers;->findClass(Ljava/lang/String;Ljava/lang/ClassLoader;)Ljava/lang/Class;
    move-result-object v0
    new-instance v1, Lcom/antigravity/mtkimsfix/TraceHook;
    invoke-direct {v1, p4}, Lcom/antigravity/mtkimsfix/TraceHook;-><init>(Ljava/lang/String;)V
    invoke-static {v0, p3, v1}, Lde/robv/android/xposed/XposedBridge;->hookAllMethods(Ljava/lang/Class;Ljava/lang/String;Lde/robv/android/xposed/XC_MethodHook;)Ljava/util/Set;
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0
    return-void
    :catchall_0
    move-exception v0
    const-string v1, "MTK_IMS_FIX"
    invoke-static {v0}, Landroid/util/Log;->getStackTraceString(Ljava/lang/Throwable;)Ljava/lang/String;
    move-result-object v2
    invoke-static {v1, v2}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;)I
    return-void
.end method

.method public handleLoadPackage(Lde/robv/android/xposed/callbacks/XC_LoadPackage$LoadPackageParam;)V
    .locals 4
    iget-object v0, p1, Lde/robv/android/xposed/callbacks/XC_LoadPackage$LoadPackageParam;->packageName:Ljava/lang/String;
    const-string v1, "com.mediatek.ims"
    invoke-virtual {v1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v0
    if-nez v0, :cond_go
    return-void

    :cond_go
    const-string v0, "MTK_IMS_FIX"
    const-string v1, "=== MTK_IMS_FIX v2 HOOKED com.mediatek.ims (bypassing getImsExtSelfActivator) ==="
    invoke-static {v0, v1}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;)I

    iget-object v0, p1, Lde/robv/android/xposed/callbacks/XC_LoadPackage$LoadPackageParam;->classLoader:Ljava/lang/ClassLoader;

    :try_start_fix
    const-string v1, "com.mediatek.ims.ImsCallSessionProxy"
    invoke-static {v1, v0}, Lde/robv/android/xposed/XposedHelpers;->findClass(Ljava/lang/String;Ljava/lang/ClassLoader;)Ljava/lang/Class;
    move-result-object v1
    const-string v2, "getImsExtSelfActivator"
    const/4 v3, 0x0
    invoke-static {v3}, Lde/robv/android/xposed/XC_MethodReplacement;->returnConstant(Ljava/lang/Object;)Lde/robv/android/xposed/XC_MethodReplacement;
    move-result-object v3
    invoke-static {v1, v2, v3}, Lde/robv/android/xposed/XposedBridge;->hookAllMethods(Ljava/lang/Class;Ljava/lang/String;Lde/robv/android/xposed/XC_MethodHook;)Ljava/util/Set;
    const-string v1, "MTK_IMS_FIX"
    const-string v2, "=== Patched getImsExtSelfActivator -> null ==="
    invoke-static {v1, v2}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_fix
    .catchall {:try_start_fix .. :try_end_fix} :catchall_fix
    goto :after_fix
    :catchall_fix
    move-exception v1
    const-string v2, "MTK_IMS_FIX"
    invoke-static {v1}, Landroid/util/Log;->getStackTraceString(Ljava/lang/Throwable;)Ljava/lang/String;
    move-result-object v3
    invoke-static {v2, v3}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;)I

    :after_fix
    const-string v1, "com.mediatek.ims.ImsCallSessionProxy"
    const-string v2, "start"
    const-string v3, "Proxy.start"
    invoke-direct {p0, v0, v1, v2, v3}, Lcom/antigravity/mtkimsfix/MainHook;->hookAll(Ljava/lang/ClassLoader;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    const-string v2, "terminate"
    const-string v3, "Proxy.terminate"
    invoke-direct {p0, v0, v1, v2, v3}, Lcom/antigravity/mtkimsfix/MainHook;->hookAll(Ljava/lang/ClassLoader;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    return-void
.end method
