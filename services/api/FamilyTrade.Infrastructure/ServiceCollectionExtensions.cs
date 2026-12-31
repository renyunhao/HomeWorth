using FamilyTrade.Infrastructure.Services;
using Microsoft.Extensions.DependencyInjection;

namespace FamilyTrade.Infrastructure;

public static class ServiceCollectionExtensions
{
    public static IServiceCollection AddFamilyTradeServices(this IServiceCollection services)
    {
        services.AddSingleton(TimeProvider.System);
        services.AddScoped<PushDispatchQueue>();
        services.AddSingleton<IPushSender, LoggingPushSender>();
        services.AddScoped<TokenService>();
        services.AddScoped<AuthService>();
        services.AddScoped<HouseholdService>();
        services.AddScoped<TemplateService>();
        services.AddScoped<NotificationService>();
        services.AddScoped<OrderService>();
        services.AddScoped<DislikeRuleService>();
        services.AddScoped<WalletService>();
        services.AddScoped<PatService>();
        services.AddScoped<SyncService>();
        services.AddScoped<ReconciliationService>();
        services.AddScoped<IdempotentExecutor>();
        services.AddHostedService<DailyMaintenanceService>();
        return services;
    }
}