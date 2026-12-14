using DevPath.Api.Application;
using DevPath.Api.DatabaseContext;
using DevPath.Api.Exceptions;
using DevPath.Api.Extensions;

var builder = WebApplication.CreateBuilder(args);

builder.Services.AddControllers();
builder.Services.AddProblemDetails();
builder.Services.AddExceptionHandler<BaseExceptionHandler>();
builder.Services.AddResponseCompression(o => o.EnableForHttps = true);
builder.Services.AddDevPathServices(builder.Configuration, builder.Environment.ContentRootPath);

var app = builder.Build();
await app.Services.GetRequiredService<DatabaseInitializer>().InitAsync();

app.UseExceptionHandler();
app.UseResponseCompression();
app.UseSpaFiles();
app.MapControllers();
app.MapSpaFallback();
app.Run();
