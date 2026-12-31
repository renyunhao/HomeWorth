# 家值

> 攒家分，把家值拉满。

家值是一款面向家庭的“家分”记账与互动 App：家人之间可以把家务、感谢和边界写成约定，用家庭内部流通的家分记录悬赏、奖励与惩罚，让付出被看见，让约定有分量。

<img src="apps/mobile/assets/branding/app_icon_1024.png" width="128" alt="家值应用图标" />

## 功能特性

- **家庭与家分账本**：创建家庭、邀请码加入；家分由服务端双分录账本记账，不自行加减余额，支持账本明细与幂等写操作。
- **事务清单与推荐模板**：按「不喜欢 / 喜欢」维护快捷清单；内置 8 条不喜欢、8 条喜欢推荐模板，可一键添加后直接发单。
- **悬赏订单**：不喜欢悬赏、喜欢悬赏、邀请与主动讨要；支持接取、完成、确认、取消、拒绝、还价与接受/拒绝还价，状态机由服务端驱动。
- **雷区约定**：写下讨厌对方对自己做的事并约定惩罚家分；对方可以事先议价，触发后前 3 次先提醒并可学习免除或接受扣分，第 4 次起必定扣除，惩罚家分从对方账户转给写下约定的家人。
- **首页与通知**：家庭余额、待确认/进行中订单、最新动态；站内通知与未读数，点击通知可跳转订单或雷区详情。
- **钱包与令牌**：钱包余额、账本明细、个人访问令牌管理。
- **完整测试**：后端 xUnit 单元/集成/API 契约测试；Flutter 单元与 Widget 测试，以及 MuMu 模拟器端到端联调。

## 技术栈

| 层 | 技术 |
| --- | --- |
| 客户端 | Flutter 3.24+ / Dart 3.5+，Riverpod、GoRouter、freezed、Dio |
| 后端 | .NET 8、ASP.NET Core Minimal API、EF Core、PostgreSQL 16 |
| 测试 | xUnit、WebApplicationFactory、Testcontainers / 本地 PostgreSQL、Flutter Widget Test |

## 目录结构

```text
apps/mobile/                 Flutter 客户端（Android / iOS / Windows）
  lib/core/                  网络封装、令牌与快照存储、路由守卫、主题、工具
  lib/features/              auth / household / templates / rules / orders / wallet / notifications / settings / sync / home
  lib/shared/widgets/        余额卡片、确认弹窗、空状态、订单卡片等公共组件
  test/                      单元测试与 Widget 测试（桩 HTTP 适配器）
services/api/
  FamilyTrade.sln            .NET solution
  FamilyTrade.Domain/        领域规则（订单状态机、账本、还价、雷区规则）
  FamilyTrade.Infrastructure/ EF Core 实体与迁移、业务服务、DTO、快照
  FamilyTrade.Api/            Minimal API、鉴权、幂等、OpenAPI
  FamilyTrade.Tests/          领域单元测试、API 契约/权限测试、验收场景集成测试
deploy/docker-compose.yml    本地开发 PostgreSQL 16
docs/                        项目开发计划文档
```

## 快速开始

### 环境要求

- .NET SDK 8.0+
- Flutter 3.24+（Dart 3.5+）
- PostgreSQL 16（Docker Desktop，或本机 PostgreSQL）

### 1. 启动数据库

```powershell
docker compose -f deploy/docker-compose.yml up -d
docker compose -f deploy/docker-compose.yml ps
```

### 2. 启动后端

```powershell
dotnet run --project services/api/FamilyTrade.Api
```

默认监听 `http://localhost:8080`，健康检查：

```powershell
curl http://localhost:8080/health
```

- 启动时默认自动执行未应用的 EF 迁移（`Database:AutoMigrate=true`）。
- 连接字符串默认读取 `ConnectionStrings:Postgres`，可用环境变量 `ConnectionStrings__Postgres` 覆盖。
- 开发环境固定短信验证码为 `Auth:DevFixedCode`（默认 `123456`）；当前未接入生产短信通道。
- 开发环境签名密钥只用于本地调试，生产/共享环境请用 `Jwt__SigningKey` 覆盖，并替换数据库密码。
- OpenAPI 文档：`GET http://localhost:8080/openapi.json`。

### 3. 启动客户端

```powershell
cd apps/mobile
flutter pub get
flutter run --dart-define=API_BASE_URL=http://localhost:8080
```

- Android 模拟器访问宿主机后端时使用 `--dart-define=API_BASE_URL=http://10.0.2.2:8080`；MuMu 等支持端口转发的模拟器可执行 `adb reverse tcp:8080 tcp:8080` 后继续使用 `http://127.0.0.1:8080`。
- Android debug 构建需要 JDK 17；若默认 JDK 版本过高导致 `jlink` 失败，请先配置 JDK 17 并停止旧 Gradle daemon。
- 修改 `*_models.dart` 后重新生成 freezed/json_serializable 代码：

```powershell
flutter pub run build_runner build --delete-conflicting-outputs
```

### 4. 手工体验路径

1. 登录页输入手机号 → 获取验证码（开发环境固定 `123456`）→ 登录。
2. 没有家庭时创建家庭或凭邀请码加入；新家庭初始家分为 0。
3. 清单页可新增清单项，或打开「推荐模板」一键添加常见事务。
4. 底部导航进入「雷区」，可写下雷区约定；对方可在详情页议价，触发后的处理按以下规则流转。
5. 首页可发布订单，钱包页查看账本，通知页查看并跳转最新动态。

## 雷区约定规则说明

- 每条雷区约定由一名家庭成员针对另一名成员创建，包含标题、说明、惩罚家分值、触发次数与版本号。
- 同一规则前 3 次触发先生成待处理提醒并通知对方：对方可选择学习免除（不动账）或接受扣分（立即从对方账户转给写下约定的家人）；第 4 次起触发直接扣分，不可学习免除。
- 对方可在没有待处理项时对惩罚值议价，由写下约定的人接受或拒绝；接受后更新惩罚值，拒绝则保持原价。
- 同一规则同时只允许存在一条待处理议价或一条待处理提醒；有待处理项时禁止修改、停用或再次触发。前 3 次提醒与议价目前没有自动超时，需要对方手动处理。
- 第 4 次起若对方余额不足，整笔事务回滚并返回余额不足，不占用触发次数与幂等键，余额充足后可使用同一幂等键重试。
- 学习免除在客户端表现为 3 题小课堂，答对后调用 `learn` 接口；服务端只记录学习免除状态，不校验题目内容。

## 后端 API 一览

- 认证：`POST /api/auth/sms/send`、`/api/auth/login`、`/api/auth/refresh`、`/api/auth/logout`；个人访问令牌：`GET/POST /api/personal-access-tokens`、`DELETE /api/personal-access-tokens/{id}`。
- 家庭：`POST /api/households`、`POST /api/households/join`、`GET /api/households/me`。
- 事务清单：`GET/POST /api/templates`、`PATCH/DELETE /api/templates/{id}`。
- 订单：`GET/POST /api/orders`、`GET /api/orders/{id}`、`POST /api/orders/{id}/{accept,complete,confirm,cancel,reject,offers}`、`POST /api/offers/{id}/{accept,decline}`。
- 雷区约定：`GET/POST /api/rules`、`GET/PATCH/DELETE /api/rules/{id}`、`POST /api/rules/{id}/violations`、`POST /api/rules/{id}/offers`、`POST /api/rule-offers/{id}/{accept,decline}`、`POST /api/rule-violations/{id}/{learn,pay}`。
- 钱包与同步：`GET /api/wallet`、`GET /api/wallet/ledger`、`GET /api/sync`。
- 通知与推送：`GET /api/notifications`、`POST /api/notifications/{id}/read`、`POST /api/push-tokens`。
- 除认证、PAT 管理、通知已读、push-tokens 等接口外，写接口必须携带 `Idempotency-Key`；涉及状态变更的动作需携带 `expectedVersion`。
- 错误响应统一信封：`{"error":{"code","message","details"}}`。

## 测试

```powershell
# 后端：编译 + 领域/集成/契约测试
dotnet build services/api/FamilyTrade.sln
dotnet test services/api/FamilyTrade.sln
```

集成测试优先读取环境变量 `JZLM_TEST_POSTGRES`（指向可建库的 PostgreSQL 管理连接），未设置时由 Testcontainers 启动 `postgres:16-alpine`：

```powershell
$env:JZLM_TEST_POSTGRES = 'Host=localhost;Port=5432;Database=postgres;Username=postgres;Password=postgres'
dotnet test services/api/FamilyTrade.sln
```

```powershell
# 客户端：静态检查 + 单元/Widget 测试
cd apps/mobile
flutter analyze
flutter test
```

## 客户端实现要点

- 登录态：refresh token 存 `flutter_secure_storage`，access token 只放内存；启动时用 refresh token 换取 access token 并调用 `GET /api/sync` 恢复数据，只读快照 JSON 缓存在 `shared_preferences`。
- 网络：Dio 拦截器统一附加 `Authorization` 与写接口 `Idempotency-Key`；401 使用 refresh token 刷新一次并重放原请求，刷新失败清空登录态回登录页。
- 幂等与重试：网络超时/断连自动用同一 key 重试一次，业务失败不重试；写接口返回的 `order / rule / wallet / household` 直接覆盖本地快照，客户端不自行加减余额。
- 按钮渲染：订单详情与雷区详情按钮严格按服务端返回的 `allowedActions` 渲染；雷区触发提醒的 `learn` 使用 violation 自身的 `version`。
- 页面路由：`/splash`、`/login`、`/bind`、`/home`、`/templates`、`/rules`、`/rules/:id`、`/orders/new`、`/orders/:id`、`/wallet`、`/notifications`、`/settings/tokens`。

## 当前边界

- 厂商推送未接入：服务端推送发送目前为 `LoggingPushSender` 占位实现，站内通知与未读数已实现。
- 生产短信通道未接入：当前仅支持开发环境固定验证码登录。
- Android 已在 MuMu 模拟器（Android 15）联调验证；iOS 尚未在真机/模拟器实测。
- Windows 桌面端未作为主要交付验证目标。

## 开源协议

本项目基于 [GNU Affero General Public License v3.0](LICENSE)（AGPL-3.0）开源。

你可以自由使用、修改和分发本项目；如果修改后的版本通过网络向用户提供服务，需要按 AGPL-3.0 的要求向这些用户提供对应的完整源码。详见 [LICENSE](LICENSE)。
