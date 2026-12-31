# 家值 Flutter 客户端

> 攒家分，把家值拉满。

本目录是「家值」App 的 Flutter 客户端实现，支持 Android、iOS 与 Windows 平台。

## 本地运行

```powershell
flutter pub get
flutter run --dart-define=API_BASE_URL=http://localhost:8080
```

Android 模拟器访问宿主机后端时使用 `--dart-define=API_BASE_URL=http://10.0.2.2:8080`；MuMu 模拟器可执行 `adb reverse tcp:8080 tcp:8080` 后使用 `http://127.0.0.1:8080`。

## 代码生成

修改 `lib/**/data/*_models.dart` 后执行：

```powershell
flutter pub run build_runner build --delete-conflicting-outputs
```

## 检查与测试

```powershell
flutter analyze
flutter test
```

完整项目说明、后端 API 与雷区规则请查看仓库根目录 [README](../../README.md)。

## 开源协议

本项目基于 [GNU Affero General Public License v3.0](../../LICENSE)（AGPL-3.0）开源。
