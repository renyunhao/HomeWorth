using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using System.Security.Cryptography;
using System.Text;
using FamilyTrade.Infrastructure.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;
using Microsoft.IdentityModel.Tokens;

namespace FamilyTrade.Infrastructure.Services;

/// <summary>JWT 访问令牌、refresh token 与个人访问令牌的生成与校验。</summary>
public sealed class TokenService
{
    public const string PatTokenPrefix = "jzlm_pat_";
    public const string AuthTypeClaim = "auth_type";

    private readonly FamilyTradeDbContext _db;
    private readonly TimeProvider _time;
    private readonly string _issuer;
    private readonly SymmetricSecurityKey _signingKey;

    public TokenService(FamilyTradeDbContext db, IConfiguration configuration, TimeProvider time)
    {
        _db = db;
        _time = time;
        _issuer = configuration["Jwt:Issuer"] ?? "family-trade";
        var signingKey = configuration["Jwt:SigningKey"];
        if (string.IsNullOrWhiteSpace(signingKey) || Encoding.UTF8.GetByteCount(signingKey) < 32)
        {
            throw new InvalidOperationException("缺少配置 Jwt:SigningKey，或长度不足 32 字节");
        }

        _signingKey = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(signingKey));
        AccessTokenSeconds = int.TryParse(configuration["Jwt:AccessTokenMinutes"], out var minutes) && minutes > 0
            ? minutes * 60
            : 15 * 60;
        RefreshTokenDays = int.TryParse(configuration["Auth:RefreshTokenDays"], out var days) && days > 0 ? days : 30;
    }

    public int AccessTokenSeconds { get; }

    public int RefreshTokenDays { get; }

    public string CreateAccessToken(Guid userId)
    {
        var now = _time.GetUtcNow().UtcDateTime;
        var claims = new[]
        {
            new Claim(JwtRegisteredClaimNames.Sub, userId.ToString()),
            new Claim(AuthTypeClaim, "app"),
            new Claim(JwtRegisteredClaimNames.Jti, Guid.NewGuid().ToString()),
        };
        var token = new JwtSecurityToken(
            issuer: _issuer,
            claims: claims,
            notBefore: now,
            expires: now.AddSeconds(AccessTokenSeconds),
            signingCredentials: new SigningCredentials(_signingKey, SecurityAlgorithms.HmacSha256));
        return new JwtSecurityTokenHandler().WriteToken(token);
    }

    public ClaimsPrincipal? ValidateAccessToken(string token)
    {
        var handler = new JwtSecurityTokenHandler { MapInboundClaims = false };
        var parameters = new TokenValidationParameters
        {
            ValidateIssuer = true,
            ValidIssuer = _issuer,
            ValidateAudience = false,
            ValidateLifetime = true,
            RequireExpirationTime = true,
            ClockSkew = TimeSpan.FromSeconds(30),
            IssuerSigningKey = _signingKey,
            NameClaimType = JwtRegisteredClaimNames.Sub,
        };
        try
        {
            var principal = handler.ValidateToken(token, parameters, out _);
            return principal.FindFirst(AuthTypeClaim)?.Value == "app" ? principal : null;
        }
        catch (Exception ex) when (ex is SecurityTokenException or ArgumentException)
        {
            return null;
        }
    }

    public (RefreshToken Entity, string PlainText) BuildRefreshToken(Guid userId, DateTimeOffset now, Guid? id = null)
    {
        var plainText = Base64UrlEncode(RandomNumberGenerator.GetBytes(32));
        var entity = new RefreshToken
        {
            Id = id ?? Guid.NewGuid(),
            UserId = userId,
            TokenHash = Sha256Hex(plainText),
            CreatedAt = now,
            ExpiresAt = now.AddDays(RefreshTokenDays),
        };
        return (entity, plainText);
    }

    public (PersonalAccessToken Entity, string PlainText) BuildPersonalAccessToken(Guid userId, string name, DateTimeOffset now)
    {
        var plainText = PatTokenPrefix + Base64UrlEncode(RandomNumberGenerator.GetBytes(32));
        var entity = new PersonalAccessToken
        {
            Id = Guid.NewGuid(),
            UserId = userId,
            Name = name,
            TokenPrefix = plainText[..Math.Min(16, plainText.Length)],
            TokenHash = Sha256Hex(plainText),
            CreatedAt = now,
        };
        return (entity, plainText);
    }

    /// <summary>校验个人访问令牌；有效时更新 last_used_at，返回所属用户与令牌 ID。</summary>
    public async Task<(Guid UserId, Guid TokenId)?> ValidatePersonalAccessTokenAsync(string token)
    {
        var hash = Sha256Hex(token);
        var now = _time.GetUtcNow();
        var pat = await _db.PersonalAccessTokens.AsNoTracking().FirstOrDefaultAsync(t => t.TokenHash == hash);
        if (pat is null || pat.RevokedAt is not null)
        {
            return null;
        }

        await _db.PersonalAccessTokens.Where(t => t.Id == pat.Id)
            .ExecuteUpdateAsync(s => s.SetProperty(t => t.LastUsedAt, now));
        return (pat.UserId, pat.Id);
    }

    public static string Sha256Hex(string value) =>
        Convert.ToHexString(SHA256.HashData(Encoding.UTF8.GetBytes(value))).ToLowerInvariant();

    private static string Base64UrlEncode(byte[] bytes) =>
        Convert.ToBase64String(bytes).TrimEnd('=').Replace('+', '-').Replace('/', '_');
}