using DevPath.Api.Application.Days;
using DevPath.Api.Application.Learning;
using DevPath.Api.Application.Library;
using DevPath.Api.Application.Quizzes;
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

        // Nghiệp vụ
        services.AddScoped<ILearningStateService, LearningStateService>();
        services.AddScoped<ITopicService, TopicService>();
        services.AddScoped<IDayService, DayService>();
        services.AddScoped<IQuizService, QuizService>();
        services.AddScoped<ILibraryService, LibraryService>();
        return services;
    }
}
