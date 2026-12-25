using System.Net;
using System.Text;
using System.Text.Json.Nodes;
using DevPath.Application.Abstractions.Ai;
using DevPath.Application.Ai;
using DevPath.Application.Common.Exceptions;
using DevPath.Infrastructure.Ai;
using Microsoft.Extensions.Logging.Abstractions;
using Microsoft.Extensions.Options;

namespace DevPath.UnitTests;

/// <summary>Đọc câu trả lời gửi từng đoạn của Claude và Gemini, không gọi ra ngoài.</summary>
public class AiClientTests
{
    private sealed class Handler(HttpStatusCode status, string body) : HttpMessageHandler
    {
        public string Url = "";
        public JsonNode Sent = null!;
        protected override async Task<HttpResponseMessage> SendAsync(HttpRequestMessage request, CancellationToken ct)
        {
            Url = request.RequestUri!.ToString();
            Sent = JsonNode.Parse(await request.Content!.ReadAsStringAsync(ct))!;
            return new HttpResponseMessage(status) { Content = new StringContent(body, Encoding.UTF8) };
        }
    }

    private static readonly AiTurn[] Turns = [new(true, "hỏi"), new(false, "đáp"), new(true, "hỏi tiếp")];

    private static AnthropicClient Claude(Handler h) => new(new HttpClient(h), Options.Create(new AnthropicOptions { ApiKey = "k" }), NullLogger<AnthropicClient>.Instance);
    private static GeminiClient Gemini(Handler h) => new(new HttpClient(h), Options.Create(new GeminiOptions { ApiKey = "k" }), NullLogger<GeminiClient>.Instance);

    private static async Task<List<string>> All(IAsyncEnumerable<string> chunks)
    {
        var list = new List<string>();
        await foreach (var c in chunks) list.Add(c);
        return list;
    }

    private static string Sse(params string[] events) => string.Concat(events.Select(e => $"event: x\ndata: {e}\n\n"));

    [Fact]
    public async Task Claude_chi_lay_phan_chu_bo_phan_suy_nghi_va_ping()
    {
        var h = new Handler(HttpStatusCode.OK, Sse(
            """{"type":"message_start","message":{"id":"m"}}""",
            """{"type":"content_block_start","index":0,"content_block":{"type":"thinking","thinking":""}}""",
            """{"type":"content_block_delta","index":0,"delta":{"type":"signature_delta","signature":"abc"}}""",
            """{"type":"ping"}""",
            """{"type":"content_block_delta","index":1,"delta":{"type":"text_delta","text":"Xin "}}""",
            """{"type":"content_block_delta","index":1,"delta":{"type":"text_delta","text":"chào"}}""",
            """{"type":"message_delta","delta":{"stop_reason":"end_turn"},"usage":{"output_tokens":3}}""",
            """{"type":"message_stop"}"""));
        Assert.Equal(["Xin ", "chào"], await All(Claude(h).StreamAsync("s", Turns, 800, default)));
        Assert.True((bool)h.Sent["stream"]!);
        Assert.Equal(["user", "assistant", "user"], h.Sent["messages"]!.AsArray().Select(m => (string)m!["role"]!));
        Assert.True((int)h.Sent["max_tokens"]! > 800);   // chừa chỗ cho phần suy nghĩ
    }

    [Theory]
    [InlineData("""{"type":"error","error":{"type":"overloaded_error","message":"Overloaded"}}""")]
    [InlineData("""{"type":"message_delta","delta":{"stop_reason":"refusal"}}""")]
    public async Task Claude_loi_giua_chung_thi_nem_loi(string last)
    {
        var h = new Handler(HttpStatusCode.OK, Sse("""{"type":"content_block_delta","index":0,"delta":{"type":"text_delta","text":"Xin"}}""", last));
        await Assert.ThrowsAsync<UpstreamException>(() => All(Claude(h).StreamAsync("s", Turns, 800, default)));
    }

    [Fact]
    public async Task Claude_tra_loi_mot_lan_bo_khoi_suy_nghi()
    {
        var h = new Handler(HttpStatusCode.OK, """{"content":[{"type":"thinking","thinking":"","signature":"a"},{"type":"text","text":" ok "}],"stop_reason":"end_turn"}""");
        Assert.Equal("ok", await Claude(h).CompleteAsync("s", "u", 300, default));
        await Assert.ThrowsAsync<UpstreamException>(() => Claude(new Handler(HttpStatusCode.OK, """{"content":[],"stop_reason":"refusal"}""")).CompleteAsync("s", "u", 300, default));
        await Assert.ThrowsAsync<UpstreamException>(() => Claude(new Handler((HttpStatusCode)529, "{}")).CompleteAsync("s", "u", 300, default));
        await Assert.ThrowsAsync<UpstreamException>(() => All(Claude(new Handler(HttpStatusCode.BadRequest, "{}")).StreamAsync("s", Turns, 300, default)));
    }

    [Fact]
    public async Task Gemini_gui_tung_doan_bo_phan_suy_nghi_va_goi_cuoi_khong_co_chu()
    {
        var h = new Handler(HttpStatusCode.OK, Sse(
            """{"candidates":[{"content":{"role":"model","parts":[{"text":"nghĩ","thought":true}]}}]}""",
            """{"candidates":[{"content":{"role":"model","parts":[{"text":"Xin "},{"text":"chào"}]}}]}""",
            """{"candidates":[{"finishReason":"STOP"}],"usageMetadata":{}}""",
            """{"usageMetadata":{}}"""));
        Assert.Equal(["Xin chào"], await All(Gemini(h).StreamAsync("s", Turns, 800, default)));
        Assert.EndsWith(":streamGenerateContent?alt=sse", h.Url);
        Assert.Equal(["user", "model", "user"], h.Sent["contents"]!.AsArray().Select(m => (string)m!["role"]!));

        var one = new Handler(HttpStatusCode.OK, """{"candidates":[{"content":{"parts":[{"text":"ok"}]}}]}""");
        Assert.Equal("ok", await Gemini(one).CompleteAsync("s", "u", 300, default));
        await Assert.ThrowsAsync<UpstreamException>(() => Gemini(new Handler(HttpStatusCode.OK, """{"candidates":[]}""")).CompleteAsync("s", "u", 300, default));
    }

    [Fact]
    public async Task Doc_su_kien_nhieu_dong_du_lieu_va_thieu_dong_trong_cuoi()
    {
        await using var stream = new MemoryStream(Encoding.UTF8.GetBytes(": chú thích\ndata: a\ndata:b\r\n\r\n\nid: 1\n\ndata: c"));
        Assert.Equal(["a\nb", "c"], await All(ServerSentEvents.ReadAsync(stream, default)));
    }
}
