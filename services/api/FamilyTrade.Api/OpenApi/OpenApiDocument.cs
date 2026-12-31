namespace FamilyTrade.Api.OpenApi;

/// <summary>
/// 手写 OpenAPI 3.1 文档；与实现的路由、DTO、枚举保持一致，由集成测试校验路由清单与文档一致。
/// </summary>
public static class OpenApiDocument
{
    public const string Json = """
{
  "openapi": "3.1.0",
  "info": {
    "title": "家值拉满 API",
    "version": "1.0.0",
    "description": "家庭虚拟币（家分）任务与悬赏接口。写接口请求头带 Authorization: Bearer <token> 与 Idempotency-Key；同一用户同一 Idempotency-Key 重放首次成功响应，业务失败不占用 key。订单写请求体带 expectedVersion（必须是当前 version，否则返回 409 VERSION_CONFLICT）。App 登录态使用 JWT access token（15 分钟）；个人访问令牌（jzlm_pat_ 前缀）只能调用业务接口，不能调用令牌管理接口。错误响应统一为 {\"error\":{\"code\",\"message\",\"details\"}}。"
  },
  "servers": [
    { "url": "http://localhost:8080" }
  ],
  "components": {
    "securitySchemes": {
      "appBearer": {
        "type": "http",
        "scheme": "bearer",
        "bearerFormat": "JWT",
        "description": "App 登录态 access token，有效期 15 分钟，只放客户端内存"
      },
      "personalAccessToken": {
        "type": "http",
        "scheme": "bearer",
        "bearerFormat": "jzlm_pat_<base64url>",
        "description": "个人访问令牌，长期有效直到撤销；与本人权限相同，撤销后下一次请求立即 401"
      }
    },
    "parameters": {
      "IdempotencyKey": {
        "name": "Idempotency-Key",
        "in": "header",
        "required": true,
        "description": "客户端每次独立业务动作生成一个新的 UUID；同一次动作的网络重试复用原 key。最长 200 字符。",
        "schema": { "type": "string", "minLength": 1, "maxLength": 200 }
      },
      "Id": {
        "name": "id",
        "in": "path",
        "required": true,
        "schema": { "type": "string", "format": "uuid" }
      }
    },
    "responses": {
      "BadRequest": {
        "description": "VALIDATION_ERROR / INVALID_VERIFICATION_CODE",
        "content": { "application/json": { "schema": { "$ref": "#/components/schemas/ErrorResponse" } } }
      },
      "Unauthorized": {
        "description": "UNAUTHORIZED：access token 或 refresh token 失效、缺失，个人访问令牌无效或已撤销",
        "content": { "application/json": { "schema": { "$ref": "#/components/schemas/ErrorResponse" } } }
      },
      "Forbidden": {
        "description": "FORBIDDEN_ACTOR：不是订单对应角色，或个人访问令牌调用了令牌管理接口",
        "content": { "application/json": { "schema": { "$ref": "#/components/schemas/ErrorResponse" } } }
      },
      "NotFound": {
        "description": "NOT_FOUND：订单、报价、事务清单、家庭或邀请码不存在",
        "content": { "application/json": { "schema": { "$ref": "#/components/schemas/ErrorResponse" } } }
      },
      "Conflict": {
        "description": "INVALID_STATE / VERSION_CONFLICT / OFFER_PENDING_EXISTS / ALREADY_IN_HOUSEHOLD / NOT_IN_HOUSEHOLD",
        "content": { "application/json": { "schema": { "$ref": "#/components/schemas/ErrorResponse" } } }
      },
      "InsufficientBalance": {
        "description": "INSUFFICIENT_BALANCE：details 带 availableBalance、requiredPrice 等当前数值",
        "content": { "application/json": { "schema": { "$ref": "#/components/schemas/ErrorResponse" } } }
      },
      "RateLimited": {
        "description": "SMS_RATE_LIMITED：验证码发送过于频繁",
        "content": { "application/json": { "schema": { "$ref": "#/components/schemas/ErrorResponse" } } }
      }
    },
    "schemas": {
      "ErrorDetail": {
        "type": "object",
        "required": ["code", "message"],
        "properties": {
          "code": { "type": "string", "enum": ["VALIDATION_ERROR", "UNAUTHORIZED", "FORBIDDEN_ACTOR", "INVALID_STATE", "VERSION_CONFLICT", "OFFER_PENDING_EXISTS", "INSUFFICIENT_BALANCE", "NOT_FOUND", "INVALID_VERIFICATION_CODE", "SMS_RATE_LIMITED", "ALREADY_IN_HOUSEHOLD", "NOT_IN_HOUSEHOLD", "INTERNAL_ERROR"] },
          "message": { "type": "string" },
          "details": { "type": ["object", "null"], "additionalProperties": true }
        }
      },
      "ErrorResponse": {
        "type": "object",
        "required": ["error"],
        "properties": { "error": { "$ref": "#/components/schemas/ErrorDetail" } }
      },
      "OkResponse": {
        "type": "object",
        "required": ["ok"],
        "properties": { "ok": { "type": "boolean" } }
      },
      "HealthResponse": {
        "type": "object",
        "required": ["status", "service", "timeUtc"],
        "properties": {
          "status": { "type": "string" },
          "service": { "type": "string" },
          "timeUtc": { "type": "string", "format": "date-time" }
        }
      },
      "SmsSendRequest": {
        "type": "object",
        "required": ["phone"],
        "properties": { "phone": { "type": "string", "pattern": "^1[3-9][0-9]{9}$" } }
      },
      "SmsSendResponse": {
        "type": "object",
        "required": ["expiresInSeconds", "resendAfterSeconds"],
        "properties": {
          "expiresInSeconds": { "type": "integer" },
          "resendAfterSeconds": { "type": "integer" }
        }
      },
      "LoginRequest": {
        "type": "object",
        "required": ["phone", "code"],
        "properties": {
          "phone": { "type": "string" },
          "code": { "type": "string" }
        }
      },
      "RefreshRequest": {
        "type": "object",
        "required": ["refreshToken"],
        "properties": { "refreshToken": { "type": "string" } }
      },
      "LogoutRequest": {
        "type": "object",
        "properties": { "refreshToken": { "type": ["string", "null"] } }
      },
      "User": {
        "type": "object",
        "required": ["id", "phoneMasked", "nickname", "createdAt"],
        "properties": {
          "id": { "type": "string", "format": "uuid" },
          "phoneMasked": { "type": "string" },
          "nickname": { "type": "string" },
          "avatarUrl": { "type": ["string", "null"] },
          "createdAt": { "type": "string", "format": "date-time" }
        }
      },
      "AuthResponse": {
        "type": "object",
        "required": ["accessToken", "refreshToken", "expiresInSeconds", "user"],
        "properties": {
          "accessToken": { "type": "string" },
          "refreshToken": { "type": "string" },
          "expiresInSeconds": { "type": "integer" },
          "user": { "$ref": "#/components/schemas/User" }
        }
      },
      "Member": {
        "type": "object",
        "required": ["userId", "nickname", "role", "balance", "joinedAt"],
        "properties": {
          "userId": { "type": "string", "format": "uuid" },
          "nickname": { "type": "string" },
          "role": { "type": "string", "enum": ["OWNER", "MEMBER"] },
          "balance": { "type": "integer", "format": "int64" },
          "joinedAt": { "type": "string", "format": "date-time" }
        }
      },
      "Household": {
        "type": "object",
        "required": ["id", "name", "inviteCode", "createdAt", "members"],
        "properties": {
          "id": { "type": "string", "format": "uuid" },
          "name": { "type": "string" },
          "inviteCode": { "type": "string" },
          "createdAt": { "type": "string", "format": "date-time" },
          "members": { "type": "array", "items": { "$ref": "#/components/schemas/Member" } }
        }
      },
      "Wallet": {
        "type": "object",
        "required": ["availableBalance", "escrowedAmount"],
        "properties": {
          "availableBalance": { "type": "integer", "format": "int64" },
          "escrowedAmount": { "type": "integer", "format": "int64" }
        }
      },
      "HouseholdResponse": {
        "type": "object",
        "required": ["household", "wallet"],
        "properties": {
          "household": { "$ref": "#/components/schemas/Household" },
          "wallet": { "$ref": "#/components/schemas/Wallet" }
        }
      },
      "CreateHouseholdRequest": {
        "type": "object",
        "required": ["name"],
        "properties": { "name": { "type": "string", "minLength": 1, "maxLength": 50 } }
      },
      "JoinHouseholdRequest": {
        "type": "object",
        "required": ["inviteCode"],
        "properties": { "inviteCode": { "type": "string" } }
      },
      "TemplateCategory": { "type": "string", "enum": ["DISLIKE", "LIKE"] },
      "Template": {
        "type": "object",
        "required": ["id", "ownerId", "category", "title", "description", "defaultPrice", "isActive", "createdAt", "updatedAt"],
        "properties": {
          "id": { "type": "string", "format": "uuid" },
          "ownerId": { "type": "string", "format": "uuid" },
          "category": { "$ref": "#/components/schemas/TemplateCategory" },
          "title": { "type": "string" },
          "description": { "type": "string" },
          "defaultPrice": { "type": "integer", "format": "int64" },
          "isActive": { "type": "boolean" },
          "createdAt": { "type": "string", "format": "date-time" },
          "updatedAt": { "type": "string", "format": "date-time" }
        }
      },
      "CreateTemplateRequest": {
        "type": "object",
        "required": ["category", "title", "defaultPrice"],
        "properties": {
          "category": { "$ref": "#/components/schemas/TemplateCategory" },
          "title": { "type": "string", "minLength": 1, "maxLength": 100 },
          "description": { "type": ["string", "null"], "maxLength": 1000 },
          "defaultPrice": { "type": "integer", "format": "int64", "minimum": 1 }
        }
      },
      "UpdateTemplateRequest": {
        "type": "object",
        "properties": {
          "title": { "type": ["string", "null"] },
          "description": { "type": ["string", "null"] },
          "defaultPrice": { "type": ["integer", "null"], "format": "int64", "minimum": 1 },
          "category": { "anyOf": [{ "$ref": "#/components/schemas/TemplateCategory" }, { "type": "null" }] }
        }
      },
      "TemplateResponse": {
        "type": "object",
        "required": ["template"],
        "properties": { "template": { "$ref": "#/components/schemas/Template" } }
      },
      "TemplateListResponse": {
        "type": "object",
        "required": ["templates"],
        "properties": { "templates": { "type": "array", "items": { "$ref": "#/components/schemas/Template" } } }
      },
      "OrderType": { "type": "string", "enum": ["DISLIKE_BOUNTY", "LIKE_BOUNTY", "INVITE", "CLAIM"] },
      "OrderStatus": { "type": "string", "enum": ["OPEN", "ACCEPTED", "COMPLETED", "SETTLED", "CANCELED"] },
      "OfferStatus": { "type": "string", "enum": ["PENDING", "ACCEPTED", "DECLINED", "CANCELED"] },
      "AllowedAction": {
        "type": "string",
        "enum": ["accept", "complete", "confirm", "cancel", "reject", "counter_offer", "accept_offer", "decline_offer"],
        "description": "针对当前用户的 allowedActions 取值：accept 接取或同意、complete 标记完成、confirm 确认结算、cancel 撤单、reject 拒绝、counter_offer 提交还价、accept_offer 接受还价、decline_offer 拒绝还价"
      },
      "OrderEventType": {
        "type": "string",
        "enum": ["CREATED", "ACCEPTED", "COMPLETED", "CONFIRMED", "CANCELED", "REJECTED", "OFFER_SUBMITTED", "OFFER_ACCEPTED", "OFFER_DECLINED"]
      },
      "NotificationType": {
        "type": "string",
        "enum": ["ORDER_CREATED", "ORDER_OFFERED", "ORDER_OFFER_ACCEPTED", "ORDER_OFFER_DECLINED", "ORDER_ACCEPTED", "ORDER_COMPLETED", "ORDER_CONFIRMED", "ORDER_CANCELED", "ORDER_REJECTED", "RULE_CREATED", "RULE_UPDATED", "RULE_OFFERED", "RULE_OFFER_ACCEPTED", "RULE_OFFER_DECLINED", "RULE_PENALTY_WARNING", "RULE_PENALTY_WAIVED", "RULE_PENALTY_DEDUCTED"]
      },
      "CreateOrderRequest": {
        "type": "object",
        "required": ["type", "price"],
        "properties": {
          "type": { "$ref": "#/components/schemas/OrderType" },
          "title": { "type": ["string", "null"], "description": "引用事务清单时可省略，由清单项补齐" },
          "description": { "type": ["string", "null"] },
          "price": { "type": "integer", "format": "int64", "minimum": 1 },
          "templateId": { "type": ["string", "null"], "format": "uuid", "description": "DISLIKE_BOUNTY/INVITE 引用 DISLIKE 分类，LIKE_BOUNTY 引用 LIKE 分类；CLAIM 不能引用" },
          "counterpartyId": { "type": ["string", "null"], "format": "uuid", "description": "INVITE 为被邀请人，CLAIM 为付款方；悬赏为空" }
        }
      },
      "ExpectedVersionRequest": {
        "type": "object",
        "required": ["expectedVersion"],
        "properties": { "expectedVersion": { "type": "integer", "minimum": 1 } }
      },
      "SubmitOfferRequest": {
        "type": "object",
        "required": ["amount", "reason", "expectedVersion"],
        "properties": {
          "amount": { "type": "integer", "format": "int64", "minimum": 1 },
          "reason": { "type": "string", "minLength": 1, "maxLength": 500 },
          "expectedVersion": { "type": "integer", "minimum": 1 }
        }
      },
      "Offer": {
        "type": "object",
        "required": ["id", "orderId", "roundNo", "proposerId", "amount", "reason", "status", "createdAt"],
        "properties": {
          "id": { "type": "string", "format": "uuid" },
          "orderId": { "type": "string", "format": "uuid" },
          "roundNo": { "type": "integer" },
          "proposerId": { "type": "string", "format": "uuid" },
          "amount": { "type": "integer", "format": "int64" },
          "reason": { "type": "string" },
          "status": { "$ref": "#/components/schemas/OfferStatus" },
          "createdAt": { "type": "string", "format": "date-time" },
          "resolvedAt": { "type": ["string", "null"], "format": "date-time" }
        }
      },
      "OrderEvent": {
        "type": "object",
        "required": ["id", "orderId", "actorId", "eventType", "payload", "createdAt"],
        "properties": {
          "id": { "type": "string", "format": "uuid" },
          "orderId": { "type": "string", "format": "uuid" },
          "actorId": { "type": "string", "format": "uuid" },
          "eventType": { "$ref": "#/components/schemas/OrderEventType" },
          "payload": { "type": "object", "additionalProperties": true },
          "createdAt": { "type": "string", "format": "date-time" }
        }
      },
      "Order": {
        "type": "object",
        "required": ["id", "householdId", "type", "status", "creatorId", "title", "description", "currentPrice", "version", "allowedActions", "offers", "events", "createdAt", "updatedAt"],
        "properties": {
          "id": { "type": "string", "format": "uuid" },
          "householdId": { "type": "string", "format": "uuid" },
          "type": { "$ref": "#/components/schemas/OrderType" },
          "status": { "$ref": "#/components/schemas/OrderStatus" },
          "creatorId": { "type": "string", "format": "uuid" },
          "doerId": { "type": ["string", "null"], "format": "uuid" },
          "counterpartyId": { "type": ["string", "null"], "format": "uuid" },
          "templateId": { "type": ["string", "null"], "format": "uuid" },
          "title": { "type": "string" },
          "description": { "type": "string" },
          "currentPrice": { "type": "integer", "format": "int64" },
          "acceptedPrice": { "type": ["integer", "null"], "format": "int64" },
          "version": { "type": "integer" },
          "allowedActions": { "type": "array", "items": { "$ref": "#/components/schemas/AllowedAction" } },
          "offers": { "type": "array", "items": { "$ref": "#/components/schemas/Offer" } },
          "events": { "type": "array", "items": { "$ref": "#/components/schemas/OrderEvent" } },
          "createdAt": { "type": "string", "format": "date-time" },
          "updatedAt": { "type": "string", "format": "date-time" },
          "acceptedAt": { "type": ["string", "null"], "format": "date-time" },
          "completedAt": { "type": ["string", "null"], "format": "date-time" },
          "settledAt": { "type": ["string", "null"], "format": "date-time" },
          "canceledAt": { "type": ["string", "null"], "format": "date-time" }
        }
      },
      "OrderSummary": {
        "type": "object",
        "required": ["id", "householdId", "type", "status", "creatorId", "title", "description", "currentPrice", "version", "allowedActions", "createdAt", "updatedAt"],
        "properties": {
          "id": { "type": "string", "format": "uuid" },
          "householdId": { "type": "string", "format": "uuid" },
          "type": { "$ref": "#/components/schemas/OrderType" },
          "status": { "$ref": "#/components/schemas/OrderStatus" },
          "creatorId": { "type": "string", "format": "uuid" },
          "doerId": { "type": ["string", "null"], "format": "uuid" },
          "counterpartyId": { "type": ["string", "null"], "format": "uuid" },
          "templateId": { "type": ["string", "null"], "format": "uuid" },
          "title": { "type": "string" },
          "description": { "type": "string" },
          "currentPrice": { "type": "integer", "format": "int64" },
          "acceptedPrice": { "type": ["integer", "null"], "format": "int64" },
          "version": { "type": "integer" },
          "allowedActions": { "type": "array", "items": { "$ref": "#/components/schemas/AllowedAction" } },
          "createdAt": { "type": "string", "format": "date-time" },
          "updatedAt": { "type": "string", "format": "date-time" },
          "acceptedAt": { "type": ["string", "null"], "format": "date-time" },
          "completedAt": { "type": ["string", "null"], "format": "date-time" },
          "settledAt": { "type": ["string", "null"], "format": "date-time" },
          "canceledAt": { "type": ["string", "null"], "format": "date-time" }
        }
      },
      "OrderListResponse": {
        "type": "object",
        "required": ["orders"],
        "properties": { "orders": { "type": "array", "items": { "$ref": "#/components/schemas/OrderSummary" } } }
      },
      "OrderMutationResponse": {
        "type": "object",
        "required": ["order", "wallet", "household"],
        "properties": {
          "order": { "$ref": "#/components/schemas/Order" },
          "wallet": { "$ref": "#/components/schemas/Wallet" },
          "household": { "$ref": "#/components/schemas/Household" }
        }
      },
      "CreatePatRequest": {
        "type": "object",
        "required": ["name"],
        "properties": { "name": { "type": "string", "minLength": 1, "maxLength": 50 } }
      },
      "Pat": {
        "type": "object",
        "required": ["id", "name", "tokenPrefix", "createdAt", "isActive"],
        "properties": {
          "id": { "type": "string", "format": "uuid" },
          "name": { "type": "string" },
          "tokenPrefix": { "type": "string" },
          "createdAt": { "type": "string", "format": "date-time" },
          "lastUsedAt": { "type": ["string", "null"], "format": "date-time" },
          "revokedAt": { "type": ["string", "null"], "format": "date-time" },
          "isActive": { "type": "boolean" }
        }
      },
      "PatCreateResponse": {
        "type": "object",
        "required": ["token", "personalAccessToken"],
        "properties": {
          "token": { "type": "string", "description": "明文令牌，只在创建时返回一次" },
          "personalAccessToken": { "$ref": "#/components/schemas/Pat" }
        }
      },
      "PatListResponse": {
        "type": "object",
        "required": ["items"],
        "properties": { "items": { "type": "array", "items": { "$ref": "#/components/schemas/Pat" } } }
      },
      "Notification": {
        "type": "object",
        "required": ["id", "type", "title", "body", "payload", "createdAt"],
        "properties": {
          "id": { "type": "string", "format": "uuid" },
          "type": { "$ref": "#/components/schemas/NotificationType" },
          "title": { "type": "string" },
          "body": { "type": "string" },
          "payload": { "type": "object", "additionalProperties": true },
          "readAt": { "type": ["string", "null"], "format": "date-time" },
          "createdAt": { "type": "string", "format": "date-time" }
        }
      },
      "NotificationListResponse": {
        "type": "object",
        "required": ["items", "unreadCount"],
        "properties": {
          "items": { "type": "array", "items": { "$ref": "#/components/schemas/Notification" } },
          "unreadCount": { "type": "integer" }
        }
      },
      "NotificationReadResponse": {
        "type": "object",
        "required": ["notification", "unreadCount"],
        "properties": {
          "notification": { "$ref": "#/components/schemas/Notification" },
          "unreadCount": { "type": "integer" }
        }
      },
      "PushTokenRequest": {
        "type": "object",
        "required": ["platform", "token"],
        "properties": {
          "platform": { "type": "string", "enum": ["android", "ios"] },
          "token": { "type": "string", "minLength": 1, "maxLength": 500 }
        }
      },
      "PushTokenResponse": {
        "type": "object",
        "required": ["id", "platform", "updatedAt"],
        "properties": {
          "id": { "type": "string", "format": "uuid" },
          "platform": { "type": "string" },
          "updatedAt": { "type": "string", "format": "date-time" }
        }
      },
      "LedgerEntry": {
        "type": "object",
        "required": ["id", "txnId", "transactionType", "amount", "balanceAfter", "refType", "refId", "createdAt"],
        "properties": {
          "id": { "type": "string", "format": "uuid" },
          "txnId": { "type": "string", "format": "uuid" },
          "transactionType": { "type": "string", "enum": ["MINT", "ESCROW_HOLD", "ESCROW_RELEASE", "ESCROW_REFUND", "ESCROW_ADJUST", "TRANSFER", "PENALTY_TRANSFER"] },
          "amount": { "type": "integer", "format": "int64" },
          "balanceAfter": { "type": "integer", "format": "int64" },
          "refType": { "type": "string" },
          "refId": { "type": "string", "format": "uuid" },
          "orderTitle": { "type": ["string", "null"] },
          "createdAt": { "type": "string", "format": "date-time" }
        }
      },
      "LedgerResponse": {
        "type": "object",
        "required": ["items", "wallet"],
        "properties": {
          "items": { "type": "array", "items": { "$ref": "#/components/schemas/LedgerEntry" } },
          "wallet": { "$ref": "#/components/schemas/Wallet" }
        }
      },
      "SyncResponse": {
        "type": "object",
        "required": ["serverTimeUtc", "user", "household", "wallet", "templates", "orders", "rules", "notifications"],
        "properties": {
          "serverTimeUtc": { "type": "string", "format": "date-time" },
          "user": { "$ref": "#/components/schemas/User" },
          "household": { "anyOf": [{ "$ref": "#/components/schemas/Household" }, { "type": "null" }] },
          "wallet": { "anyOf": [{ "$ref": "#/components/schemas/Wallet" }, { "type": "null" }] },
          "templates": { "type": "array", "items": { "$ref": "#/components/schemas/Template" } },
          "orders": { "type": "array", "items": { "$ref": "#/components/schemas/OrderSummary" } },
          "rules": { "type": "array", "items": { "$ref": "#/components/schemas/RuleSummary" } },
          "notifications": { "$ref": "#/components/schemas/NotificationListResponse" }
        }
      },
      "RuleAllowedAction": {
        "type": "string",
        "enum": ["trigger", "counter_offer", "accept_offer", "decline_offer", "learn", "pay", "edit", "deactivate"]
      },
      "RuleViolationStatus": { "type": "string", "enum": ["PENDING", "WAIVED", "DEDUCTED"] },
      "CreateRuleRequest": {
        "type": "object",
        "required": ["targetId", "title", "penaltyPrice"],
        "properties": {
          "targetId": { "type": "string", "format": "uuid" },
          "title": { "type": "string", "minLength": 1, "maxLength": 100 },
          "description": { "type": ["string", "null"], "maxLength": 1000 },
          "penaltyPrice": { "type": "integer", "format": "int64", "minimum": 1 }
        }
      },
      "UpdateRuleRequest": {
        "type": "object",
        "required": ["expectedVersion"],
        "properties": {
          "title": { "type": ["string", "null"] },
          "description": { "type": ["string", "null"] },
          "penaltyPrice": { "type": ["integer", "null"], "format": "int64", "minimum": 1 },
          "expectedVersion": { "type": "integer", "minimum": 1 }
        }
      },
      "RuleOffer": {
        "type": "object",
        "required": ["id", "ruleId", "roundNo", "proposerId", "amount", "reason", "status", "createdAt"],
        "properties": {
          "id": { "type": "string", "format": "uuid" },
          "ruleId": { "type": "string", "format": "uuid" },
          "roundNo": { "type": "integer" },
          "proposerId": { "type": "string", "format": "uuid" },
          "amount": { "type": "integer", "format": "int64" },
          "reason": { "type": "string" },
          "status": { "$ref": "#/components/schemas/OfferStatus" },
          "createdAt": { "type": "string", "format": "date-time" },
          "resolvedAt": { "type": ["string", "null"], "format": "date-time" }
        }
      },
      "RuleViolation": {
        "type": "object",
        "required": ["id", "ruleId", "sequenceNo", "penaltyPrice", "status", "isWaivable", "version", "allowedActions", "createdAt"],
        "properties": {
          "id": { "type": "string", "format": "uuid" },
          "ruleId": { "type": "string", "format": "uuid" },
          "sequenceNo": { "type": "integer" },
          "penaltyPrice": { "type": "integer", "format": "int64" },
          "status": { "$ref": "#/components/schemas/RuleViolationStatus" },
          "isWaivable": { "type": "boolean" },
          "version": { "type": "integer" },
          "allowedActions": { "type": "array", "items": { "$ref": "#/components/schemas/RuleAllowedAction" } },
          "createdAt": { "type": "string", "format": "date-time" },
          "resolvedAt": { "type": ["string", "null"], "format": "date-time" }
        }
      },
      "Rule": {
        "type": "object",
        "required": ["id", "householdId", "authorId", "targetId", "title", "description", "penaltyPrice", "violationCount", "waivableRemaining", "waivableLimit", "version", "isActive", "allowedActions", "offers", "violations", "createdAt", "updatedAt"],
        "properties": {
          "id": { "type": "string", "format": "uuid" },
          "householdId": { "type": "string", "format": "uuid" },
          "authorId": { "type": "string", "format": "uuid" },
          "targetId": { "type": "string", "format": "uuid" },
          "title": { "type": "string" },
          "description": { "type": "string" },
          "penaltyPrice": { "type": "integer", "format": "int64" },
          "violationCount": { "type": "integer" },
          "waivableRemaining": { "type": "integer" },
          "waivableLimit": { "type": "integer" },
          "version": { "type": "integer" },
          "isActive": { "type": "boolean" },
          "allowedActions": { "type": "array", "items": { "$ref": "#/components/schemas/RuleAllowedAction" } },
          "offers": { "type": "array", "items": { "$ref": "#/components/schemas/RuleOffer" } },
          "violations": { "type": "array", "items": { "$ref": "#/components/schemas/RuleViolation" } },
          "createdAt": { "type": "string", "format": "date-time" },
          "updatedAt": { "type": "string", "format": "date-time" }
        }
      },
      "RuleSummary": {
        "type": "object",
        "required": ["id", "householdId", "authorId", "targetId", "title", "description", "penaltyPrice", "violationCount", "waivableRemaining", "waivableLimit", "version", "isActive", "allowedActions", "createdAt", "updatedAt"],
        "properties": {
          "id": { "type": "string", "format": "uuid" },
          "householdId": { "type": "string", "format": "uuid" },
          "authorId": { "type": "string", "format": "uuid" },
          "targetId": { "type": "string", "format": "uuid" },
          "title": { "type": "string" },
          "description": { "type": "string" },
          "penaltyPrice": { "type": "integer", "format": "int64" },
          "violationCount": { "type": "integer" },
          "waivableRemaining": { "type": "integer" },
          "waivableLimit": { "type": "integer" },
          "version": { "type": "integer" },
          "isActive": { "type": "boolean" },
          "allowedActions": { "type": "array", "items": { "$ref": "#/components/schemas/RuleAllowedAction" } },
          "pendingOfferId": { "type": ["string", "null"], "format": "uuid" },
          "pendingOfferAmount": { "type": ["integer", "null"], "format": "int64" },
          "pendingViolationId": { "type": ["string", "null"], "format": "uuid" },
          "pendingViolationSequence": { "type": ["integer", "null"] },
          "pendingViolationPrice": { "type": ["integer", "null"], "format": "int64" },
          "createdAt": { "type": "string", "format": "date-time" },
          "updatedAt": { "type": "string", "format": "date-time" }
        }
      },
      "RuleListResponse": {
        "type": "object",
        "required": ["rules"],
        "properties": { "rules": { "type": "array", "items": { "$ref": "#/components/schemas/RuleSummary" } } }
      },
      "RuleMutationResponse": {
        "type": "object",
        "required": ["rule", "wallet", "household"],
        "properties": {
          "rule": { "$ref": "#/components/schemas/Rule" },
          "wallet": { "$ref": "#/components/schemas/Wallet" },
          "household": { "$ref": "#/components/schemas/Household" }
        }
      }
    }
  },
  "paths": {
    "/health": {
      "get": {
        "tags": ["system"],
        "summary": "健康检查",
        "responses": {
          "200": { "description": "服务正常", "content": { "application/json": { "schema": { "$ref": "#/components/schemas/HealthResponse" } } } }
        }
      }
    },
    "/openapi.json": {
      "get": {
        "tags": ["system"],
        "summary": "OpenAPI 3.1 接口文档（匿名可读）",
        "responses": { "200": { "description": "OpenAPI 文档", "content": { "application/json": { "schema": { "type": "object" } } } } }
      }
    },
    "/api/auth/sms/send": {
      "post": {
        "tags": ["auth"],
        "summary": "发送短信验证码（6 位、5 分钟有效、60 秒重发间隔、按手机号和 IP 限流）",
        "requestBody": { "required": true, "content": { "application/json": { "schema": { "$ref": "#/components/schemas/SmsSendRequest" } } } },
        "responses": {
          "200": { "description": "已发送", "content": { "application/json": { "schema": { "$ref": "#/components/schemas/SmsSendResponse" } } } },
          "400": { "$ref": "#/components/responses/BadRequest" },
          "429": { "$ref": "#/components/responses/RateLimited" }
        }
      }
    },
    "/api/auth/login": {
      "post": {
        "tags": ["auth"],
        "summary": "手机号验证码登录，首次登录自动创建用户",
        "requestBody": { "required": true, "content": { "application/json": { "schema": { "$ref": "#/components/schemas/LoginRequest" } } } },
        "responses": {
          "200": { "description": "登录成功", "content": { "application/json": { "schema": { "$ref": "#/components/schemas/AuthResponse" } } } },
          "400": { "$ref": "#/components/responses/BadRequest" }
        }
      }
    },
    "/api/auth/refresh": {
      "post": {
        "tags": ["auth"],
        "summary": "用 refresh token 换新 access token 并轮换 refresh token",
        "requestBody": { "required": true, "content": { "application/json": { "schema": { "$ref": "#/components/schemas/RefreshRequest" } } } },
        "responses": {
          "200": { "description": "刷新成功", "content": { "application/json": { "schema": { "$ref": "#/components/schemas/AuthResponse" } } } },
          "400": { "$ref": "#/components/responses/BadRequest" },
          "401": { "$ref": "#/components/responses/Unauthorized" }
        }
      }
    },
    "/api/auth/logout": {
      "post": {
        "tags": ["auth"],
        "summary": "退出登录，撤销当前 refresh token",
        "requestBody": { "required": true, "content": { "application/json": { "schema": { "$ref": "#/components/schemas/LogoutRequest" } } } },
        "responses": {
          "200": { "description": "已退出", "content": { "application/json": { "schema": { "$ref": "#/components/schemas/OkResponse" } } } }
        }
      }
    },
    "/api/personal-access-tokens": {
      "get": {
        "tags": ["personal-access-tokens"],
        "summary": "查询本人个人访问令牌（不含明文，仅 App 登录态可调用）",
        "security": [{ "appBearer": [] }],
        "responses": {
          "200": { "description": "令牌列表", "content": { "application/json": { "schema": { "$ref": "#/components/schemas/PatListResponse" } } } },
          "401": { "$ref": "#/components/responses/Unauthorized" },
          "403": { "$ref": "#/components/responses/Forbidden" }
        }
      },
      "post": {
        "tags": ["personal-access-tokens"],
        "summary": "创建个人访问令牌，明文只返回一次（仅 App 登录态可调用，不参与幂等响应缓存）",
        "security": [{ "appBearer": [] }],
        "requestBody": { "required": true, "content": { "application/json": { "schema": { "$ref": "#/components/schemas/CreatePatRequest" } } } },
        "responses": {
          "201": { "description": "已创建", "content": { "application/json": { "schema": { "$ref": "#/components/schemas/PatCreateResponse" } } } },
          "400": { "$ref": "#/components/responses/BadRequest" },
          "401": { "$ref": "#/components/responses/Unauthorized" },
          "403": { "$ref": "#/components/responses/Forbidden" }
        }
      }
    },
    "/api/personal-access-tokens/{id}": {
      "delete": {
        "tags": ["personal-access-tokens"],
        "summary": "撤销个人访问令牌，撤销后下一次请求立即 401（仅 App 登录态可调用）",
        "security": [{ "appBearer": [] }],
        "parameters": [{ "$ref": "#/components/parameters/Id" }],
        "responses": {
          "200": { "description": "已撤销", "content": { "application/json": { "schema": { "$ref": "#/components/schemas/Pat" } } } },
          "401": { "$ref": "#/components/responses/Unauthorized" },
          "403": { "$ref": "#/components/responses/Forbidden" },
          "404": { "$ref": "#/components/responses/NotFound" }
        }
      }
    },
    "/api/households": {
      "post": {
        "tags": ["household"],
        "summary": "创建家庭并成为 OWNER，同时创建家庭 MINT 账户与本人 USER 账户",
        "security": [{ "appBearer": [] }, { "personalAccessToken": [] }],
        "parameters": [{ "$ref": "#/components/parameters/IdempotencyKey" }],
        "requestBody": { "required": true, "content": { "application/json": { "schema": { "$ref": "#/components/schemas/CreateHouseholdRequest" } } } },
        "responses": {
          "201": { "description": "已创建", "content": { "application/json": { "schema": { "$ref": "#/components/schemas/HouseholdResponse" } } } },
          "400": { "$ref": "#/components/responses/BadRequest" },
          "401": { "$ref": "#/components/responses/Unauthorized" },
          "409": { "$ref": "#/components/responses/Conflict" }
        }
      }
    },
    "/api/households/join": {
      "post": {
        "tags": ["household"],
        "summary": "通过邀请码加入家庭，不限制成员人数",
        "security": [{ "appBearer": [] }, { "personalAccessToken": [] }],
        "parameters": [{ "$ref": "#/components/parameters/IdempotencyKey" }],
        "requestBody": { "required": true, "content": { "application/json": { "schema": { "$ref": "#/components/schemas/JoinHouseholdRequest" } } } },
        "responses": {
          "200": { "description": "已加入", "content": { "application/json": { "schema": { "$ref": "#/components/schemas/HouseholdResponse" } } } },
          "400": { "$ref": "#/components/responses/BadRequest" },
          "401": { "$ref": "#/components/responses/Unauthorized" },
          "404": { "$ref": "#/components/responses/NotFound" },
          "409": { "$ref": "#/components/responses/Conflict" }
        }
      }
    },
    "/api/households/me": {
      "get": {
        "tags": ["household"],
        "summary": "查看当前家庭与成员余额",
        "security": [{ "appBearer": [] }, { "personalAccessToken": [] }],
        "responses": {
          "200": { "description": "当前家庭", "content": { "application/json": { "schema": { "$ref": "#/components/schemas/Household" } } } },
          "401": { "$ref": "#/components/responses/Unauthorized" },
          "409": { "$ref": "#/components/responses/Conflict" }
        }
      }
    },
    "/api/templates": {
      "get": {
        "tags": ["templates"],
        "summary": "查询家庭事务清单（默认只返回启用项）",
        "security": [{ "appBearer": [] }, { "personalAccessToken": [] }],
        "parameters": [
          { "name": "category", "in": "query", "required": false, "schema": { "$ref": "#/components/schemas/TemplateCategory" } },
          { "name": "ownerId", "in": "query", "required": false, "schema": { "type": "string", "format": "uuid" } },
          { "name": "includeInactive", "in": "query", "required": false, "schema": { "type": "boolean", "default": false } }
        ],
        "responses": {
          "200": { "description": "事务清单", "content": { "application/json": { "schema": { "$ref": "#/components/schemas/TemplateListResponse" } } } },
          "401": { "$ref": "#/components/responses/Unauthorized" },
          "409": { "$ref": "#/components/responses/Conflict" }
        }
      },
      "post": {
        "tags": ["templates"],
        "summary": "新增事务清单项",
        "security": [{ "appBearer": [] }, { "personalAccessToken": [] }],
        "parameters": [{ "$ref": "#/components/parameters/IdempotencyKey" }],
        "requestBody": { "required": true, "content": { "application/json": { "schema": { "$ref": "#/components/schemas/CreateTemplateRequest" } } } },
        "responses": {
          "201": { "description": "已创建", "content": { "application/json": { "schema": { "$ref": "#/components/schemas/TemplateResponse" } } } },
          "400": { "$ref": "#/components/responses/BadRequest" },
          "401": { "$ref": "#/components/responses/Unauthorized" },
          "409": { "$ref": "#/components/responses/Conflict" }
        }
      }
    },
    "/api/templates/{id}": {
      "patch": {
        "tags": ["templates"],
        "summary": "修改事务清单项（仅创建人）",
        "security": [{ "appBearer": [] }, { "personalAccessToken": [] }],
        "parameters": [{ "$ref": "#/components/parameters/Id" }, { "$ref": "#/components/parameters/IdempotencyKey" }],
        "requestBody": { "required": true, "content": { "application/json": { "schema": { "$ref": "#/components/schemas/UpdateTemplateRequest" } } } },
        "responses": {
          "200": { "description": "已修改", "content": { "application/json": { "schema": { "$ref": "#/components/schemas/TemplateResponse" } } } },
          "400": { "$ref": "#/components/responses/BadRequest" },
          "401": { "$ref": "#/components/responses/Unauthorized" },
          "403": { "$ref": "#/components/responses/Forbidden" },
          "404": { "$ref": "#/components/responses/NotFound" },
          "409": { "$ref": "#/components/responses/Conflict" }
        }
      },
      "delete": {
        "tags": ["templates"],
        "summary": "停用事务清单项（软删除，仅创建人）",
        "security": [{ "appBearer": [] }, { "personalAccessToken": [] }],
        "parameters": [{ "$ref": "#/components/parameters/Id" }, { "$ref": "#/components/parameters/IdempotencyKey" }],
        "responses": {
          "200": { "description": "已停用", "content": { "application/json": { "schema": { "$ref": "#/components/schemas/TemplateResponse" } } } },
          "401": { "$ref": "#/components/responses/Unauthorized" },
          "403": { "$ref": "#/components/responses/Forbidden" },
          "404": { "$ref": "#/components/responses/NotFound" }
        }
      }
    },
    "/api/orders": {
      "get": {
        "tags": ["orders"],
        "summary": "订单列表（按创建时间倒序），返回当前用户的 allowedActions",
        "security": [{ "appBearer": [] }, { "personalAccessToken": [] }],
        "parameters": [
          { "name": "status", "in": "query", "required": false, "schema": { "$ref": "#/components/schemas/OrderStatus" } },
          { "name": "type", "in": "query", "required": false, "schema": { "$ref": "#/components/schemas/OrderType" } }
        ],
        "responses": {
          "200": { "description": "订单列表", "content": { "application/json": { "schema": { "$ref": "#/components/schemas/OrderListResponse" } } } },
          "401": { "$ref": "#/components/responses/Unauthorized" },
          "409": { "$ref": "#/components/responses/Conflict" }
        }
      },
      "post": {
        "tags": ["orders"],
        "summary": "创建悬赏（不喜欢/喜欢）、邀请或讨要；DISLIKE_BOUNTY 不扣币，LIKE_BOUNTY/INVITE 立即扣发布方进托管",
        "security": [{ "appBearer": [] }, { "personalAccessToken": [] }],
        "parameters": [{ "$ref": "#/components/parameters/IdempotencyKey" }],
        "requestBody": { "required": true, "content": { "application/json": { "schema": { "$ref": "#/components/schemas/CreateOrderRequest" } } } },
        "responses": {
          "201": { "description": "已创建，返回最新 order 与 wallet/household 快照", "content": { "application/json": { "schema": { "$ref": "#/components/schemas/OrderMutationResponse" } } } },
          "400": { "$ref": "#/components/responses/BadRequest" },
          "401": { "$ref": "#/components/responses/Unauthorized" },
          "404": { "$ref": "#/components/responses/NotFound" },
          "409": { "$ref": "#/components/responses/Conflict" },
          "422": { "$ref": "#/components/responses/InsufficientBalance" }
        }
      }
    },
    "/api/orders/{id}": {
      "get": {
        "tags": ["orders"],
        "summary": "订单详情：包含报价记录、时间线和当前用户的 allowedActions",
        "security": [{ "appBearer": [] }, { "personalAccessToken": [] }],
        "parameters": [{ "$ref": "#/components/parameters/Id" }],
        "responses": {
          "200": { "description": "订单详情", "content": { "application/json": { "schema": { "$ref": "#/components/schemas/Order" } } } },
          "401": { "$ref": "#/components/responses/Unauthorized" },
          "404": { "$ref": "#/components/responses/NotFound" }
        }
      }
    },
    "/api/orders/{id}/accept": {
      "post": {
        "tags": ["orders"],
        "summary": "接取悬赏、接受邀请或同意讨要（讨要同意立即扣款并 SETTLED）",
        "security": [{ "appBearer": [] }, { "personalAccessToken": [] }],
        "parameters": [{ "$ref": "#/components/parameters/Id" }, { "$ref": "#/components/parameters/IdempotencyKey" }],
        "requestBody": { "required": true, "content": { "application/json": { "schema": { "$ref": "#/components/schemas/ExpectedVersionRequest" } } } },
        "responses": {
          "200": { "description": "已受理", "content": { "application/json": { "schema": { "$ref": "#/components/schemas/OrderMutationResponse" } } } },
          "400": { "$ref": "#/components/responses/BadRequest" },
          "401": { "$ref": "#/components/responses/Unauthorized" },
          "403": { "$ref": "#/components/responses/Forbidden" },
          "404": { "$ref": "#/components/responses/NotFound" },
          "409": { "$ref": "#/components/responses/Conflict" },
          "422": { "$ref": "#/components/responses/InsufficientBalance" }
        }
      }
    },
    "/api/orders/{id}/complete": {
      "post": {
        "tags": ["orders"],
        "summary": "做事方标记完成",
        "security": [{ "appBearer": [] }, { "personalAccessToken": [] }],
        "parameters": [{ "$ref": "#/components/parameters/Id" }, { "$ref": "#/components/parameters/IdempotencyKey" }],
        "requestBody": { "required": true, "content": { "application/json": { "schema": { "$ref": "#/components/schemas/ExpectedVersionRequest" } } } },
        "responses": {
          "200": { "description": "已标记完成", "content": { "application/json": { "schema": { "$ref": "#/components/schemas/OrderMutationResponse" } } } },
          "400": { "$ref": "#/components/responses/BadRequest" },
          "401": { "$ref": "#/components/responses/Unauthorized" },
          "403": { "$ref": "#/components/responses/Forbidden" },
          "404": { "$ref": "#/components/responses/NotFound" },
          "409": { "$ref": "#/components/responses/Conflict" }
        }
      }
    },
    "/api/orders/{id}/confirm": {
      "post": {
        "tags": ["orders"],
        "summary": "发布方/发起方确认结算：DISLIKE_BOUNTY 铸币给 doer，LIKE_BOUNTY/INVITE 释放托管给 doer",
        "security": [{ "appBearer": [] }, { "personalAccessToken": [] }],
        "parameters": [{ "$ref": "#/components/parameters/Id" }, { "$ref": "#/components/parameters/IdempotencyKey" }],
        "requestBody": { "required": true, "content": { "application/json": { "schema": { "$ref": "#/components/schemas/ExpectedVersionRequest" } } } },
        "responses": {
          "200": { "description": "已结算", "content": { "application/json": { "schema": { "$ref": "#/components/schemas/OrderMutationResponse" } } } },
          "400": { "$ref": "#/components/responses/BadRequest" },
          "401": { "$ref": "#/components/responses/Unauthorized" },
          "403": { "$ref": "#/components/responses/Forbidden" },
          "404": { "$ref": "#/components/responses/NotFound" },
          "409": { "$ref": "#/components/responses/Conflict" }
        }
      }
    },
    "/api/orders/{id}/cancel": {
      "post": {
        "tags": ["orders"],
        "summary": "发布方/发起方撤单（仅 OPEN）；托管订单原路退回，待处理还价作废",
        "security": [{ "appBearer": [] }, { "personalAccessToken": [] }],
        "parameters": [{ "$ref": "#/components/parameters/Id" }, { "$ref": "#/components/parameters/IdempotencyKey" }],
        "requestBody": { "required": true, "content": { "application/json": { "schema": { "$ref": "#/components/schemas/ExpectedVersionRequest" } } } },
        "responses": {
          "200": { "description": "已撤单", "content": { "application/json": { "schema": { "$ref": "#/components/schemas/OrderMutationResponse" } } } },
          "400": { "$ref": "#/components/responses/BadRequest" },
          "401": { "$ref": "#/components/responses/Unauthorized" },
          "403": { "$ref": "#/components/responses/Forbidden" },
          "404": { "$ref": "#/components/responses/NotFound" },
          "409": { "$ref": "#/components/responses/Conflict" }
        }
      }
    },
    "/api/orders/{id}/reject": {
      "post": {
        "tags": ["orders"],
        "summary": "被邀请人或付款方拒绝（仅 INVITE/CLAIM 的 OPEN 状态）；INVITE 退回托管",
        "security": [{ "appBearer": [] }, { "personalAccessToken": [] }],
        "parameters": [{ "$ref": "#/components/parameters/Id" }, { "$ref": "#/components/parameters/IdempotencyKey" }],
        "requestBody": { "required": true, "content": { "application/json": { "schema": { "$ref": "#/components/schemas/ExpectedVersionRequest" } } } },
        "responses": {
          "200": { "description": "已拒绝", "content": { "application/json": { "schema": { "$ref": "#/components/schemas/OrderMutationResponse" } } } },
          "400": { "$ref": "#/components/responses/BadRequest" },
          "401": { "$ref": "#/components/responses/Unauthorized" },
          "403": { "$ref": "#/components/responses/Forbidden" },
          "404": { "$ref": "#/components/responses/NotFound" },
          "409": { "$ref": "#/components/responses/Conflict" }
        }
      }
    },
    "/api/orders/{id}/offers": {
      "post": {
        "tags": ["offers"],
        "summary": "提交还价：同一订单只允许一条 PENDING 还价；CLAIM 付款方还价金额不得超过当前可用余额",
        "security": [{ "appBearer": [] }, { "personalAccessToken": [] }],
        "parameters": [{ "$ref": "#/components/parameters/Id" }, { "$ref": "#/components/parameters/IdempotencyKey" }],
        "requestBody": { "required": true, "content": { "application/json": { "schema": { "$ref": "#/components/schemas/SubmitOfferRequest" } } } },
        "responses": {
          "201": { "description": "已提交", "content": { "application/json": { "schema": { "$ref": "#/components/schemas/OrderMutationResponse" } } } },
          "400": { "$ref": "#/components/responses/BadRequest" },
          "401": { "$ref": "#/components/responses/Unauthorized" },
          "403": { "$ref": "#/components/responses/Forbidden" },
          "404": { "$ref": "#/components/responses/NotFound" },
          "409": { "$ref": "#/components/responses/Conflict" },
          "422": { "$ref": "#/components/responses/InsufficientBalance" }
        }
      }
    },
    "/api/offers/{id}/accept": {
      "post": {
        "tags": ["offers"],
        "summary": "发布方/发起方接受还价：托管订单调整差额，CLAIM 立即扣款结算为 SETTLED（余额不足失败且订单保持原状）",
        "security": [{ "appBearer": [] }, { "personalAccessToken": [] }],
        "parameters": [{ "$ref": "#/components/parameters/Id" }, { "$ref": "#/components/parameters/IdempotencyKey" }],
        "requestBody": { "required": true, "content": { "application/json": { "schema": { "$ref": "#/components/schemas/ExpectedVersionRequest" } } } },
        "responses": {
          "200": { "description": "已接受", "content": { "application/json": { "schema": { "$ref": "#/components/schemas/OrderMutationResponse" } } } },
          "400": { "$ref": "#/components/responses/BadRequest" },
          "401": { "$ref": "#/components/responses/Unauthorized" },
          "403": { "$ref": "#/components/responses/Forbidden" },
          "404": { "$ref": "#/components/responses/NotFound" },
          "409": { "$ref": "#/components/responses/Conflict" },
          "422": { "$ref": "#/components/responses/InsufficientBalance" }
        }
      }
    },
    "/api/offers/{id}/decline": {
      "post": {
        "tags": ["offers"],
        "summary": "发布方/发起方拒绝还价",
        "security": [{ "appBearer": [] }, { "personalAccessToken": [] }],
        "parameters": [{ "$ref": "#/components/parameters/Id" }, { "$ref": "#/components/parameters/IdempotencyKey" }],
        "requestBody": { "required": true, "content": { "application/json": { "schema": { "$ref": "#/components/schemas/ExpectedVersionRequest" } } } },
        "responses": {
          "200": { "description": "已拒绝", "content": { "application/json": { "schema": { "$ref": "#/components/schemas/OrderMutationResponse" } } } },
          "400": { "$ref": "#/components/responses/BadRequest" },
          "401": { "$ref": "#/components/responses/Unauthorized" },
          "403": { "$ref": "#/components/responses/Forbidden" },
          "404": { "$ref": "#/components/responses/NotFound" },
          "409": { "$ref": "#/components/responses/Conflict" }
        }
      }
    },
    "/api/rules": {
      "get": {
        "tags": ["rules"],
        "summary": "查询家庭雷区约定列表，返回当前用户的 allowedActions 与待处理摘要",
        "security": [{ "appBearer": [] }, { "personalAccessToken": [] }],
        "responses": {
          "200": { "description": "雷区列表", "content": { "application/json": { "schema": { "$ref": "#/components/schemas/RuleListResponse" } } } },
          "401": { "$ref": "#/components/responses/Unauthorized" },
          "409": { "$ref": "#/components/responses/Conflict" }
        }
      },
      "post": {
        "tags": ["rules"],
        "summary": "写下一条雷区约定：指定对方、行为与惩罚值；创建后通知对方，对方可事先议价",
        "security": [{ "appBearer": [] }, { "personalAccessToken": [] }],
        "parameters": [{ "$ref": "#/components/parameters/IdempotencyKey" }],
        "requestBody": { "required": true, "content": { "application/json": { "schema": { "$ref": "#/components/schemas/CreateRuleRequest" } } } },
        "responses": {
          "201": { "description": "已创建", "content": { "application/json": { "schema": { "$ref": "#/components/schemas/RuleMutationResponse" } } } },
          "400": { "$ref": "#/components/responses/BadRequest" },
          "401": { "$ref": "#/components/responses/Unauthorized" },
          "409": { "$ref": "#/components/responses/Conflict" }
        }
      }
    },
    "/api/rules/{id}": {
      "get": {
        "tags": ["rules"],
        "summary": "雷区详情：含议价记录、触发与扣分记录、当前用户 allowedActions",
        "security": [{ "appBearer": [] }, { "personalAccessToken": [] }],
        "parameters": [{ "$ref": "#/components/parameters/Id" }],
        "responses": {
          "200": { "description": "雷区详情", "content": { "application/json": { "schema": { "$ref": "#/components/schemas/Rule" } } } },
          "401": { "$ref": "#/components/responses/Unauthorized" },
          "404": { "$ref": "#/components/responses/NotFound" }
        }
      },
      "patch": {
        "tags": ["rules"],
        "summary": "修改雷区约定（仅当事人，且没有待处理议价或扣分提醒）",
        "security": [{ "appBearer": [] }, { "personalAccessToken": [] }],
        "parameters": [{ "$ref": "#/components/parameters/Id" }, { "$ref": "#/components/parameters/IdempotencyKey" }],
        "requestBody": { "required": true, "content": { "application/json": { "schema": { "$ref": "#/components/schemas/UpdateRuleRequest" } } } },
        "responses": {
          "200": { "description": "已修改", "content": { "application/json": { "schema": { "$ref": "#/components/schemas/RuleMutationResponse" } } } },
          "400": { "$ref": "#/components/responses/BadRequest" },
          "401": { "$ref": "#/components/responses/Unauthorized" },
          "403": { "$ref": "#/components/responses/Forbidden" },
          "404": { "$ref": "#/components/responses/NotFound" },
          "409": { "$ref": "#/components/responses/Conflict" }
        }
      },
      "delete": {
        "tags": ["rules"],
        "summary": "停用雷区约定（软删除，仅当事人，且没有待处理扣分提醒）",
        "security": [{ "appBearer": [] }, { "personalAccessToken": [] }],
        "parameters": [{ "$ref": "#/components/parameters/Id" }, { "$ref": "#/components/parameters/IdempotencyKey" }],
        "responses": {
          "200": { "description": "已停用", "content": { "application/json": { "schema": { "$ref": "#/components/schemas/RuleMutationResponse" } } } },
          "401": { "$ref": "#/components/responses/Unauthorized" },
          "403": { "$ref": "#/components/responses/Forbidden" },
          "404": { "$ref": "#/components/responses/NotFound" },
          "409": { "$ref": "#/components/responses/Conflict" }
        }
      }
    },
    "/api/rules/{id}/violations": {
      "post": {
        "tags": ["rules"],
        "summary": "当事人发起扣分：前三次生成待处理提醒，对方可学习免除或接受扣分；第四次起立即从对方扣分给当事人",
        "security": [{ "appBearer": [] }, { "personalAccessToken": [] }],
        "parameters": [{ "$ref": "#/components/parameters/Id" }, { "$ref": "#/components/parameters/IdempotencyKey" }],
        "requestBody": { "required": true, "content": { "application/json": { "schema": { "$ref": "#/components/schemas/ExpectedVersionRequest" } } } },
        "responses": {
          "201": { "description": "已触发", "content": { "application/json": { "schema": { "$ref": "#/components/schemas/RuleMutationResponse" } } } },
          "400": { "$ref": "#/components/responses/BadRequest" },
          "401": { "$ref": "#/components/responses/Unauthorized" },
          "403": { "$ref": "#/components/responses/Forbidden" },
          "404": { "$ref": "#/components/responses/NotFound" },
          "409": { "$ref": "#/components/responses/Conflict" },
          "422": { "$ref": "#/components/responses/InsufficientBalance" }
        }
      }
    },
    "/api/rules/{id}/offers": {
      "post": {
        "tags": ["rules"],
        "summary": "对方向当事人提交雷区惩罚值议价",
        "security": [{ "appBearer": [] }, { "personalAccessToken": [] }],
        "parameters": [{ "$ref": "#/components/parameters/Id" }, { "$ref": "#/components/parameters/IdempotencyKey" }],
        "requestBody": { "required": true, "content": { "application/json": { "schema": { "$ref": "#/components/schemas/SubmitOfferRequest" } } } },
        "responses": {
          "201": { "description": "已提交", "content": { "application/json": { "schema": { "$ref": "#/components/schemas/RuleMutationResponse" } } } },
          "400": { "$ref": "#/components/responses/BadRequest" },
          "401": { "$ref": "#/components/responses/Unauthorized" },
          "403": { "$ref": "#/components/responses/Forbidden" },
          "404": { "$ref": "#/components/responses/NotFound" },
          "409": { "$ref": "#/components/responses/Conflict" }
        }
      }
    },
    "/api/rule-offers/{id}/accept": {
      "post": {
        "tags": ["rules"],
        "summary": "当事人接受雷区议价并更新惩罚值",
        "security": [{ "appBearer": [] }, { "personalAccessToken": [] }],
        "parameters": [{ "$ref": "#/components/parameters/Id" }, { "$ref": "#/components/parameters/IdempotencyKey" }],
        "requestBody": { "required": true, "content": { "application/json": { "schema": { "$ref": "#/components/schemas/ExpectedVersionRequest" } } } },
        "responses": {
          "200": { "description": "已接受", "content": { "application/json": { "schema": { "$ref": "#/components/schemas/RuleMutationResponse" } } } },
          "400": { "$ref": "#/components/responses/BadRequest" },
          "401": { "$ref": "#/components/responses/Unauthorized" },
          "403": { "$ref": "#/components/responses/Forbidden" },
          "404": { "$ref": "#/components/responses/NotFound" },
          "409": { "$ref": "#/components/responses/Conflict" }
        }
      }
    },
    "/api/rule-offers/{id}/decline": {
      "post": {
        "tags": ["rules"],
        "summary": "当事人拒绝雷区议价，惩罚值保持不变",
        "security": [{ "appBearer": [] }, { "personalAccessToken": [] }],
        "parameters": [{ "$ref": "#/components/parameters/Id" }, { "$ref": "#/components/parameters/IdempotencyKey" }],
        "requestBody": { "required": true, "content": { "application/json": { "schema": { "$ref": "#/components/schemas/ExpectedVersionRequest" } } } },
        "responses": {
          "200": { "description": "已拒绝", "content": { "application/json": { "schema": { "$ref": "#/components/schemas/RuleMutationResponse" } } } },
          "400": { "$ref": "#/components/responses/BadRequest" },
          "401": { "$ref": "#/components/responses/Unauthorized" },
          "403": { "$ref": "#/components/responses/Forbidden" },
          "404": { "$ref": "#/components/responses/NotFound" },
          "409": { "$ref": "#/components/responses/Conflict" }
        }
      }
    },
    "/api/rule-violations/{id}/learn": {
      "post": {
        "tags": ["rules"],
        "summary": "对方完成学习，免除本次待处理扣分（仅前三次触发产生的待处理记录）",
        "security": [{ "appBearer": [] }, { "personalAccessToken": [] }],
        "parameters": [{ "$ref": "#/components/parameters/Id" }, { "$ref": "#/components/parameters/IdempotencyKey" }],
        "requestBody": { "required": true, "content": { "application/json": { "schema": { "$ref": "#/components/schemas/ExpectedVersionRequest" } } } },
        "responses": {
          "200": { "description": "已免除", "content": { "application/json": { "schema": { "$ref": "#/components/schemas/RuleMutationResponse" } } } },
          "400": { "$ref": "#/components/responses/BadRequest" },
          "401": { "$ref": "#/components/responses/Unauthorized" },
          "403": { "$ref": "#/components/responses/Forbidden" },
          "404": { "$ref": "#/components/responses/NotFound" },
          "409": { "$ref": "#/components/responses/Conflict" }
        }
      }
    },
    "/api/rule-violations/{id}/pay": {
      "post": {
        "tags": ["rules"],
        "summary": "对方接受本次待处理扣分，立即从对方账户扣除并转给当事人",
        "security": [{ "appBearer": [] }, { "personalAccessToken": [] }],
        "parameters": [{ "$ref": "#/components/parameters/Id" }, { "$ref": "#/components/parameters/IdempotencyKey" }],
        "requestBody": { "required": true, "content": { "application/json": { "schema": { "$ref": "#/components/schemas/ExpectedVersionRequest" } } } },
        "responses": {
          "200": { "description": "已扣分", "content": { "application/json": { "schema": { "$ref": "#/components/schemas/RuleMutationResponse" } } } },
          "400": { "$ref": "#/components/responses/BadRequest" },
          "401": { "$ref": "#/components/responses/Unauthorized" },
          "403": { "$ref": "#/components/responses/Forbidden" },
          "404": { "$ref": "#/components/responses/NotFound" },
          "409": { "$ref": "#/components/responses/Conflict" },
          "422": { "$ref": "#/components/responses/InsufficientBalance" }
        }
      }
    },
    "/api/wallet": {
      "get": {
        "tags": ["wallet"],
        "summary": "当前用户可用余额与托管中金额",
        "security": [{ "appBearer": [] }, { "personalAccessToken": [] }],
        "responses": {
          "200": { "description": "钱包", "content": { "application/json": { "schema": { "$ref": "#/components/schemas/Wallet" } } } },
          "401": { "$ref": "#/components/responses/Unauthorized" },
          "409": { "$ref": "#/components/responses/Conflict" }
        }
      }
    },
    "/api/wallet/ledger": {
      "get": {
        "tags": ["wallet"],
        "summary": "个人账本明细（按时间倒序，最多 200 条）",
        "security": [{ "appBearer": [] }, { "personalAccessToken": [] }],
        "responses": {
          "200": { "description": "账本明细", "content": { "application/json": { "schema": { "$ref": "#/components/schemas/LedgerResponse" } } } },
          "401": { "$ref": "#/components/responses/Unauthorized" },
          "409": { "$ref": "#/components/responses/Conflict" }
        }
      }
    },
    "/api/sync": {
      "get": {
        "tags": ["sync"],
        "summary": "全量快照同步：用户、家庭、钱包、启用的清单、订单摘要、通知",
        "security": [{ "appBearer": [] }, { "personalAccessToken": [] }],
        "responses": {
          "200": { "description": "全量快照", "content": { "application/json": { "schema": { "$ref": "#/components/schemas/SyncResponse" } } } },
          "401": { "$ref": "#/components/responses/Unauthorized" }
        }
      }
    },
    "/api/notifications": {
      "get": {
        "tags": ["notifications"],
        "summary": "通知列表（最近 50 条）与未读数",
        "security": [{ "appBearer": [] }, { "personalAccessToken": [] }],
        "responses": {
          "200": { "description": "通知列表", "content": { "application/json": { "schema": { "$ref": "#/components/schemas/NotificationListResponse" } } } },
          "401": { "$ref": "#/components/responses/Unauthorized" }
        }
      }
    },
    "/api/notifications/{id}/read": {
      "post": {
        "tags": ["notifications"],
        "summary": "标记通知已读（天然幂等，不需要 Idempotency-Key）",
        "security": [{ "appBearer": [] }, { "personalAccessToken": [] }],
        "parameters": [{ "$ref": "#/components/parameters/Id" }],
        "responses": {
          "200": { "description": "已读", "content": { "application/json": { "schema": { "$ref": "#/components/schemas/NotificationReadResponse" } } } },
          "401": { "$ref": "#/components/responses/Unauthorized" },
          "404": { "$ref": "#/components/responses/NotFound" }
        }
      }
    },
    "/api/push-tokens": {
      "post": {
        "tags": ["notifications"],
        "summary": "上报设备推送 token（按用户+平台+token 幂等 upsert，不需要 Idempotency-Key）",
        "security": [{ "appBearer": [] }, { "personalAccessToken": [] }],
        "requestBody": { "required": true, "content": { "application/json": { "schema": { "$ref": "#/components/schemas/PushTokenRequest" } } } },
        "responses": {
          "200": { "description": "已登记", "content": { "application/json": { "schema": { "$ref": "#/components/schemas/PushTokenResponse" } } } },
          "400": { "$ref": "#/components/responses/BadRequest" },
          "401": { "$ref": "#/components/responses/Unauthorized" }
        }
      }
    }
  }
}
""";
}