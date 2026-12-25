using DevPath.Application.Common.Exceptions;

namespace DevPath.Application.Study;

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

    /// <summary>Như <see cref="Check"/>, nhưng cho phép thiếu ngày (trang cũ còn mở chưa gửi): khi đó dùng ngày UTC.</summary>
    public static DateOnly CheckOrUtc(DateOnly? today) => today is { } d ? Check(d) : DateOnly.FromDateTime(DateTime.UtcNow);
}
