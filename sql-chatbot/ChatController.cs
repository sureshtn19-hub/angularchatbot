using System;
using System.Collections.Generic;
using System.Linq;
using System.Web.Http;
using YourNamespace.Models;
using YourNamespace.Services;
using YourNamespace.Infrastructure;

namespace YourNamespace.Controllers
{
    /// <summary>
    /// Chat Controller - Handles natural language queries and SQL generation
    /// </summary>
    [RoutePrefix("api/chat")]
    public class ChatController : ApiController
    {
        private readonly IAiService _aiService;
        private readonly IDatabaseService _databaseService;
        private readonly ILogger _logger;

        public ChatController(IAiService aiService, IDatabaseService databaseService, ILogger logger)
        {
            _aiService = aiService ?? throw new ArgumentNullException(nameof(aiService));
            _databaseService = databaseService ?? throw new ArgumentNullException(nameof(databaseService));
            _logger = logger ?? throw new ArgumentNullException(nameof(logger));
        }

        /// <summary>
        /// Process natural language query and return formatted results
        /// </summary>
        [HttpPost]
        [Route("query")]
        public IHttpActionResult Query(QueryRequest request)
        {
            try
            {
                if (request == null || string.IsNullOrWhiteSpace(request.NaturalLanguageQuery))
                {
                    return BadRequest("Query cannot be empty");
                }

                _logger.Info($"Processing query: {request.NaturalLanguageQuery}");

                // Step 1: Transform natural language to SQL using AI service
                var sqlGenerationResult = _aiService.GenerateSqlFromNaturalLanguage(
                    request.NaturalLanguageQuery,
                    request.DatabaseType ?? "Oracle"
                );

                if (!sqlGenerationResult.Success)
                {
                    return BadRequest(sqlGenerationResult.ErrorMessage);
                }

                var generatedSql = sqlGenerationResult.SqlQuery;
                _logger.Info($"Generated SQL: {generatedSql}");

                // Step 2: Execute SQL query against Oracle database
                var startTime = DateTime.UtcNow;
                var executionResult = _databaseService.ExecuteQuery(generatedSql);
                var executionTime = (DateTime.UtcNow - startTime).TotalMilliseconds;

                if (!executionResult.Success)
                {
                    return BadRequest(executionResult.ErrorMessage);
                }

                // Step 3: Format results for user-friendly display
                var response = new QueryResponse
                {
                    Summary = FormatSummary(request.NaturalLanguageQuery, executionResult.RowCount),
                    HasTable = executionResult.RowCount > 0,
                    SqlQuery = generatedSql, // Optional: for debugging
                    TableData = executionResult.RowCount > 0 ? new TableData
                    {
                        Columns = executionResult.Columns.ToList(),
                        Rows = executionResult.Rows,
                        Count = executionResult.RowCount,
                        ExecutionTime = (long)executionTime
                    } : null
                };

                return Ok(new ApiResponse<QueryResponse>
                {
                    Success = true,
                    Data = response,
                    Timestamp = DateTime.UtcNow
                });
            }
            catch (Exception ex)
            {
                _logger.Error($"Error processing query: {ex.Message}", ex);
                return InternalServerError(ex);
            }
        }

        /// <summary>
        /// Get list of available tables/schemas
        /// </summary>
        [HttpGet]
        [Route("tables")]
        public IHttpActionResult GetAvailableTables()
        {
            try
            {
                var tables = _databaseService.GetAvailableTables();
                
                return Ok(new ApiResponse<object>
                {
                    Success = true,
                    Data = new { tables },
                    Timestamp = DateTime.UtcNow
                });
            }
            catch (Exception ex)
            {
                _logger.Error($"Error fetching tables: {ex.Message}", ex);
                return InternalServerError(ex);
            }
        }

        /// <summary>
        /// Get sample data from a specific table
        /// </summary>
        [HttpGet]
        [Route("tables/{tableName}/sample")]
        public IHttpActionResult GetTableSample(string tableName, [FromUri] int limit = 10)
        {
            try
            {
                var result = _databaseService.GetTableSample(tableName, limit);

                if (!result.Success)
                {
                    return BadRequest(result.ErrorMessage);
                }

                return Ok(new ApiResponse<object>
                {
                    Success = true,
                    Data = new
                    {
                        tableName,
                        columns = result.Columns,
                        sampleRows = result.Rows
                    },
                    Timestamp = DateTime.UtcNow
                });
            }
            catch (Exception ex)
            {
                _logger.Error($"Error fetching table sample: {ex.Message}", ex);
                return InternalServerError(ex);
            }
        }

        /// <summary>
        /// Health check endpoint
        /// </summary>
        [HttpGet]
        [Route("~/api/health")]
        public IHttpActionResult Health()
        {
            return Ok(new { status = "healthy", timestamp = DateTime.UtcNow });
        }

        /// <summary>
        /// Format a user-friendly summary of query results
        /// </summary>
        private string FormatSummary(string originalQuery, int rowCount)
        {
            if (rowCount == 0)
            {
                return "No results found for your query.";
            }

            return rowCount == 1
                ? "Found 1 record matching your query."
                : $"Found {rowCount} records matching your query.";
        }
    }
}
