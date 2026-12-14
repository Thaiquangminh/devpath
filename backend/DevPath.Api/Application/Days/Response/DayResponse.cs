using DevPath.Api.Models.Catalog;
using DevPath.Api.Models.Learning;

namespace DevPath.Api.Application.Days.Response;

public record DayResponse(Day Day, Progress Progress, Node Node, Node? Next);
