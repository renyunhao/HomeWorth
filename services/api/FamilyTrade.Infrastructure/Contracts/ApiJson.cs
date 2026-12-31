using System.Text.Json;
using System.Text.Json.Serialization;
using FamilyTrade.Domain;

namespace FamilyTrade.Infrastructure.Contracts;

/// <summary>API 与幂等响应缓存共用的 JSON 序列化配置，保证枚举与字段命名一致。</summary>
public static class ApiJson
{
    public static readonly JsonSerializerOptions Options = Create();

    private static JsonSerializerOptions Create()
    {
        var options = new JsonSerializerOptions(JsonSerializerDefaults.Web);
        options.Converters.Add(new JsonStringEnumConverter(JsonNamingPolicy.SnakeCaseUpper));
        return options;
    }

    public static string ToWire<TEnum>(TEnum value) where TEnum : struct, Enum =>
        JsonNamingPolicy.SnakeCaseUpper.ConvertName(value.ToString());

    /// <summary>解析查询字符串中的枚举线格式（如 DISLIKE_BOUNTY），非法值直接报参数错误。</summary>
    public static TEnum? ParseEnumOrNull<TEnum>(string? raw) where TEnum : struct, Enum
    {
        if (string.IsNullOrWhiteSpace(raw))
        {
            return null;
        }

        var normalized = raw.Trim().Replace("_", string.Empty);
        if (!Enum.TryParse<TEnum>(normalized, ignoreCase: true, out var value) || !Enum.IsDefined(value))
        {
            throw DomainException.Validation($"参数取值不合法：{raw}");
        }

        return value;
    }

    public static JsonElement ParsePayload(string json)
    {
        using var doc = JsonDocument.Parse(json);
        return doc.RootElement.Clone();
    }
}