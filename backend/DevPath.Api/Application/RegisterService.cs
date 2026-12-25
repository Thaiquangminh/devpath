using DevPath.Api.Application.Ai;
using DevPath.Api.Application.Auth;
using DevPath.Api.Application.Backup;
using DevPath.Api.Application.Comments;
using DevPath.Api.Application.Days;
using DevPath.Api.Application.Learning;
using DevPath.Api.Application.English.Ai;
using DevPath.Api.Application.English.Grammar;
using DevPath.Api.Application.English.Listening;
using DevPath.Api.Application.English.Progress;
using DevPath.Api.Application.English.Reading;
using DevPath.Api.Application.English.Test;
using DevPath.Api.Application.English.Toeic;
using DevPath.Api.Application.English.Vocabulary;
using DevPath.Api.Application.Library;
using DevPath.Api.Application.Mock;
using DevPath.Api.Application.Notes;
using DevPath.Api.Application.Quizzes;
using DevPath.Api.Application.Search;
using DevPath.Api.Application.Stats;
using DevPath.Api.Application.Study;
using DevPath.Api.Application.Topics;
using DevPath.Api.Data.Catalog;
using DevPath.Api.Data.Repository;
using DevPath.Api.DatabaseContext;
using Npgsql;

namespace DevPath.Api.Application;

public static class RegisterService
{
    public static IServiceCollection AddDevPathServices(this IServiceCollection services,
        IConfiguration configuration)
    {
        var connection = configuration.GetConnectionString("Default")!;

        // Dữ liệu
        services.AddSingleton(NpgsqlDataSource.Create(connection));
        services.AddSingleton<DatabaseInitializer>();
        services.AddSingleton<IContentRepository, ContentRepository>();
        services.AddScoped<ILearningDataRepository, LearningDataRepository>();
        services.AddSingleton<ITopicCatalog, TopicCatalog>();
        services.AddSingleton<ContentSeeder>();
        services.AddSingleton<IQuestionIdRepository, QuestionIdRepository>();
        services.AddSingleton<QuestionIdUpgrade>();
        services.AddScoped<IProgressRepository, ProgressRepository>();
        services.AddScoped<IQuizAttemptRepository, QuizAttemptRepository>();
        services.AddScoped<IUserDataRepository, UserDataRepository>();
        services.AddScoped<IUserRepository, UserRepository>();
        services.AddScoped<IReviewCardRepository, ReviewCardRepository>();
        services.AddScoped<ICommentRepository, CommentRepository>();
        services.AddScoped<ICardRepository, CardRepository>();
        services.AddScoped<IHighlightRepository, HighlightRepository>();
        services.AddScoped<IMockRepository, MockRepository>();
        services.AddScoped<IVocabRepository, VocabRepository>();
        services.AddScoped<IEnglishLogRepository, EnglishLogRepository>();
        services.AddScoped<IEnglishTestRepository, EnglishTestRepository>();
        services.AddScoped<IToeicRepository, ToeicRepository>();
        services.AddSingleton<Data.English.IEnglishCatalog, Data.English.EnglishCatalog>();

        // Nghiệp vụ
        services.AddSingleton(TimeProvider.System);
        services.Configure<AuthOptions>(configuration.GetSection("Auth"));
        services.AddSingleton<LoginThrottle>();
        services.AddScoped<ICurrentUser, CurrentUser>();
        services.AddScoped<IAuthService, AuthService>();
        services.AddScoped<ILearningStateService, LearningStateService>();
        services.AddScoped<ITopicService, TopicService>();
        services.AddScoped<IDayService, DayService>();
        services.AddScoped<IQuizService, QuizService>();
        services.AddScoped<ILibraryService, LibraryService>();
        services.AddScoped<ISearchService, SearchService>();
        services.AddScoped<IStatsService, StatsService>();
        services.AddScoped<INoteService, NoteService>();
        services.AddScoped<IBackupService, BackupService>();
        services.AddScoped<ICommentService, CommentService>();
        services.AddScoped<ICardService, CardService>();
        services.AddScoped<IHighlightService, HighlightService>();
        services.AddScoped<IMockService, MockService>();

        // Trợ lý Claude: tắt khi chưa có khóa API
        services.Configure<AnthropicOptions>(configuration.GetSection("Anthropic"));
        services.Configure<GeminiOptions>(configuration.GetSection("Gemini"));
        services.AddHttpClient<AnthropicClient>(c => c.Timeout = TimeSpan.FromSeconds(60));
        services.AddHttpClient<GeminiClient>(c => c.Timeout = TimeSpan.FromSeconds(60));
        // Có khóa Anthropic thì dùng Claude; chỉ có khóa Gemini thì dùng Gemini
        services.AddTransient<IAnthropicClient>(sp =>
        {
            var claude = sp.GetRequiredService<AnthropicClient>();
            var gemini = sp.GetRequiredService<GeminiClient>();
            return !claude.Enabled && gemini.Enabled ? gemini : claude;
        });
        services.AddSingleton<AiLimiter>();
        services.AddScoped<AiCaller>();
        services.AddScoped<IAiService, AiService>();
        // Tiếng Anh
        services.AddScoped<IVocabService, VocabService>();
        services.AddScoped<IReadingService, ReadingService>();
        services.AddScoped<IGrammarService, GrammarService>();
        services.AddScoped<IListeningService, ListeningService>();
        services.AddScoped<IEnglishTestService, EnglishTestService>();
        services.AddScoped<IToeicService, ToeicService>();
        services.AddScoped<IProgressService, ProgressService>();
        services.AddScoped<IEnglishAiService, EnglishAiService>();
        return services;
    }
}
