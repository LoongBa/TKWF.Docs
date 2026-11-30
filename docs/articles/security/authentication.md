---
title: 认证
description: 认证：Challenge-Response 登录、AuthController 接口、安全注册与登录流程
---
# 认证

TKWF 使用 **Challenge-Response** 认证协议，在不传输密码明文的前提下验证用户身份。

---

## Challenge-Response 流程

```
客户端                          服务器
  │                               │
  │  1. 请求 Challenge            │
  │─────────────────────────────→ │
  │                               │
  │  2. 返回 ChallengeToken/Salt/Iterations │
  │←───────────────────────────── │
  │                               │
  │  3. PBKDF2(password, salt, 600000) → clientHash │
  │     HMAC-SHA256(clientHash, ChallengeToken) → response │
  │     LoginByContextAsync(LoginContextInput) 提交 response │
  │─────────────────────────────→ │
  │                               │
  │  4. AES-256-GCM 解密存储的 clientHash → HMAC 比对 │
  │     验证通过 → 返回 LoginPayload（含 SessionKey）│
  │←───────────────────────────── │
```

### 安全特性

- **密码永不着地** — 网络传输的是 PBKDF2 clientHash 经 HMAC 派生的 response，不包含密码原文
- **防重放攻击** — 每次 ChallengeToken 不同，即使截获也无法重放
- **防中间人** — 服务端以 AES-256-GCM 解密存储的 clientHash，再用 ChallengeToken 做 HMAC-SHA256 比对

## 配置认证

```csharp
// 项目初始化器中配置（以源码与 D01/D02 为准）
options.Auth.Pbkdf2Iterations = 600000;              // PBKDF2 迭代次数
options.Auth.ChallengeTokenTtlMinutes = 10;          // ChallengeToken 有效期（分钟）
options.Auth.CredentialProtectionKeyBase64 =         // AES-256-GCM 凭据加密密钥
    Convert.ToBase64String(keyBytes);                // 生产环境放 Key Vault
```

## 客户端调用

### 获取 Challenge

```csharp
var challenge = await authClient.RequestChallengeAsync("username");
// 返回 ChallengeResponse: { ChallengeToken, Salt, Iterations }
```

### 提交 Response（统一登录）

```csharp
// 两步派生：PBKDF2(password, salt, 600000) → clientHash
//          HMAC-SHA256(clientHash, challengeToken) → response
var clientHash = Pbkdf2(password, challenge.Salt, challenge.Iterations);
var response = HmacSha256(clientHash, challenge.ChallengeToken);

var login = await authClient.LoginByContextAsync(new LoginContextInput(
    userName: "username",
    credential: response,
    loginFrom: loginFrom,
    authType: EnumLoginAuthType.SecurePassword));
// 返回 LoginPayload，会话键取 login.SessionKey
```

## 自定义认证

继承 `DomainUserHelperBase<TUserInfo>` 并 override 相应虚钩子（认证扩展点在此，而非处理器接口）：

```csharp
public class AppUserHelper : DomainUserHelperBase<AppUserInfo>
{
    // ① Challenge 阶段：提供 salt，业务经 user.Use<T>() 走统一服务解析入口查询
    protected override async Task<byte[]?> GetSaltAsync(
        DomainUser<AppUserInfo> user, string userName)
    {
        var entity = await user.Use<UserInfoDataService>()
            .EntityGetAsync(u => u.UserName == userName, default);
        return entity?.SaltHex is { Length: > 0 }
            ? Convert.FromHexString(entity.SaltHex)
            : null; // 用户不存在 → 框架用随机 salt 防枚举
    }

    // ② 凭据读取：查询 AES-256-GCM 加密后的 clientHash
    protected override async Task<string?> GetStoredBlobAsync(
        DomainUser<AppUserInfo> user, string userName) { ... }

    // ③ 注册/改密：ProtectClientHash(clientHash) 经 ICredentialProtector 加密后存储

    // ④ 登录路由基座：按 EnumLoginAuthType 分发，一般 override 子虚方法
    protected override async Task<AppUserInfo> OnUserLoginAsync(
        DomainUser<AppUserInfo> user, string userName, string credential,
        EnumLoginFrom loginFrom, EnumLoginAuthType authType, AuthContext context) { ... }
}
```

## 参考

- [授权](authorization.md)
- [Session 管理](session.md)
- [DomainUser 详解](../core-concepts/domain-user.md)