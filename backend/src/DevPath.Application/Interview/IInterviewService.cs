namespace DevPath.Application.Interview;

public interface IInterviewService
{
    InterviewOptionsResponse GetOptions();
    Task<InterviewReplyResponse> TurnAsync(InterviewRequest request, CancellationToken cancellationToken);
    Task<InterviewReportResponse> ReportAsync(InterviewRequest request, CancellationToken cancellationToken);
}
