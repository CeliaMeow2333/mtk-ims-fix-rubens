# MTK IMS Fix (`rubens` / Redmi K50)

**English** | [中文](#中文说明)

A lightweight **Magisk + LSPosed** fix for MediaTek `com.mediatek.ims` crashes on **Redmi K50 (`rubens`, MT6895)** running Android 16 custom ROMs (tested on **AviumUI 16.2.1**), restoring **VoLTE / VoNR** voice calling (including China Broadnet `46015`).

## Root Cause

On some Android 16 custom ROMs using prebuilt MediaTek `ImsService.apk` (`targetSdk=33`), two bugs break VoLTE/VoNR completely:

1. **Startup Crash (`NoClassDefFoundError`)**: `com.mediatek.ims` fails to resolve `com.mediatek.telephony.MtkTelephonyManagerEx` because `mediatek-telephony-base.jar` is not linked into its classloader.
2. **Call Creation Crash (`IllegalAccessError`)**: During `createCallSession`, `ImsCallSessionProxy.getImsExtSelfActivator()` instantiates `com.mediatek.imsplugin.ImsSelfActivatorImpl`, triggering a dual-classloader `IllegalAccessError` (`ImsSelfActivatorImpl` -> `ImsSelfActivatorImpl$1`) and returning a `null` session (calls hang in `DIALING` with no audio and cannot hang up).

## How It Fixes Both

- **`magisk-module/`**: Registers `/system_ext/etc/permissions/com.mediatek.ims.plugin.xml` with `dependency="mediatek-telephony-base:..."` so `com.mediatek.ims` loads cleanly, and enables MTK VoLTE/VoNR properties in `system.prop`.
- **`lsposed-module/`**: Hooks `com.mediatek.ims.ImsCallSessionProxy.getImsExtSelfActivator(...)` to return `null` (safely skipping the unused carrier self-activation helper).

## Requirements

- Rooted with **Magisk** (Zygisk enabled) + **LSPosed** (e.g., JingMatrix Vector v2.2+ for Android 16)

## Installation

1. Flash the **Magisk module** (`mtk_ims_fix_magisk.zip`) in Magisk → Modules → Install from storage.
2. Install the **LSPosed module APK** (`mtk_ims_fix.apk`).
3. Open **LSPosed / Vector** → Modules → enable **MTK IMS Fix** → check **`com.mediatek.ims`** in scope.
4. Reboot your device.

## Build from Source

Requires `apktool`, `apksigner`, `keytool`, `zip`, and a device `framework-res.apk` installed via `apktool if framework-res.apk`:

```bash
bash build.sh
```

## License

Licensed under the [GNU General Public License v3.0](LICENSE).

---

## 中文说明

面向 **Redmi K50（`rubens`，天玑 8100 / MT6895）** 在 Android 16 类原生 ROM（实测 **AviumUI 16.2.1**）上的 **Magisk + LSPosed** 轻量修复方案，解决联发科 `com.mediatek.ims` 崩溃问题，恢复 **VoLTE / VoNR** 通话（已实测修复**中国广电 `46015`** 无法拨号/无声/无法挂断）。

### 问题原因

1. **IMS 服务启动崩溃**：`com.mediatek.ims` 找不到 `com.mediatek.telephony.MtkTelephonyManagerEx`（缺少共享库依赖声明），导致 `MtkDynamicImsService` 无法绑定。
2. **拨号创建会话失败**：`ImsCallSessionProxy.getImsExtSelfActivator()` 加载可选插件 `ImsSelfActivatorImpl` 时触发双重类加载器冲突（`IllegalAccessError`），导致 `createCallSession` 返回 `null`，表现为拨号无声且无法挂断。

### 修复原理

- **`magisk-module/`**：挂载 `/system_ext/etc/permissions/com.mediatek.ims.plugin.xml` 补全 `mediatek-telephony-base` 等依赖库，并通过 `system.prop` 开启联发科 VoLTE / VoNR 属性。
- **`lsposed-module/`**：Hook `com.mediatek.ims.ImsCallSessionProxy.getImsExtSelfActivator(...)` 直接返回 `null`（跳过非必需的运营商自激活插件，所有调用处均已有空安全判断）。

### 安装步骤

1. 在 **Magisk**（开启 Zygisk）中刷入 Magisk 模块 `mtk_ims_fix_magisk.zip`；
2. 安装 LSPosed 模块 `mtk_ims_fix.apk`；
3. 在 **LSPosed / Vector** 中启用 **MTK IMS Fix**，作用域勾选 **`com.mediatek.ims`**；
4. 重启手机即可恢复正常 VoLTE / VoNR 通话。

### 从源码构建

安装 `apktool`、`apksigner`、`keytool`、`zip`，并先执行 `apktool if framework-res.apk` 后运行：

```bash
bash build.sh
```

### 开源协议

本项目基于 [GNU General Public License v3.0 (GPLv3)](LICENSE) 开源。
