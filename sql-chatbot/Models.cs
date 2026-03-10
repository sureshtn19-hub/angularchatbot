using System;
using System.Collections.Generic;

namespace YourNamespace.Models
{
    /// <summary>
    /// Request model for chat queries
    /// </summary>
    public class QueryRequest
    {
        /// <summary>
        /// Natural language query from user
        /// </summary>
        public string NaturalLanguageQuery { get; set; }

        /// <summary>
        /// Database type (Oracle, SQL Server, MySQL, etc.)
        /// </summary>
        public string DatabaseType { get; set; }

        /// <summary>
        /// Optional session ID for tracking
        /// </summary>
        public string SessionId { get; set; }
    }

    /// <summary>
    /// Response model for query results
    /// </summary>
    public class QueryResponse
    {
        /// <summary>
        /// User-friendly summary of the query result
        /// </summary>
        public string Summary { get; set; }

        /// <summary>
        /// Whether results contain a table
        /// </summary>
        public bool HasTable { get; set; }

        /// <summary>
        /// Table data if available
        /// </summary>
        public TableData TableData { get; set; }

        /// <summary>
        /// Generated SQL query (for transparency/debugging)
        /// </summary>
        public string SqlQuery { get; set; }
    }

    /// <summary>
    /// Table data structure for query results
    /// </summary>
    public class TableData
    {
        /// <summary>
        /// Column names
        /// </summary>
        public List<string> Columns { get; set; }

        /// <summary>
        /// Row data as dictionaries
        /// </summary>
        public List<Dictionary<string, object>> Rows { get; set; }

        /// <summary>
        /// Total number of records
        /// </summary>
        public int Count { get; set; }

        /// <summary>
        /// Query execution time in milliseconds
        /// </summary>
        public long ExecutionTime { get; set; }
    }

    /// <summary>
    /// Generic API response wrapper
    /// </summary>
    public class ApiResponse<T>
    {
        /// <summary>
        /// Whether the request was successful
        /// </summary>
        public bool Success { get; set; }

        /// <summary>
        /// Response data
        /// </summary>
        public T Data { get; set; }

        /// <summary>
        /// Error information if unsuccessful
        /// </summary>
        public ErrorInfo Error { get; set; }

        /// <summary>
        /// Request timestamp
        /// </summary>
        public DateTime Timestamp { get; set; }
    }

    /// <summary>
    /// Error information structure
    /// </summary>
    public class ErrorInfo
    {
        /// <summary>
        /// Error message
        /// </summary>
        public string Message { get; set; }

        /// <summary>
        /// Error code
        /// </summary>
        public string Code { get; set; }

        /// <summary>
        /// Detailed error information
        /// </summary>
        public string Details { get; set; }
    }

    /// <summary>
    /// Health check response
    /// </summary>
    public class HealthResponse
    {
        /// <summary>
        /// Service status
        /// </summary>
        public string Status { get; set; }

        /// <summary>
        /// Response timestamp
        /// </summary>
        public DateTime Timestamp { get; set; }
    }
}
