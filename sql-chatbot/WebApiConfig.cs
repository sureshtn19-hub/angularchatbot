using System.Web.Http;
using System.Web.Http.Cors;
using YourNamespace.Services;
using YourNamespace.Infrastructure;

namespace YourNamespace.App_Start
{
    /// <summary>
    /// Web API configuration for ASP.NET 4.5
    /// </summary>
    public static class WebApiConfig
    {
        public static void Register(HttpConfiguration config)
        {
            // Enable CORS for Angular frontend
            var cors = new EnableCorsAttribute(
                origins: "*", // In production, specify specific origins
                headers: "*",
                methods: "*"
            );
            config.EnableCors(cors);

            // API routes
            config.MapHttpAttributeRoutes();

            config.Routes.MapHttpRoute(
                name: "DefaultApi",
                routeTemplate: "api/{controller}/{action}/{id}",
                defaults: new { id = RouteParameter.Optional }
            );

            // Set up dependency injection
            var container = CreateContainer();
            config.DependencyResolver = new UnityDependencyResolver(container);

            // Configure JSON serialization
            var jsonFormatter = config.Formatters.JsonFormatter;
            jsonFormatter.SerializerSettings.NullValueHandling = Newtonsoft.Json.NullValueHandling.Ignore;
            jsonFormatter.SerializerSettings.DateFormatString = "yyyy-MM-ddTHH:mm:ss.fffZ";
        }

        /// <summary>
        /// Set up dependency injection container (using Unity)
        /// </summary>
        private static IUnityContainer CreateContainer()
        {
            var container = new UnityContainer();

            // Register services
            var logger = new FileLogger(System.IO.Path.Combine(
                System.AppDomain.CurrentDomain.BaseDirectory,
                "logs"
            ));

            container.RegisterInstance<ILogger>(logger);

            // Register database service
            var connectionString = System.Configuration.ConfigurationManager
                .ConnectionStrings["OracleConnection"].ConnectionString;

            container.RegisterType<IDatabaseService, OracleDatabaseService>(
                new InjectionConstructor(connectionString, new ResolvedParameter<ILogger>())
            );

            // Register AI service with OpenAI API key and endpoint
            var openaiApiKey = System.Configuration.ConfigurationManager
                .AppSettings["OpenAI:ApiKey"];
            var openaiApiUrl = System.Configuration.ConfigurationManager
                .AppSettings["OpenAI:ApiUrl"] ?? "https://api.openai.com/v1";

            container.RegisterType<IAiService, AiService>(
                new InjectionConstructor(
                    openaiApiKey,
                    openaiApiUrl,
                    new ResolvedParameter<ILogger>(),
                    new ResolvedParameter<IDatabaseService>()
                )
            );

            return container;
        }
    }
}
