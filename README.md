# CloudMusic 2

## 项目概述

基于 Spring Boot 和云原生技术构建的音乐播放系统，提供完整的音乐管理、播放、分享功能。

## 功能特性

- ✅ 音乐库管理 - 上传、管理音乐文件和元数据
- ✅ 播放功能 - 在线音频播放和播放列表
- ✅ 用户系统 - 用户注册、登录、收藏
- ✅ 搜索推荐 - 智能搜索和音乐推荐
- ✅ 歌单管理 - 创建和管理个人歌单
- ✅ 云存储集成 - 对象存储服务集成
- ✅ 高性能播放 - 优化的流媒体服务
- ✅ 响应式界面 - 适配移动端和桌面端

## 技术栈

### 后端技术栈
- **核心框架**: Spring Boot
- **Web框架**: Spring Web
- **数据访问**: Spring Data JPA / MyBatis-Plus
- **数据库**: MySQL
- **缓存**: Redis + Spring Cache
- **搜索**: Elasticsearch（可选）
- **消息队列**: RabbitMQ / Kafka
- **对象存储**: OSS / MinIO
- **安全认证**: Spring Security + JWT
- **API文档**: Swagger / Knife4j
- **构建工具**: Maven

### 前端技术栈
- **框架**: Vue.js / React
- **UI组件**: Element Plus / Ant Design
- **状态管理**: Vuex / Pinia / Redux
- **路由**: Vue Router / React Router
- **HTTP客户端**: Axios
- **构建工具**: Vite / Webpack

## 项目结构

```
cloudmusic2/
├── cloudmusic-common/         # 公共模块
│   └── src/main/java/com/tonelcy/common/
├── cloudmusic-user/          # 用户服务
├── cloudmusic-music/         # 音乐服务
├── cloudmusic-playlist/      # 歌单服务
├── cloudmusic-recommend/     # 推荐服务
├── cloudmusic-search/        # 搜索服务
├── cloudmusic-gateway/       # 网关服务
├── cloudmusic-web/           # 前端项目
│   ├── src/
│   │   ├── views/            # 页面组件
│   │   ├── components/       # 公共组件
│   │   ├── api/              # API 调用
│   │   └── utils/            # 工具函数
│   └── package.json
├── docker/                   # Docker 配置
├── sql/                      # 数据库脚本
└── README.md                 # 项目说明
```

## 快速开始

### 环境要求

- JDK 8 或更高版本
- Maven 3.6+
- Node.js 14+
- MySQL 8.0+
- Redis 6.0+
- MinIO / OSS（对象存储）
- RabbitMQ 3.8+（可选）

### 本地运行步骤

1. **克隆项目**
   ```bash
   git clone https://github.com/tonelcy/cloudmusic2.git
   cd cloudmusic2
   ```

2. **初始化数据库**
   ```bash
   cd sql
   # 创建数据库并执行初始化脚本
   mysql -u root -p < schema.sql
   mysql -u root -p < data.sql
   ```

3. **配置环境**
   
   修改各服务的 `application.yml` 配置：
   ```yaml
   spring:
     datasource:
       url: jdbc:mysql://localhost:3306/cloudmusic
       username: root
       password: your-password
     redis:
       host: localhost
       port: 6379
   oss:
     endpoint: your-oss-endpoint
     access-key: your-access-key
     secret-key: your-secret-key
   ```

4. **启动后端服务**
   ```bash
   mvn clean install
   # 按顺序启动各服务
   cd cloudmusic-gateway && mvn spring-boot:run
   cd cloudmusic-user && mvn spring-boot:run
   # ... 启动其他服务
   ```

5. **启动前端服务**
   ```bash
   cd cloudmusic-web
   npm install
   npm run dev
   ```

6. **访问应用**
   - 前端地址: http://localhost:3000
   - API 网关: http://localhost:8080
   - API 文档: http://localhost:8080/doc.html

## API 接口示例

### 获取音乐列表

```bash
GET /music/list
Response:
{
  "code": 200,
  "data": [
    {
      "id": 1,
      "title": "歌曲名称",
      "artist": "艺术家",
      "album": "专辑",
      "duration": 240
    }
  ]
}
```

### 搜索音乐

```bash
GET /music/search?keyword=love
Response:
{
  "code": 200,
  "data": [...] // 搜索结果
}
```

### 上传音乐

```bash
POST /music/upload
Content-Type: multipart/form-data
file: [音乐文件]
metadata: {"title": "歌曲", "artist": "艺术家"}
```

## 数据库设计

主要数据表：
- `user` - 用户表
- `music` - 音乐表
- `album` - 专辑表
- `artist` - 艺术家表
- `playlist` - 歌单表
- `playlist_song` - 歌单歌曲关联表
- `user_favorite` - 用户收藏表
- `play_history` - 播放历史表

## 开发指南

### 添加新功能

1. 在相应服务中实现业务逻辑
2. 创建 API 接口
3. 添加前端页面和交互
4. 编写测试用例
5. 更新文档

### 代码规范

- 遵循 RESTful API 设计
- 统一的返回格式和错误码
- 使用 Spring 验证注解进行参数验证
- 完善的日志记录
- 合理的异常处理

## 部署

### Docker 部署

```bash
cd docker
docker-compose up -d
```

### 传统部署

打包各服务并部署到相应服务器，配置 Nginx 作为反向代理。

## 性能优化建议

1. **使用 CDN** - 静态资源和音乐文件使用 CDN 加速
2. **缓存策略** - 合理配置 Redis 缓存热点数据
3. **数据库优化** - 索引优化、分库分表（数据量大时）
4. **异步处理** - 使用消息队列处理耗时操作
5. **流式传输** - 优化音频流传输，支持范围请求

## 贡献指南

欢迎参与项目开发！请提交 Issue 和 Pull Request。

## 许可证

MIT License

## 联系方式

- 项目地址: https://github.com/tonelcy/cloudmusic2
- 问题反馈: 请在 GitHub Issues 中提交

---

**CloudMusic 2** - 现代化的音乐播放系统！