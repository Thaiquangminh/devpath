using DevPath.Api.Exceptions;

namespace DevPath.Api.Application.Study;

public static class ClientDate
{
    /// <summary>Ngày theo giờ máy người dùng; chỉ nhận lệch tối đa một ngày so với giờ UTC của server.</summary>
    public static DateOnly Check(DateOnly today)
    {
        var utc = DateOnly.FromDateTime(DateTime.UtcNow);
        if (today < utc.AddDays(-1) || today > utc.AddDays(1))
            throw new BadRequestException("Ngày không hợp lệ. Hãy kiểm tra đồng hồ máy tính.");
        return today;
    }
}
