# CloudMusic 2

## 项目概述

基于 **HarmonyOS** 操作系统和 **ArkTS** 语言开发的原生音乐播放应用，提供完整的音乐管理、播放、分享功能，支持多设备协同与分布式能力。

## 功能特性

- ✅ 音乐库管理 - 本地音乐文件管理和元数据解析
- ✅ 播放功能 - 流畅的音频播放和播放列表管理
- ✅ 用户系统 - 用户账户、收藏与历史记录
- ✅ 搜索推荐 - 智能搜索和个性化音乐推荐
- ✅ 歌单管理 - 创建和管理个人歌单
- ✅ 云存储集成 - 华为云存储（Cloud Foundation Kit）支持
- ✅ 分布式播放 - HarmonyOS 跨设备协同播放
- ✅ 响应式界面 - 适配手机、平板、手表等多种设备

## 技术栈

### 核心技术
- **操作系统**: HarmonyOS NEXT
- **开发语言**: ArkTS
- **UI框架**: ArkUI（声明式UI）
- **应用模型**: Stage模型（推荐）
- **编译平台**: ArkCompiler
- **开发工具**: DevEco Studio NEXT Developer Beta1+

### HarmonyOS Kit
- **Audio Kit** - 音频播放与管理，支持麦克风状态检测
- **Cloud Foundation Kit** - 云存储集成（cloudStorage模块）
- **Background Tasks Kit** - 后台播放与代理提醒
- **Connectivity Kit** - 分布式网络通信
- **DRM Kit** - 数字版权保护（可选）

### 开发工具
- **IDE**: DevEco Studio NEXT Developer Beta1+
- **SDK**: HarmonyOS NEXT Developer Beta1 SDK+
- **测试工具**: DevEco Testing

## 项目结构

```
cloudmusic2/
├── AppScope/
│   ├── app.json5              # 应用级配置文件
│   └── resources/             # 应用级资源
├── entry/
│   ├── src/main/
│   │   ├── ets/
│   │   │   ├── entryability/  # Ability入口
│   │   │   ├── pages/         # 页面组件
│   │   │   │   ├── Index.ets  # 首页
│   │   │   │   ├── Player.ets # 播放器页面
│   │   │   │   └── ...
│   │   │   ├── components/    # 公共组件
│   │   │   ├── model/         # 数据模型
│   │   │   ├── utils/         # 工具函数
│   │   │   ├── api/           # 网络请求
│   │   │   └── constants/     # 常量定义
│   │   ├── resources/         # 模块资源
│   │   └── module.json5       # 模块配置文件
│   └── build-profile.json5    # 构建配置
├── features/                  # 特性模块（可选）
├── build-profile.json5        # 项目构建配置
├── hvigorfile.ts              # 构建脚本
├── oh-package.json5           # 依赖配置
└── README.md                  # 项目说明
```

## 快速开始

### 环境要求

- **操作系统**: Windows / macOS / Linux
- **开发工具**: DevEco Studio NEXT Developer Beta1 及以上
- **SDK版本**: HarmonyOS NEXT Developer Beta1 SDK 及以上
- **HarmonyOS系统**: HarmonyOS NEXT Developer Beta1 及以上（用于真机调试）
- **开发者账号**: 华为开发者联盟账号（需实名认证）

### 本地运行步骤

1. **克隆项目**
   ```bash
   git clone https://github.com/tonelcy/cloudmusic2.git
   cd cloudmusic2
   ```

2. **配置开发环境**
   
   - 打开 DevEco Studio
   - 选择 File -> Open，选择项目目录
   - 等待项目同步和依赖下载完成

3. **配置应用信息**
   
   修改 `AppScope/app.json5` 中的应用配置：
   ```json5
   {
     "app": {
       "bundleName": "com.tonelcy.cloudmusic",
       "vendor": "tonelcy",
       "versionCode": 1000000,
       "versionName": "1.0.0",
       "icon": "$media:app_icon",
       "label": "$string:app_name"
     }
   }
   ```

4. **配置权限**
   
   在 `entry/src/main/module.json5` 中配置必要权限：
   ```json5
   "requestPermissions": [
     {
       "name": "ohos.permission.INTERNET",
       "reason": "$string:internet_permission_reason",
       "usedScene": {
         "abilities": ["EntryAbility"],
         "when": "always"
       }
     },
     {
       "name": "ohos.permission.READ_MEDIA",
       "reason": "$string:media_permission_reason",
       "usedScene": {
         "abilities": ["EntryAbility"],
         "when": "always"
       }
     },
     {
       "name": "ohos.permission.PUBLISH_AGENT_REMINDER",
       "reason": "$string:reminder_permission_reason",
       "usedScene": {
         "abilities": ["EntryAbility"],
         "when": "always"
       }
     }
   ]
   ```

5. **运行应用**
   
   - 选择设备（模拟器或真机）
   - 点击运行按钮或使用快捷键 Shift+F10
   - 应用将在设备上安装并启动

## 核心功能说明

### 音乐播放
使用 Audio Kit 实现音频播放功能：
```typescript
// 使用 Audio Kit 播放音乐示例
import audio from '@ohos.multimedia.audio';

const audioRenderer = await audio.createAudioRenderer();
audioRenderer.play();
```

### 云存储
使用 Cloud Foundation Kit 的 cloudStorage 模块管理云文件：
```typescript
import cloudStorage from '@ohos.cloud.cloudStorage';

const bucket = cloudStorage.getStorageBucket();
const fileList = await bucket.list('/music/');
```

### 分布式能力
利用 HarmonyOS 分布式特性实现跨设备协同：
```typescript
// 分布式通信示例
import distributedDeviceManager from '@ohos.distributedDeviceManager';
import distributedData from '@ohos.data.distributedData';
```

## 开发指南

### 学习资源

- **ArkTS语言**: [学习ArkTS语言](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/introduction-to-arkts)
- **ArkUI框架**: [ArkUI基本语法概述](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/arkts-basic-syntax-overview)
- **Stage模型**: [Stage模型开发指南](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/application-dev-overview)
- **API参考**: [HarmonyOS API文档](https://developer.huawei.com/consumer/cn/doc/harmonyos-references)

### 添加新页面

1. 在 `entry/src/main/ets/pages/` 目录下创建新的 `.ets` 文件
2. 在 `entry/src/main/resources/base/profile/main_pages.json` 中注册页面路由
3. 实现页面UI和业务逻辑

### 代码规范

- 使用 **ArkTS** 严格语法模式
- 遵循声明式UI开发范式
- 合理使用状态管理（@State、@Prop、@Link、@Provide、@Consume）
- 完善的错误处理和日志记录
- 遵循华为开发者联盟的设计规范

### 常用API示例

#### 页面跳转
```typescript
import router from '@ohos.router';

router.pushUrl({
  url: 'pages/Player',
  params: { musicId: 123 }
});
```

#### 数据存储
```typescript
import preferences from '@ohos.data.preferences';

const dataPreferences = await preferences.getPreferences(this.context, 'userPreferences');
await dataPreferences.put('favoriteMusic', musicList);
await dataPreferences.flush();
```

#### 网络请求
```typescript
import http from '@ohos.net.http';

const httpRequest = http.createHttp();
const response = await httpRequest.request('https://api.example.com/music', {
  method: http.RequestMethod.GET
});
```

## 部署与发布

### 构建HAP

1. 在 DevEco Studio 中选择 Build -> Build Hap(s)/APP(s) -> Build Hap(s)
2. 构建完成后，HAP 文件位于 `entry/build/default/outputs/default/` 目录

### 发布到应用市场

1. 登录 [AppGallery Connect](https://developer.huawei.com/consumer/cn/service/josp/agc/index.html)
2. 创建应用项目并填写应用信息
3. 上传签名后的HAP/APP包
4. 提交审核，等待发布

## 常见问题

### 安装HAP时提示版本不匹配
请根据[版本说明](https://developer.huawei.com/consumer/cn/doc/harmonyos-releases/overview-allversion)检查设备SDK的API版本是否匹配。

### 编译或运行时无法找到头文件
- 编译时报错：请确认HarmonyOS版本，是否为最新版本
- 运行时报错：请确认设备SDK版本为API11及以上

### 更多FAQ
参见 [HarmonyOS常见问题](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/externaldevice-faqs)

## 性能优化建议

1. **UI渲染优化** - 合理使用 @Builder 和 @BuilderParam，避免不必要的组件重建
2. **状态管理** - 精确控制状态更新范围，避免全局状态频繁变化
3. **资源管理** - 及时释放音频、网络等资源，避免内存泄漏
4. **懒加载** - 使用 LazyForEach 实现列表懒加载，提升长列表性能
5. **后台任务** - 使用 Background Tasks Kit 处理后台播放，提升用户体验

## 贡献指南

欢迎参与项目开发！请提交 Issue 和 Pull Request。

## 许可证

MIT License

## 联系方式

- 项目地址: https://github.com/tonelcy/cloudmusic2
- 问题反馈: 请在 GitHub Issues 中提交
- HarmonyOS开发者: https://developer.huawei.com/consumer/cn/

---

**CloudMusic 2** - 基于 HarmonyOS 的原生音乐播放应用！