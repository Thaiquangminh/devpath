using DevPath.Api.Application.Days;
using DevPath.Api.Application.Learning;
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
        IConfiguration configuration, string contentRootPath)
    {
        var connection = configuration.GetConnectionString("Default")!;
        var contentDir = Path.GetFullPath(configuration["ContentDir"] ?? "../../content", contentRootPath);

        // Dữ liệu
        services.AddSingleton(NpgsqlDataSource.Create(connection));
        services.AddSingleton<DatabaseInitializer>();
        services.AddSingleton<ITopicCatalog>(new TopicCatalog(contentDir));
        services.AddScoped<IProgressRepository, ProgressRepository>();
        services.AddScoped<IQuizAttemptRepository, QuizAttemptRepository>();

        // Nghiệp vụ
        services.AddScoped<ILearningStateService, LearningStateService>();
        services.AddScoped<ITopicService, TopicService>();
        services.AddScoped<IDayService, DayService>();
        services.AddScoped<IQuizService, QuizService>();
        return services;
    }
}
