using DevPath.Application.Ai;
using DevPath.Application.Auth;
using DevPath.Application.Backup;
using DevPath.Application.Comments;
using DevPath.Application.Days;
using DevPath.Application.Email;
using DevPath.Application.English.Ai;
using DevPath.Application.English.Grammar;
using DevPath.Application.English.Listening;
using DevPath.Application.English.Mistakes;
using DevPath.Application.English.Progress;
using DevPath.Application.English.Reading;
using DevPath.Application.English.Test;
using DevPath.Application.English.Ielts;
using DevPath.Application.English.Toeic;
using DevPath.Application.English.Vocabulary;
using DevPath.Application.English.Writing;
using DevPath.Application.Interview;
using DevPath.Application.Leaderboard;
using DevPath.Application.Learning;
using DevPath.Application.Library;
using DevPath.Application.Mock;
using DevPath.Application.Notes;
using DevPath.Application.Quizzes;
using DevPath.Application.Search;
using DevPath.Application.Social;
using DevPath.Application.Stats;
using DevPath.Application.Study;
using DevPath.Application.Topics;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;

namespace DevPath.Application;

public static class DependencyInjection
{
    /// <summary>Đăng ký các service nghiệp vụ.</summary>
    public static IServiceCollection AddApplication(this IServiceCollection services, IConfiguration configuration)
    {
        // Nghiệp vụ
        services.AddSingleton(TimeProvider.System);
        services.Configure<AuthOptions>(configuration.GetSection("Auth"));
        services.AddSingleton<LoginThrottle>();
        services.AddScoped<IAuthService, AuthService>();
        services.Configure<EmailOptions>(configuration.GetSection("Email"));
        services.AddSingleton<AccountEmails>();
        services.AddScoped<ScoreBook>();
        services.AddScoped<ILeaderboardService, LeaderboardService>();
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
        services.AddSingleton<LiveHub>();
        services.AddScoped<IPresenceService, PresenceService>();
        services.AddScoped<IPeopleService, PeopleService>();
        services.AddScoped<IChatService, ChatService>();
        services.AddScoped<ICardService, CardService>();
        services.AddScoped<IHighlightService, HighlightService>();
        services.AddScoped<IMockService, MockService>();
        services.AddSingleton<QuestionIdUpgrade>();

        // Trợ lý AI
        services.Configure<AnthropicOptions>(configuration.GetSection("Anthropic"));
        services.AddSingleton<AiLimiter>();
        services.AddScoped<AiCaller>();
        services.AddScoped<IAiService, AiService>();
        services.AddScoped<IInterviewService, InterviewService>();
        // Tiếng Anh
        services.AddScoped<IVocabService, VocabService>();
        services.AddScoped<IReadingService, ReadingService>();
        services.AddScoped<IGrammarService, GrammarService>();
        services.AddScoped<IListeningService, ListeningService>();
        services.AddScoped<IEnglishTestService, EnglishTestService>();
        services.AddScoped<IToeicService, ToeicService>();
        services.AddScoped<IIeltsService, IeltsService>();
        services.AddScoped<IEnglishMistakeService, EnglishMistakeService>();
        services.AddScoped<IWritingService, WritingService>();
        services.AddScoped<IProgressService, ProgressService>();
        services.AddScoped<IEnglishAiService, EnglishAiService>();
        return services;
    }
}
