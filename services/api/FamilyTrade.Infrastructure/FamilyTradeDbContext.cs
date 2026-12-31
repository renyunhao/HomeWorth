using System.Text.Json;
using FamilyTrade.Domain.Ledger;
using FamilyTrade.Domain.Orders;
using FamilyTrade.Domain.Rules;
using FamilyTrade.Infrastructure.Entities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Storage.ValueConversion;

namespace FamilyTrade.Infrastructure;

public sealed class FamilyTradeDbContext(DbContextOptions<FamilyTradeDbContext> options) : DbContext(options)
{
    public DbSet<User> Users => Set<User>();
    public DbSet<RefreshToken> RefreshTokens => Set<RefreshToken>();
    public DbSet<PersonalAccessToken> PersonalAccessTokens => Set<PersonalAccessToken>();
    public DbSet<SmsCode> SmsCodes => Set<SmsCode>();
    public DbSet<Household> Households => Set<Household>();
    public DbSet<HouseholdMember> HouseholdMembers => Set<HouseholdMember>();
    public DbSet<TaskTemplate> TaskTemplates => Set<TaskTemplate>();
    public DbSet<PushToken> PushTokens => Set<PushToken>();
    public DbSet<Account> Accounts => Set<Account>();
    public DbSet<LedgerTransaction> LedgerTransactions => Set<LedgerTransaction>();
    public DbSet<LedgerEntry> LedgerEntries => Set<LedgerEntry>();
    public DbSet<TaskOrder> TaskOrders => Set<TaskOrder>();
    public DbSet<PriceOffer> PriceOffers => Set<PriceOffer>();
    public DbSet<OrderEvent> OrderEvents => Set<OrderEvent>();
    public DbSet<DislikeRule> DislikeRules => Set<DislikeRule>();
    public DbSet<RuleOffer> RuleOffers => Set<RuleOffer>();
    public DbSet<RuleViolation> RuleViolations => Set<RuleViolation>();
    public DbSet<Notification> Notifications => Set<Notification>();
    public DbSet<IdempotencyRecord> IdempotencyRecords => Set<IdempotencyRecord>();

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        modelBuilder.Entity<User>(e =>
        {
            e.ToTable("users");
            e.HasKey(x => x.Id);
            e.HasIndex(x => x.Phone).IsUnique();
            e.Property(x => x.Phone).HasMaxLength(20);
            e.Property(x => x.Nickname).HasMaxLength(50);
            e.Property(x => x.AvatarUrl).HasMaxLength(500);
        });

        modelBuilder.Entity<RefreshToken>(e =>
        {
            e.ToTable("refresh_tokens");
            e.HasKey(x => x.Id);
            e.HasIndex(x => x.TokenHash).IsUnique();
            e.HasIndex(x => x.UserId);
            e.Property(x => x.TokenHash).HasMaxLength(64);
            e.HasOne<User>().WithMany().HasForeignKey(x => x.UserId).OnDelete(DeleteBehavior.Cascade);
        });

        modelBuilder.Entity<PersonalAccessToken>(e =>
        {
            e.ToTable("personal_access_tokens");
            e.HasKey(x => x.Id);
            e.HasIndex(x => x.TokenHash).IsUnique();
            e.HasIndex(x => x.UserId);
            e.Property(x => x.Name).HasMaxLength(50);
            e.Property(x => x.TokenPrefix).HasMaxLength(32);
            e.Property(x => x.TokenHash).HasMaxLength(64);
            e.HasOne<User>().WithMany().HasForeignKey(x => x.UserId).OnDelete(DeleteBehavior.Cascade);
        });

        modelBuilder.Entity<SmsCode>(e =>
        {
            e.ToTable("sms_codes");
            e.HasKey(x => x.Id);
            e.HasIndex(x => new { x.Phone, x.CreatedAt });
            e.HasIndex(x => new { x.Ip, x.CreatedAt });
            e.Property(x => x.Phone).HasMaxLength(20);
            e.Property(x => x.Code).HasMaxLength(10);
            e.Property(x => x.Ip).HasMaxLength(64);
        });

        modelBuilder.Entity<Household>(e =>
        {
            e.ToTable("households");
            e.HasKey(x => x.Id);
            e.HasIndex(x => x.InviteCode).IsUnique();
            e.Property(x => x.Name).HasMaxLength(100);
            e.Property(x => x.InviteCode).HasMaxLength(16);
        });

        modelBuilder.Entity<HouseholdMember>(e =>
        {
            e.ToTable("household_members");
            e.HasKey(x => new { x.HouseholdId, x.UserId });
            e.HasIndex(x => x.UserId).IsUnique();
            e.Property(x => x.Role).HasMaxLength(16);
            e.HasOne<Household>().WithMany().HasForeignKey(x => x.HouseholdId).OnDelete(DeleteBehavior.Cascade);
            e.HasOne<User>().WithMany().HasForeignKey(x => x.UserId).OnDelete(DeleteBehavior.Restrict);
        });

        modelBuilder.Entity<TaskTemplate>(e =>
        {
            e.ToTable("task_templates");
            e.HasKey(x => x.Id);
            e.HasIndex(x => new { x.HouseholdId, x.IsActive });
            e.Property(x => x.Category).HasConversion(WireEnum<TemplateCategory>());
            e.Property(x => x.Title).HasMaxLength(100);
            e.Property(x => x.Description).HasMaxLength(1000);
            e.HasOne<Household>().WithMany().HasForeignKey(x => x.HouseholdId).OnDelete(DeleteBehavior.Cascade);
            e.HasOne<User>().WithMany().HasForeignKey(x => x.OwnerId).OnDelete(DeleteBehavior.Restrict);
        });

        modelBuilder.Entity<PushToken>(e =>
        {
            e.ToTable("push_tokens");
            e.HasKey(x => x.Id);
            e.HasIndex(x => new { x.UserId, x.Platform, x.Token }).IsUnique();
            e.Property(x => x.Platform).HasMaxLength(20);
            e.Property(x => x.Token).HasMaxLength(500);
            e.HasOne<User>().WithMany().HasForeignKey(x => x.UserId).OnDelete(DeleteBehavior.Cascade);
        });

        modelBuilder.Entity<Account>(e =>
        {
            e.ToTable("accounts", tb => tb.HasCheckConstraint("ck_accounts_non_negative", "type = 'MINT' OR balance >= 0"));
            e.HasKey(x => x.Id);
            e.HasIndex(x => x.HouseholdId);
            e.HasIndex(x => x.OrderId).IsUnique().HasFilter("type = 'ESCROW'").HasDatabaseName("ux_accounts_order_escrow");
            e.HasIndex(x => x.HouseholdId).IsUnique().HasFilter("type = 'MINT'").HasDatabaseName("ux_accounts_household_mint");
            e.HasIndex(x => new { x.HouseholdId, x.OwnerUserId }).IsUnique().HasFilter("type = 'USER'").HasDatabaseName("ux_accounts_household_user");
            e.Property(x => x.Type).HasConversion(WireEnum<AccountType>());
            e.HasOne<Household>().WithMany().HasForeignKey(x => x.HouseholdId).OnDelete(DeleteBehavior.Restrict);
        });

        modelBuilder.Entity<LedgerTransaction>(e =>
        {
            e.ToTable("ledger_transactions");
            e.HasKey(x => x.Id);
            e.HasIndex(x => x.HouseholdId);
            e.HasIndex(x => new { x.RefType, x.RefId });
            e.Property(x => x.Type).HasConversion(WireEnum<LedgerTransactionType>());
            e.Property(x => x.RefType).HasMaxLength(32);
            e.Property(x => x.IdempotencyKey).HasMaxLength(200);
            e.HasOne<Household>().WithMany().HasForeignKey(x => x.HouseholdId).OnDelete(DeleteBehavior.Restrict);
        });

        modelBuilder.Entity<LedgerEntry>(e =>
        {
            e.ToTable("ledger_entries");
            e.HasKey(x => x.Id);
            e.HasIndex(x => x.TxnId);
            e.HasIndex(x => x.AccountId);
            e.HasOne<LedgerTransaction>().WithMany().HasForeignKey(x => x.TxnId).OnDelete(DeleteBehavior.Restrict);
            e.HasOne<Account>().WithMany().HasForeignKey(x => x.AccountId).OnDelete(DeleteBehavior.Restrict);
        });

        modelBuilder.Entity<TaskOrder>(e =>
        {
            e.ToTable("task_orders");
            e.HasKey(x => x.Id);
            e.HasIndex(x => new { x.HouseholdId, x.Status });
            e.HasIndex(x => x.HouseholdId);
            e.Property(x => x.Type).HasConversion(WireEnum<OrderType>());
            e.Property(x => x.Status).HasConversion(WireEnum<OrderStatus>());
            e.Property(x => x.Title).HasMaxLength(100);
            e.Property(x => x.Description).HasMaxLength(1000);
            e.HasOne<Household>().WithMany().HasForeignKey(x => x.HouseholdId).OnDelete(DeleteBehavior.Cascade);
            e.HasOne<User>().WithMany().HasForeignKey(x => x.CreatorId).OnDelete(DeleteBehavior.Restrict);
            e.HasOne<User>().WithMany().HasForeignKey(x => x.DoerId).OnDelete(DeleteBehavior.Restrict);
            e.HasOne<User>().WithMany().HasForeignKey(x => x.CounterpartyId).OnDelete(DeleteBehavior.Restrict);
            e.HasOne<TaskTemplate>().WithMany().HasForeignKey(x => x.TemplateId).OnDelete(DeleteBehavior.Restrict);
        });

        modelBuilder.Entity<PriceOffer>(e =>
        {
            e.ToTable("price_offers");
            e.HasKey(x => x.Id);
            e.HasIndex(x => x.OrderId).IsUnique().HasFilter("status = 'PENDING'").HasDatabaseName("ux_price_offers_order_pending");
            e.Property(x => x.Status).HasConversion(WireEnum<OfferStatus>());
            e.Property(x => x.Reason).HasMaxLength(500);
            e.HasOne<TaskOrder>().WithMany().HasForeignKey(x => x.OrderId).OnDelete(DeleteBehavior.Cascade);
            e.HasOne<User>().WithMany().HasForeignKey(x => x.ProposerId).OnDelete(DeleteBehavior.Restrict);
        });

        modelBuilder.Entity<OrderEvent>(e =>
        {
            e.ToTable("order_events");
            e.HasKey(x => x.Id);
            e.HasIndex(x => x.OrderId);
            e.Property(x => x.EventType).HasMaxLength(50);
            e.Property(x => x.Payload).HasColumnType("jsonb");
            e.HasOne<TaskOrder>().WithMany().HasForeignKey(x => x.OrderId).OnDelete(DeleteBehavior.Cascade);
            e.HasOne<User>().WithMany().HasForeignKey(x => x.ActorId).OnDelete(DeleteBehavior.Restrict);
        });

        modelBuilder.Entity<DislikeRule>(e =>
        {
            e.ToTable("dislike_rules");
            e.HasKey(x => x.Id);
            e.HasIndex(x => new { x.HouseholdId, x.IsActive });
            e.HasIndex(x => x.AuthorId);
            e.HasIndex(x => x.TargetId);
            e.Property(x => x.Title).HasMaxLength(100);
            e.Property(x => x.Description).HasMaxLength(1000);
            e.HasOne<Household>().WithMany().HasForeignKey(x => x.HouseholdId).OnDelete(DeleteBehavior.Cascade);
            e.HasOne<User>().WithMany().HasForeignKey(x => x.AuthorId).OnDelete(DeleteBehavior.Restrict);
            e.HasOne<User>().WithMany().HasForeignKey(x => x.TargetId).OnDelete(DeleteBehavior.Restrict);
        });

        modelBuilder.Entity<RuleOffer>(e =>
        {
            e.ToTable("rule_offers");
            e.HasKey(x => x.Id);
            e.HasIndex(x => x.RuleId);
            e.HasIndex(x => x.RuleId).IsUnique().HasFilter("status = 'PENDING'").HasDatabaseName("ux_rule_offers_rule_pending");
            e.Property(x => x.Status).HasConversion(WireEnum<OfferStatus>());
            e.Property(x => x.Reason).HasMaxLength(500);
            e.HasOne<DislikeRule>().WithMany().HasForeignKey(x => x.RuleId).OnDelete(DeleteBehavior.Cascade);
            e.HasOne<User>().WithMany().HasForeignKey(x => x.ProposerId).OnDelete(DeleteBehavior.Restrict);
        });

        modelBuilder.Entity<RuleViolation>(e =>
        {
            e.ToTable("rule_violations");
            e.HasKey(x => x.Id);
            e.HasIndex(x => x.RuleId);
            e.HasIndex(x => x.HouseholdId);
            e.HasIndex(x => x.RuleId).IsUnique().HasFilter("status = 'PENDING'").HasDatabaseName("ux_rule_violations_rule_pending");
            e.HasIndex(x => new { x.RuleId, x.SequenceNo }).IsUnique();
            e.Property(x => x.Status).HasConversion(WireEnum<RuleViolationStatus>());
            e.HasOne<DislikeRule>().WithMany().HasForeignKey(x => x.RuleId).OnDelete(DeleteBehavior.Cascade);
        });

        modelBuilder.Entity<Notification>(e =>
        {
            e.ToTable("notifications");
            e.HasKey(x => x.Id);
            e.HasIndex(x => new { x.UserId, x.CreatedAt });
            e.Property(x => x.Type).HasMaxLength(50);
            e.Property(x => x.Title).HasMaxLength(100);
            e.Property(x => x.Body).HasMaxLength(500);
            e.Property(x => x.Payload).HasColumnType("jsonb");
            e.HasOne<User>().WithMany().HasForeignKey(x => x.UserId).OnDelete(DeleteBehavior.Cascade);
        });

        modelBuilder.Entity<IdempotencyRecord>(e =>
        {
            e.ToTable("idempotency_records");
            e.HasKey(x => x.Id);
            e.HasIndex(x => new { x.UserId, x.Key }).IsUnique();
            e.Property(x => x.Key).HasMaxLength(200);
            e.Property(x => x.Endpoint).HasMaxLength(200);
        });

        // 统一把属性名转换为 snake_case 列名，迁移与附录 SQL 使用同一套命名。
        foreach (var entityType in modelBuilder.Model.GetEntityTypes())
        {
            foreach (var property in entityType.GetProperties())
            {
                property.SetColumnName(ToSnakeCase(property.Name));
            }
        }
    }

    private static ValueConverter<TEnum, string> WireEnum<TEnum>() where TEnum : struct, Enum =>
        new(
            v => JsonNamingPolicy.SnakeCaseUpper.ConvertName(v.ToString()),
            v => (TEnum)Enum.Parse(typeof(TEnum), v.Replace("_", string.Empty), true));

    private static string ToSnakeCase(string name)
    {
        var builder = new System.Text.StringBuilder(name.Length + 8);
        for (var i = 0; i < name.Length; i++)
        {
            var c = name[i];
            if (char.IsUpper(c) && i > 0)
            {
                builder.Append('_');
            }

            builder.Append(char.ToLowerInvariant(c));
        }

        return builder.ToString();
    }
}