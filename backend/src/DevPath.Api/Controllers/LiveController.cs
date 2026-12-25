using DevPath.Api.Live;
using Microsoft.AspNetCore.Mvc;

namespace DevPath.Api.Controllers;

[ApiController]
[Route("api/live")]
public class LiveController(LiveSocket socket) : ControllerBase
{
    [HttpGet]
    public Task Get() => socket.RunAsync(HttpContext);
}
