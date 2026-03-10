using System;
using System.Collections.Generic;
using System.Net.Http;
using System.Text;
using System.Threading.Tasks;
using Newtonsoft.Json;

namespace YourNamespace.Services
{
    /// <summary>
    /// Result of SQL generation operation
    /// </summary>
    public class SqlGenerationResult
    {
        public bool Success { get; set; }
        public string SqlQuery { get; set; }
        public string ErrorMessage { get; set; }
    }

    /// <summary>
    /// Interface for AI services
    /// </summary>
    public interface IAiService
    {
        SqlGenerationResult GenerateSqlFromNaturalLanguage(string naturalLanguageQuery, string databaseType);
        Task<SqlGenerationResult> GenerateSqlFromNaturalLanguageAsync(string naturalLanguageQuery, string databaseType);
    }

    /// <summary>
    /// AI Service implementation using OpenAI GPT or similar
    /// </summary>
    public class AiService : IAiService
    {
        private readonly string _apiKey;
        private readonly string _apiBaseUrl;
        private readonly ILogger _logger;
        private readonly IDatabaseService _databaseService;
        private static readonly HttpClient _httpClient = new HttpClient();

        public AiService(string apiKey, string apiBaseUrl, ILogger logger, IDatabaseService databaseService)
        {
            _apiKey = apiKey ?? throw new ArgumentNullException(nameof(apiKey));
            _apiBaseUrl = apiBaseUrl ?? throw new ArgumentNullException(nameof(apiBaseUrl));
            _logger = logger ?? throw new ArgumentNullException(nameof(logger));
            _databaseService = databaseService ?? throw new ArgumentNullException(nameof(databaseService));
        }

        /// <summary>
        /// Generate SQL from natural language query synchronously
        /// </summary>
        public SqlGenerationResult GenerateSqlFromNaturalLanguage(string naturalLanguageQuery, string databaseType)
        {
            try
            {
                _logger.Info($"Generating SQL for: {naturalLanguageQuery}");

                // Get database schema context
                var schemaContext = _databaseService.GetSchemaContext();

                // Build the prompt with database context
                var prompt = BuildPrompt(naturalLanguageQuery, databaseType, schemaContext);

                // Call OpenAI or similar service
                var sqlQuery = CallAiService(prompt).Result;

                if (string.IsNullOrWhiteSpace(sqlQuery))
                {
                    return new SqlGenerationResult
                    {
                        Success = false,
                        ErrorMessage = "Failed to generate SQL query"
                    };
                }

                // Validate the generated SQL
                if (!ValidateSql(sqlQuery))
                {
                    return new SqlGenerationResult
                    {
                        Success = false,
                        ErrorMessage = "Generated SQL query failed validation"
                    };
                }

                return new SqlGenerationResult
                {
                    Success = true,
                    SqlQuery = sqlQuery
                };
            }
            catch (Exception ex)
            {
                _logger.Error($"Error generating SQL: {ex.Message}", ex);
                return new SqlGenerationResult
                {
                    Success = false,
                    ErrorMessage = $"Error: {ex.Message}"
                };
            }
        }

        /// <summary>
        /// Generate SQL asynchronously
        /// </summary>
        public async Task<SqlGenerationResult> GenerateSqlFromNaturalLanguageAsync(string naturalLanguageQuery, string databaseType)
        {
            try
            {
                _logger.Info($"Generating SQL for: {naturalLanguageQuery}");

                var schemaContext = _databaseService.GetSchemaContext();
                var prompt = BuildPrompt(naturalLanguageQuery, databaseType, schemaContext);
                var sqlQuery = await CallAiService(prompt);

                if (string.IsNullOrWhiteSpace(sqlQuery))
                {
                    return new SqlGenerationResult
                    {
                        Success = false,
                        ErrorMessage = "Failed to generate SQL query"
                    };
                }

                if (!ValidateSql(sqlQuery))
                {
                    return new SqlGenerationResult
                    {
                        Success = false,
                        ErrorMessage = "Generated SQL query failed validation"
                    };
                }

                return new SqlGenerationResult
                {
                    Success = true,
                    SqlQuery = sqlQuery
                };
            }
            catch (Exception ex)
            {
                _logger.Error($"Error generating SQL: {ex.Message}", ex);
                return new SqlGenerationResult
                {
                    Success = false,
                    ErrorMessage = $"Error: {ex.Message}"
                };
            }
        }

        /// <summary>
        /// Build AI prompt with database context
        /// </summary>
        private string BuildPrompt(string naturalLanguageQuery, string databaseType, string schemaContext)
        {
            var prompt = new StringBuilder();

            prompt.AppendLine($"You are an expert SQL developer for {databaseType} databases.");
            prompt.AppendLine();
            prompt.AppendLine("DATABASE SCHEMA:");
            prompt.AppendLine(schemaContext);
            prompt.AppendLine();
            prompt.AppendLine("INSTRUCTIONS:");
            prompt.AppendLine("1. Convert the user's natural language query to a valid SQL query");
            prompt.AppendLine("2. Use only the tables and columns shown in the schema above");
            prompt.AppendLine("3. Return ONLY the SQL query, no explanations or markdown");
            prompt.AppendLine("4. Ensure the query is safe and follows SQL best practices");
            prompt.AppendLine("5. For Oracle databases, use appropriate Oracle SQL syntax");
            prompt.AppendLine();
            prompt.AppendLine("USER QUERY:");
            prompt.AppendLine(naturalLanguageQuery);
            prompt.AppendLine();
            prompt.AppendLine("RESPONSE (SQL query only):");

            return prompt.ToString();
        }

        /// <summary>
        /// Call OpenAI API to generate SQL
        /// </summary>
        private async Task<string> CallAiService(string prompt)
        {
            try
            {
                using (var request = new HttpRequestMessage(HttpMethod.Post, $"{_apiBaseUrl}/chat/completions"))
                {
                    request.Headers.Add("Authorization", $"Bearer {_apiKey}");

                    var requestBody = new
                    {
                        model = "gpt-4", // or "gpt-3.5-turbo" for faster/cheaper option
                        messages = new[]
                        {
                            new { role = "system", content = "You are an expert SQL query generator." },
                            new { role = "user", content = prompt }
                        },
                        temperature = 0.2, // Low temperature for consistent output
                        max_tokens = 500
                    };

                    request.Content = new StringContent(
                        JsonConvert.SerializeObject(requestBody),
                        Encoding.UTF8,
                        "application/json"
                    );

                    var response = await _httpClient.SendAsync(request);
                    response.EnsureSuccessStatusCode();

                    var content = await response.Content.ReadAsStringAsync();
                    dynamic result = JsonConvert.DeserializeObject(content);

                    var sqlQuery = result.choices[0].message.content.ToString().Trim();

                    // Clean up markdown code blocks if present
                    if (sqlQuery.StartsWith("```sql"))
                        sqlQuery = sqlQuery.Substring(6);
                    if (sqlQuery.StartsWith("```"))
                        sqlQuery = sqlQuery.Substring(3);
                    if (sqlQuery.EndsWith("```"))
                        sqlQuery = sqlQuery.Substring(0, sqlQuery.Length - 3);

                    return sqlQuery.Trim();
                }
            }
            catch (Exception ex)
            {
                _logger.Error($"AI Service error: {ex.Message}", ex);
                throw;
            }
        }

        /// <summary>
        /// Validate generated SQL query for safety and syntax
        /// </summary>
        private bool ValidateSql(string sqlQuery)
        {
            try
            {
                // Check for dangerous commands
                var dangerousKeywords = new[] { "DROP", "DELETE", "TRUNCATE", "ALTER", "UPDATE", "INSERT", "EXEC", "EXECUTE" };
                var upperQuery = sqlQuery.ToUpper().Trim();

                // Allow only SELECT queries for safety
                if (!upperQuery.StartsWith("SELECT"))
                {
                    _logger.Warn($"Invalid SQL query - must be SELECT: {sqlQuery}");
                    return false;
                }

                // Ensure no dangerous commands are present (beyond the SELECT itself)
                foreach (var keyword in dangerousKeywords)
                {
                    if (upperQuery.Substring(6).Contains(keyword)) // Skip the initial SELECT
                    {
                        _logger.Warn($"SQL contains dangerous keyword '{keyword}': {sqlQuery}");
                        return false;
                    }
                }

                return true;
            }
            catch (Exception ex)
            {
                _logger.Error($"SQL validation error: {ex.Message}", ex);
                return false;
            }
        }
    }
}
