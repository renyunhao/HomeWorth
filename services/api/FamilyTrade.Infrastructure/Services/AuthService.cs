using System.Text.RegularExpressions;
using FamilyTrade.Domain;
using FamilyTrade.Infrastructure.Contracts;
using FamilyTrade.Infrastructure.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;

namespace FamilyTrade.Infrastructure.Services;

/// <summary>手机号验证码登录、刷新令牌轮换与退出登录。</summary>
public sealed partial class AuthService(FamilyTradeDbContext db, TokenService tokens, IConfiguration configuration, TimeProvider time)
{
    private const int SmsCodeExpireSeconds = 300;
    private const int SmsResendIntervalSeconds = 60;

    private int SmsIpHourlyLimit =>
        int.TryParse(configuration["Auth:SmsIpHourlyLimit"], out var limit) && limit > 0 ? limit : 20;

    public async Task<SmsSendResponse> SendSmsAsync(string? phone, string ip)
    {
        var normalized = NormalizePhone(phone);
        var now = time.GetUtcNow();

        var phoneLimited = await db.SmsCodes.AnyAsync(c =>
            c.Phone == normalized && c.CreatedAt > now.AddSeconds(-SmsResendIntervalSeconds));
        if (phoneLimited)
        {
            throw new DomainException(ErrorCodes.SmsRateLimited, "验证码发送过于频繁，请稍后再试");
        }

        var ipCount = await db.SmsCodes.CountAsync(c => c.Ip == ip && c.CreatedAt > now.AddHours(-1));
        if (ipCount >= SmsIpHourlyLimit)
        {
            throw new DomainException(ErrorCodes.SmsRateLimited, "当前网络请求过于频繁，请稍后再试");
        }

        var devCode = configuration["Auth:DevFixedCode"];
        if (string.IsNullOrWhiteSpace(devCode))
        {
            throw new InvalidOperationException("短信服务商未接入：请接入短信服务，或在开发环境配置 Auth:DevFixedCode");
        }

        db.SmsCodes.Add(new SmsCode
        {
            Id = Guid.NewGuid(),
            Phone = normalized,
            Code = devCode,
            Ip = ip,
            CreatedAt = now,
            ExpiresAt = now.AddSeconds(SmsCodeExpireSeconds),
        });
        await db.SaveChangesAsync();
        return new SmsSendResponse(SmsCodeExpireSeconds, SmsResendIntervalSeconds);
    }

    public async Task<AuthResponse> LoginAsync(string? phone, string? code)
    {
        var normalized = NormalizePhone(phone);
        if (string.IsNullOrWhiteSpace(code))
        {
            throw DomainException.Validation("验证码不能为空");
        }

        var now = time.GetUtcNow();
        var sms = await db.SmsCodes
            .Where(c => c.Phone == normalized && c.ConsumedAt == null)
            .OrderByDescending(c => c.CreatedAt)
            .FirstOrDefaultAsync();
        if (sms is null || sms.ExpiresAt <= now || sms.Code != code.Trim())
        {
            throw new DomainException(ErrorCodes.InvalidVerificationCode, "验证码无效或已过期");
        }

        // 条件更新保证同一验证码只能被消费一次。
        var consumed = await db.SmsCodes
            .Where(c => c.Id == sms.Id && c.ConsumedAt == null)
            .ExecuteUpdateAsync(s => s.SetProperty(c => c.ConsumedAt, now));
        if (consumed == 0)
        {
            throw new DomainException(ErrorCodes.InvalidVerificationCode, "验证码无效或已过期");
        }

        var user = await db.Users.FirstOrDefaultAsync(u => u.Phone == normalized);
        if (user is null)
        {
            user = new User
            {
                Id = Guid.NewGuid(),
                Phone = normalized,
                Nickname = "用户" + normalized[^4..],
                CreatedAt = now,
            };
            db.Users.Add(user);
        }

        var (refreshEntity, refreshPlain) = tokens.BuildRefreshToken(user.Id, now);
        db.RefreshTokens.Add(refreshEntity);
        await db.SaveChangesAsync();

        return new AuthResponse(tokens.CreateAccessToken(user.Id), refreshPlain, tokens.AccessTokenSeconds, DtoMapper.ToUserDto(user));
    }

    public async Task<AuthResponse> RefreshAsync(string? refreshToken)
    {
        if (string.IsNullOrWhiteSpace(refreshToken))
        {
            throw new DomainException(ErrorCodes.Unauthorized, "登录状态已失效，请重新登录");
        }

        var now = time.GetUtcNow();
        var hash = TokenService.Sha256Hex(refreshToken.Trim());
        var existing = await db.RefreshTokens.AsNoTracking().FirstOrDefaultAsync(t => t.TokenHash == hash);
        if (existing is null || existing.RevokedAt is not null || existing.ExpiresAt <= now)
        {
            throw new DomainException(ErrorCodes.Unauthorized, "登录状态已失效，请重新登录");
        }

        var newTokenId = Guid.NewGuid();
        var affected = await db.RefreshTokens
            .Where(t => t.Id == existing.Id && t.RevokedAt == null)
            .ExecuteUpdateAsync(s => s
                .SetProperty(t => t.RevokedAt, now)
                .SetProperty(t => t.ReplacedByTokenId, newTokenId));
        if (affected == 0)
        {
            throw new DomainException(ErrorCodes.Unauthorized, "登录状态已失效，请重新登录");
        }

        var (newEntity, newPlain) = tokens.BuildRefreshToken(existing.UserId, now, newTokenId);
        db.RefreshTokens.Add(newEntity);
        await db.SaveChangesAsync();

        var user = await db.Users.FirstAsync(u => u.Id == existing.UserId);
        return new AuthResponse(tokens.CreateAccessToken(user.Id), newPlain, tokens.AccessTokenSeconds, DtoMapper.ToUserDto(user));
    }

    public async Task LogoutAsync(string? refreshToken)
    {
        if (string.IsNullOrWhiteSpace(refreshToken))
        {
            return;
        }

        var now = time.GetUtcNow();
        var hash = TokenService.Sha256Hex(refreshToken.Trim());
        await db.RefreshTokens
            .Where(t => t.TokenHash == hash && t.RevokedAt == null)
            .ExecuteUpdateAsync(s => s.SetProperty(t => t.RevokedAt, now));
    }

    private static string NormalizePhone(string? phone)
    {
        var value = phone?.Trim() ?? string.Empty;
        if (!PhoneRegex().IsMatch(value))
        {
            throw DomainException.Validation("手机号格式不正确");
        }

        return value;
    }

    [GeneratedRegex("^1[3-9]\\d{9}$")]
    private static partial Regex PhoneRegex();
}