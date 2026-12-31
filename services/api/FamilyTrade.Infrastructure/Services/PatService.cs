using FamilyTrade.Domain;
using FamilyTrade.Infrastructure.Contracts;
using FamilyTrade.Infrastructure.Entities;
using Microsoft.EntityFrameworkCore;

namespace FamilyTrade.Infrastructure.Services;

/// <summary>个人访问令牌：明文只在创建时返回一次，库中仅保存 SHA-256 与展示用前缀。</summary>
public sealed class PatService(FamilyTradeDbContext db, TokenService tokens, TimeProvider time)
{
    public async Task<PatCreateResponse> CreateAsync(Guid userId, string? rawName)
    {
        var name = (rawName ?? string.Empty).Trim();
        if (name.Length is < 1 or > 50)
        {
            throw DomainException.Validation("令牌名称长度需为 1-50 个字符");
        }

        var now = time.GetUtcNow();
        var (entity, plainText) = tokens.BuildPersonalAccessToken(userId, name, now);
        db.PersonalAccessTokens.Add(entity);
        await db.SaveChangesAsync();
        return new PatCreateResponse(plainText, ToDto(entity));
    }

    public async Task<PatListResponse> ListAsync(Guid userId)
    {
        var items = await db.PersonalAccessTokens.AsNoTracking()
            .Where(t => t.UserId == userId)
            .OrderByDescending(t => t.CreatedAt)
            .ToListAsync();
        return new PatListResponse(items.Select(ToDto).ToList());
    }

    public async Task<PatDto> RevokeAsync(Guid userId, Guid patId)
    {
        var pat = await db.PersonalAccessTokens.FirstOrDefaultAsync(t => t.Id == patId && t.UserId == userId)
            ?? throw DomainException.NotFound("个人访问令牌不存在");
        if (pat.RevokedAt is null)
        {
            pat.RevokedAt = time.GetUtcNow();
            await db.SaveChangesAsync();
        }

        return ToDto(pat);
    }

    private static PatDto ToDto(PersonalAccessToken pat) => new(
        pat.Id,
        pat.Name,
        pat.TokenPrefix,
        pat.CreatedAt,
        pat.LastUsedAt,
        pat.RevokedAt,
        pat.RevokedAt is null);
}