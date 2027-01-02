using DevPath.Application.Abstractions.Ai;
using DevPath.Application.Abstractions.Content;
using DevPath.Application.Abstractions.Email;
using DevPath.Application.Abstractions.Persistence;
using DevPath.Infrastructure.Ai;
using DevPath.Infrastructure.Content;
using DevPath.Infrastructure.Email;
using DevPath.Infrastructure.Persistence;
using DevPath.Infrastructure.Persistence.Repositories;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using Npgsql;

namespace DevPath.Infrastructure;

public static class DependencyInjection
{
    /// <summary>Đăng ký phần nối ra ngoài: PostgreSQL, nội dung bài học, API của Claude và Gemini.</summary>
    public static IServiceCollection AddInfrastructure(this IServiceCollection services, IConfiguration configuration, string contentRootPath)
    {
        // Dữ liệu
        services.AddSingleton(NpgsqlDataSource.Create(configuration.GetConnectionString("Default")!));
        services.AddSingleton<DatabaseInitializer>();
        services.AddSingleton<IContentRepository, ContentRepository>();
        services.AddScoped<ILearningDataRepository, LearningDataRepository>();
        services.AddSingleton<ITopicCatalog, TopicCatalog>();
        services.AddSingleton(new ContentFolder(Path.GetFullPath(configuration["ContentDir"] ?? "../../../content", contentRootPath)));
        services.AddSingleton<ContentSeeder>();
        services.AddSingleton<IQuestionIdRepository, QuestionIdRepository>();
        services.AddScoped<IProgressRepository, ProgressRepository>();
        services.AddScoped<IQuizAttemptRepository, QuizAttemptRepository>();
        services.AddScoped<IUserDataRepository, UserDataRepository>();
        services.AddScoped<IUserRepository, UserRepository>();
        services.AddScoped<IAccountRepository, AccountRepository>();
        services.AddScoped<IScoreRepository, ScoreRepository>();
        services.AddScoped<IReviewCardRepository, ReviewCardRepository>();
        services.AddScoped<ICommentRepository, CommentRepository>();
        services.AddScoped<ISocialRepository, SocialRepository>();
        services.AddScoped<IMessageRepository, MessageRepository>();
        services.AddScoped<ICardRepository, CardRepository>();
        services.AddScoped<IHighlightRepository, HighlightRepository>();
        services.AddScoped<IMockRepository, MockRepository>();
        services.AddScoped<IVocabRepository, VocabRepository>();
        services.AddScoped<IEnglishLogRepository, EnglishLogRepository>();
        services.AddScoped<IEnglishTestRepository, EnglishTestRepository>();
        services.AddScoped<IToeicRepository, ToeicRepository>();
        services.AddScoped<IIeltsRepository, IeltsRepository>();
        services.AddScoped<IEnglishMistakeRepository, EnglishMistakeRepository>();
        services.AddSingleton<IEnglishCatalog, EnglishCatalog>();

        // Email: một đối tượng vừa nhận thư vừa gửi ở nền
        services.AddSingleton<SmtpOutbox>();
        services.AddSingleton<IEmailOutbox>(sp => sp.GetRequiredService<SmtpOutbox>());
        services.AddHostedService(sp => sp.GetRequiredService<SmtpOutbox>());

        // Trợ lý Claude: tắt khi chưa có khóa API
        services.Configure<GeminiOptions>(configuration.GetSection("Gemini"));
        services.AddHttpClient<AnthropicClient>(c => c.Timeout = TimeSpan.FromSeconds(60));
        services.AddHttpClient<GeminiClient>(c => c.Timeout = TimeSpan.FromSeconds(60));
        // Có khóa Anthropic thì dùng Claude; chỉ có khóa Gemini thì dùng Gemini
        services.AddTransient<IAiClient>(sp =>
        {
            var claude = sp.GetRequiredService<AnthropicClient>();
            var gemini = sp.GetRequiredService<GeminiClient>();
            return !claude.Enabled && gemini.Enabled ? gemini : claude;
        });
        return services;
    }
}
