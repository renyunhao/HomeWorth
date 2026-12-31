using System.Security.Cryptography;
using FamilyTrade.Domain;
using FamilyTrade.Domain.Ledger;
using FamilyTrade.Infrastructure.Contracts;
using FamilyTrade.Infrastructure.Entities;
using Microsoft.EntityFrameworkCore;
using Npgsql;

namespace FamilyTrade.Infrastructure.Services;

public sealed record HouseholdMemberInfo(Guid HouseholdId, string Role);

/// <summary>家庭创建、邀请码加入与成员快照；每个账号只能属于一个家庭，成员人数不设上限。</summary>
public sealed class HouseholdService(FamilyTradeDbContext db, TimeProvider time)
{
    private const string InviteCodeAlphabet = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";
    private const string HouseholdMemberUserIndex = "IX_household_members_user_id";

    public async Task<HouseholdMemberInfo> RequireMembershipAsync(Guid userId)
    {
        var member = await db.HouseholdMembers.AsNoTracking().FirstOrDefaultAsync(m => m.UserId == userId)
            ?? throw new DomainException(ErrorCodes.NotInHousehold, "请先创建或加入家庭");
        return new HouseholdMemberInfo(member.HouseholdId, member.Role);
    }

    public async Task<HouseholdResponse> CreateAsync(Guid userId, string? name)
    {
        var trimmed = (name ?? string.Empty).Trim();
        if (trimmed.Length is < 1 or > 50)
        {
            throw DomainException.Validation("家庭名称长度需为 1-50 个字符");
        }

        if (await db.HouseholdMembers.AnyAsync(m => m.UserId == userId))
        {
            throw new DomainException(ErrorCodes.AlreadyInHousehold, "每个账号只能属于一个家庭");
        }

        var now = time.GetUtcNow();
        string inviteCode;
        do
        {
            inviteCode = GenerateInviteCode();
        }
        while (await db.Households.AnyAsync(h => h.InviteCode == inviteCode));

        var household = new Household
        {
            Id = Guid.NewGuid(),
            Name = trimmed,
            InviteCode = inviteCode,
            CreatedAt = now,
        };
        db.Households.Add(household);
        db.HouseholdMembers.Add(new HouseholdMember
        {
            HouseholdId = household.Id,
            UserId = userId,
            Role = "OWNER",
            JoinedAt = now,
        });
        db.Accounts.Add(new Account
        {
            Id = Guid.NewGuid(),
            HouseholdId = household.Id,
            Type = AccountType.Mint,
            Balance = 0,
            Version = 0,
        });
        db.Accounts.Add(new Account
        {
            Id = Guid.NewGuid(),
            HouseholdId = household.Id,
            Type = AccountType.User,
            OwnerUserId = userId,
            Balance = 0,
            Version = 0,
        });

        try
        {
            await db.SaveChangesAsync();
        }
        catch (DbUpdateException ex) when (IsHouseholdMemberDuplicate(ex))
        {
            throw new DomainException(ErrorCodes.AlreadyInHousehold, "每个账号只能属于一个家庭");
        }

        return new HouseholdResponse(
            await Snapshots.BuildHouseholdAsync(db, household.Id),
            await Snapshots.BuildWalletAsync(db, userId, household.Id));
    }

    public async Task<HouseholdResponse> JoinAsync(Guid userId, string? inviteCode)
    {
        var code = (inviteCode ?? string.Empty).Trim().ToUpperInvariant();
        if (code.Length == 0)
        {
            throw DomainException.Validation("邀请码不能为空");
        }

        if (await db.HouseholdMembers.AnyAsync(m => m.UserId == userId))
        {
            throw new DomainException(ErrorCodes.AlreadyInHousehold, "每个账号只能属于一个家庭");
        }

        var household = await db.Households.FirstOrDefaultAsync(h => h.InviteCode == code)
            ?? throw DomainException.NotFound("邀请码无效");

        db.HouseholdMembers.Add(new HouseholdMember
        {
            HouseholdId = household.Id,
            UserId = userId,
            Role = "MEMBER",
            JoinedAt = time.GetUtcNow(),
        });
        db.Accounts.Add(new Account
        {
            Id = Guid.NewGuid(),
            HouseholdId = household.Id,
            Type = AccountType.User,
            OwnerUserId = userId,
            Balance = 0,
            Version = 0,
        });

        try
        {
            await db.SaveChangesAsync();
        }
        catch (DbUpdateException ex) when (IsHouseholdMemberDuplicate(ex))
        {
            throw new DomainException(ErrorCodes.AlreadyInHousehold, "每个账号只能属于一个家庭");
        }

        return new HouseholdResponse(
            await Snapshots.BuildHouseholdAsync(db, household.Id),
            await Snapshots.BuildWalletAsync(db, userId, household.Id));
    }

    public async Task<HouseholdDto> GetMeAsync(Guid userId)
    {
        var member = await RequireMembershipAsync(userId);
        return await Snapshots.BuildHouseholdAsync(db, member.HouseholdId);
    }

    private static string GenerateInviteCode()
    {
        var chars = new char[8];
        for (var i = 0; i < chars.Length; i++)
        {
            chars[i] = InviteCodeAlphabet[RandomNumberGenerator.GetInt32(InviteCodeAlphabet.Length)];
        }

        return new string(chars);
    }

    private static bool IsHouseholdMemberDuplicate(DbUpdateException ex) =>
        ex.InnerException is PostgresException { SqlState: PostgresErrorCodes.UniqueViolation } pg
        && pg.ConstraintName == HouseholdMemberUserIndex;
}