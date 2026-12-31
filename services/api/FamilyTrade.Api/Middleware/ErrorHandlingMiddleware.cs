using System.Text.Json;
using FamilyTrade.Domain;
using FamilyTrade.Infrastructure.Contracts;

namespace FamilyTrade.Api.Middleware;

/// <summary>统一错误响应：领域错误按错误码映射 HTTP 状态，未知异常只返回 500 不泄漏内部细节。</summary>
public sealed class ErrorHandlingMiddleware(RequestDelegate next, ILogger<ErrorHandlingMiddleware> logger)
{
    public async Task InvokeAsync(HttpContext context)
    {
        try
        {
            await next(context);
        }
        catch (DomainException ex)
        {
            context.Response.StatusCode = StatusFor(ex.Code);
            await WriteAsync(context, ex.Code, ex.Message, ex.Details);
        }
        catch (BadHttpRequestException)
        {
            context.Response.StatusCode = StatusCodes.Status400BadRequest;
            await WriteAsync(context, ErrorCodes.ValidationError, "请求参数格式错误", null);
        }
        catch (OperationCanceledException) when (context.RequestAborted.IsCancellationRequested)
        {
            // 客户端主动断开连接，不需要写响应。
        }
        catch (Exception ex)
        {
            logger.LogError(ex, "未处理异常：{Method} {Path}", context.Request.Method, context.Request.Path);
            if (!context.Response.HasStarted)
            {
                context.Response.StatusCode = StatusCodes.Status500InternalServerError;
                await WriteAsync(context, ErrorCodes.InternalError, "服务器内部错误", null);
            }
        }
    }

    private static int StatusFor(string code) => code switch
    {
        ErrorCodes.ValidationError or ErrorCodes.InvalidVerificationCode => StatusCodes.Status400BadRequest,
        ErrorCodes.Unauthorized => StatusCodes.Status401Unauthorized,
        ErrorCodes.ForbiddenActor => StatusCodes.Status403Forbidden,
        ErrorCodes.NotFound => StatusCodes.Status404NotFound,
        ErrorCodes.InvalidState or ErrorCodes.VersionConflict or ErrorCodes.OfferPendingExists
            or ErrorCodes.AlreadyInHousehold or ErrorCodes.NotInHousehold => StatusCodes.Status409Conflict,
        ErrorCodes.InsufficientBalance => StatusCodes.Status422UnprocessableEntity,
        ErrorCodes.SmsRateLimited => StatusCodes.Status429TooManyRequests,
        _ => StatusCodes.Status500InternalServerError,
    };

    private static async Task WriteAsync(HttpContext context, string code, string message, object? details)
    {
        if (context.Response.HasStarted)
        {
            return;
        }

        context.Response.ContentType = "application/json; charset=utf-8";
        var payload = new ErrorResponse(new ErrorDetail(code, message, details));
        await context.Response.WriteAsync(JsonSerializer.Serialize(payload, ApiJson.Options));
    }
}