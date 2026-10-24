using System;
using System.IO;
using System.Threading.Tasks;
using Waher.Content.Xml;
using Waher.Networking.HTTP;
using Waher.Networking.HTTP.Interfaces;
using Waher.Runtime.Inventory;
using Waher.Script;
using Waher.Security.WAF;

Types.Initialize(typeof(WebApplicationFirewall).Assembly, typeof(HttpRequest).Assembly,
    typeof(Expression).Assembly, typeof(XML).Assembly, typeof(Environment).Assembly);
var policy = Path.Combine(AppContext.BaseDirectory, "WAF.xml");
var checks = 0;

async Task Check(string consumer, string endpoint, string path,
    bool proxy, WafResult expected, string forwardedFor = null)
{
    Environment.SetEnvironmentVariable("CONSUMER_IP", consumer);
    using var waf = WebApplicationFirewall.LoadFromFile(policy, null, AppContext.BaseDirectory);
    var header = new HttpRequestHeader("GET " + path + " HTTP/1.1\r\nHost: localhost\r\n" +
        (forwardedFor == null ? "" : "X-Forwarded-For: " + forwardedFor + "\r\n") + "\r\n", null, "http");
    using var request = new HttpRequest(null, header, null, endpoint, "127.0.0.1:80");
    request.Session = new SessionVariables();
    var resource = new HttpReverseProxyResource(proxy ? "/DeepFace" : "/", TimeSpan.FromSeconds(10));
    request.Resource = resource;
    var actual = await waf.Review(request, resource);
    if (actual != expected)
        throw new Exception($"{endpoint} {path}: expected {expected}, got {actual}");
    checks++;
}

string consumer = "198.51.100.0/24,2001:db8:2::10";
await Check(consumer, "192.0.2.10:1234", "/Settings/Database.md", false, WafResult.Allow);
await Check(consumer, "192.0.2.10:1234", "/Login.md", false, WafResult.Allow);
await Check(consumer, "198.51.100.20:1234", "/DeepFace", true, WafResult.Allow);
await Check(consumer, "198.51.100.20:1234", "/DeepFace/verify", true, WafResult.Allow);
await Check(consumer, "198.51.100.20:1234", "/deepface/verify", true, WafResult.Allow);
await Check(consumer, "198.51.100.20:1234", "/Settings/Database.md", false, WafResult.Allow);
await Check(consumer, "198.51.100.20:1234", "/DeepFaceOther", false, WafResult.Allow);
await Check(consumer, "192.0.2.10:1234", "/DeepFace/verify", true, WafResult.Forbid);
await Check(consumer + ",192.0.2.10", "192.0.2.10:1234", "/DeepFace/verify", true, WafResult.Allow);
await Check(consumer, "203.0.113.10:1234", "/DeepFace/verify", true, WafResult.Forbid);
await Check(consumer, "203.0.113.10:1234", "/DeepFace/verify", true, WafResult.Forbid, "198.51.100.20");
await Check(consumer, "[2001:db8:1::20]:1234", "/Login.md", false, WafResult.Allow);
await Check(consumer, "[2001:db8:2::10]:1234", "/DeepFace/verify", true, WafResult.Allow);
await Check(null, "192.0.2.10:1234", "/Login.md", false, WafResult.Allow);
await Check("", "198.51.100.20:1234", "/DeepFace/verify", true, WafResult.Forbid);
await Check("bad-value", "192.0.2.10:1234", "/Login.md", false, WafResult.Allow);
await Check("bad-value", "198.51.100.20:1234", "/DeepFace/verify", true, WafResult.Forbid);
await Check(consumer, "192.0.2.10:1234", "/.env", false, WafResult.Forbid);
await Check(consumer, "198.51.100.20:1234", "/DeepFace/.git/config", true, WafResult.Forbid);
await Check(consumer, "192.0.2.10:1234", "/__waf_test__", false, WafResult.Forbid);
Console.WriteLine($"Passed {checks} WAF policy checks.");
