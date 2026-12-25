using DevPath.Domain.Catalog;
using DevPath.Domain.Learning;

namespace DevPath.Application.Days.Response;

public record DayResponse(Day Day, Progress Progress, Node Node, Node? Next);
