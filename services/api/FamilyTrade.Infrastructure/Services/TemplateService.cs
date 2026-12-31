using FamilyTrade.Domain;
using FamilyTrade.Domain.Orders;
using FamilyTrade.Infrastructure.Contracts;
using FamilyTrade.Infrastructure.Entities;
using Microsoft.EntityFrameworkCore;

namespace FamilyTrade.Infrastructure.Services;

/// <summary>家庭事务清单模板：仅创建人可修改或停用，停用采用软删除保留历史引用。</summary>
public sealed class TemplateService(FamilyTradeDbContext db, HouseholdService households, TimeProvider time)
{
    public async Task<TemplateListResponse> ListAsync(Guid userId, TemplateCategory? category, Guid? ownerId, bool includeInactive)
    {
        var member = await households.RequireMembershipAsync(userId);
        var query = db.TaskTemplates.AsNoTracking().Where(t => t.HouseholdId == member.HouseholdId);
        if (!includeInactive)
        {
            query = query.Where(t => t.IsActive);
        }

        if (category is not null)
        {
            query = query.Where(t => t.Category == category);
        }

        if (ownerId is not null)
        {
            query = query.Where(t => t.OwnerId == ownerId);
        }

        var templates = await query.OrderBy(t => t.CreatedAt).ToListAsync();
        return new TemplateListResponse(templates.Select(Snapshots.ToTemplateDto).ToList());
    }

    public async Task<TemplateResponse> CreateAsync(Guid userId, CreateTemplateRequest input)
    {
        var member = await households.RequireMembershipAsync(userId);
        if (input.Category is null || !Enum.IsDefined(input.Category.Value))
        {
            throw DomainException.Validation("事务清单分类不合法");
        }

        var title = NormalizeTitle(input.Title);
        var description = NormalizeDescription(input.Description);
        var price = ValidatePrice(input.DefaultPrice);
        var now = time.GetUtcNow();
        var template = new TaskTemplate
        {
            Id = Guid.NewGuid(),
            HouseholdId = member.HouseholdId,
            OwnerId = userId,
            Category = input.Category.Value,
            Title = title,
            Description = description,
            DefaultPrice = price,
            IsActive = true,
            CreatedAt = now,
            UpdatedAt = now,
        };
        db.TaskTemplates.Add(template);
        await db.SaveChangesAsync();
        return new TemplateResponse(Snapshots.ToTemplateDto(template));
    }

    public async Task<TemplateResponse> UpdateAsync(Guid userId, Guid templateId, UpdateTemplateRequest input)
    {
        var template = await LoadOwnedAsync(userId, templateId);
        if (!template.IsActive)
        {
            throw DomainException.InvalidState("事务清单项已停用，不能修改");
        }

        if (input.Title is not null)
        {
            template.Title = NormalizeTitle(input.Title);
        }

        if (input.Description is not null)
        {
            template.Description = NormalizeDescription(input.Description);
        }

        if (input.DefaultPrice is not null)
        {
            template.DefaultPrice = ValidatePrice(input.DefaultPrice);
        }

        if (input.Category is not null)
        {
            if (!Enum.IsDefined(input.Category.Value))
            {
                throw DomainException.Validation("事务清单分类不合法");
            }

            template.Category = input.Category.Value;
        }

        template.UpdatedAt = time.GetUtcNow();
        await db.SaveChangesAsync();
        return new TemplateResponse(Snapshots.ToTemplateDto(template));
    }

    public async Task<TemplateResponse> DeactivateAsync(Guid userId, Guid templateId)
    {
        var template = await LoadOwnedAsync(userId, templateId);
        if (!template.IsActive)
        {
            return new TemplateResponse(Snapshots.ToTemplateDto(template));
        }

        template.IsActive = false;
        template.UpdatedAt = time.GetUtcNow();
        await db.SaveChangesAsync();
        return new TemplateResponse(Snapshots.ToTemplateDto(template));
    }

    private async Task<TaskTemplate> LoadOwnedAsync(Guid userId, Guid templateId)
    {
        var member = await households.RequireMembershipAsync(userId);
        var template = await db.TaskTemplates.FirstOrDefaultAsync(t => t.Id == templateId && t.HouseholdId == member.HouseholdId)
            ?? throw DomainException.NotFound("事务清单项不存在");
        if (template.OwnerId != userId)
        {
            throw DomainException.ForbiddenActor("只有创建人可以修改或停用事务清单项");
        }

        return template;
    }

    private static string NormalizeTitle(string? title)
    {
        var value = (title ?? string.Empty).Trim();
        if (value.Length is < 1 or > 100)
        {
            throw DomainException.Validation("标题长度需为 1-100 个字符");
        }

        return value;
    }

    private static string NormalizeDescription(string? description)
    {
        var value = (description ?? string.Empty).Trim();
        if (value.Length > 1000)
        {
            throw DomainException.Validation("描述不能超过 1000 个字符");
        }

        return value;
    }

    private static long ValidatePrice(long? price)
    {
        if (price is null or <= 0)
        {
            throw DomainException.Validation("币值必须为正整数");
        }

        return price.Value;
    }
}