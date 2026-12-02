农历、八字、紫微斗数排盘。同一套 Flutter 界面运行在网页、macOS 和 iOS 上。

计算数据按目录分开，界面只调用各自的接口：

- `lib/data/calendar` 公历农历
- `lib/data/bazi` 四柱、五行、纳音、藏干
- `lib/data/shensha` 神煞与解读
- `lib/data/chenggu` 袁天罡称骨
- `lib/data/ziwei` 紫微命盘与格局

本地运行：

```bash
flutter run -d chrome
flutter run -d macos
flutter run -d ios
```

网页部署走 GitHub Actions（`.github/workflows/pages.yml`）。在仓库 Settings → Pages 里把 Source 选成 GitHub Actions，推到 `main` 后会发布到 `https://xiaoyishi.github.io/god/`。
