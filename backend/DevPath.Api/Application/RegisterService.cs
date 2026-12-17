using DevPath.Api.Application.Auth;
using DevPath.Api.Application.Backup;
using DevPath.Api.Application.Comments;
using DevPath.Api.Application.Days;
using DevPath.Api.Application.Learning;
using DevPath.Api.Application.Library;
using DevPath.Api.Application.Notes;
using DevPath.Api.Application.Quizzes;
using DevPath.Api.Application.Search;
using DevPath.Api.Application.Stats;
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
        services.AddScoped<IProgressRepository, ProgressRepository>();
        services.AddScoped<IQuizAttemptRepository, QuizAttemptRepository>();
        services.AddScoped<IUserDataRepository, UserDataRepository>();
        services.AddScoped<IUserRepository, UserRepository>();
        services.AddScoped<IReviewCardRepository, ReviewCardRepository>();
        services.AddScoped<ICommentRepository, CommentRepository>();

        // Nghiệp vụ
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
        return services;
    }
}
