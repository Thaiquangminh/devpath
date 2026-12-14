using DevPath.Api.Application;
using DevPath.Api.Data.Catalog;
using DevPath.Api.DatabaseContext;
using DevPath.Api.Exceptions;
using DevPath.Api.Extensions;

var builder = WebApplication.CreateBuilder(args);

builder.Services.AddControllers();
builder.Services.AddProblemDetails();
builder.Services.AddExceptionHandler<BaseExceptionHandler>();
builder.Services.AddResponseCompression(o => o.EnableForHttps = true);
builder.Services.AddDevPathServices(builder.Configuration);

var app = builder.Build();
await app.Services.GetRequiredService<DatabaseInitializer>().InitAsync();
var seedDir = Path.GetFullPath(builder.Configuration["ContentDir"] ?? "../../content", builder.Environment.ContentRootPath);
await app.Services.GetRequiredService<ContentSeeder>().SeedAsync(seedDir);
await app.Services.GetRequiredService<ITopicCatalog>().ReloadAsync();

app.UseExceptionHandler();
app.UseResponseCompression();
app.UseSpaFiles();
app.MapControllers();
app.MapSpaFallback();
app.Run();
