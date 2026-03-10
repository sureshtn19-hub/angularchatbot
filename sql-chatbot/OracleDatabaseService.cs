using System;
using System.Collections.Generic;
using System.Data;
using System.Data.OracleClient;
using System.Linq;
using System.Text;

namespace YourNamespace.Services
{
    /// <summary>
    /// Result of database query execution
    /// </summary>
    public class QueryExecutionResult
    {
        public bool Success { get; set; }
        public List<string> Columns { get; set; }
        public List<Dictionary<string, object>> Rows { get; set; }
        public int RowCount { get; set; }
        public string ErrorMessage { get; set; }
    }

    /// <summary>
    /// Database schema context for AI
    /// </summary>
    public class SchemaContext
    {
        public List<TableSchema> Tables { get; set; }
    }

    /// <summary>
    /// Table schema information
    /// </summary>
    public class TableSchema
    {
        public string TableName { get; set; }
        public List<ColumnInfo> Columns { get; set; }
    }

    /// <summary>
    /// Column information
    /// </summary>
    public class ColumnInfo
    {
        public string ColumnName { get; set; }
        public string DataType { get; set; }
    }

    /// <summary>
    /// Interface for database operations
    /// </summary>
    public interface IDatabaseService
    {
        QueryExecutionResult ExecuteQuery(string sqlQuery);
        List<TableSchema> GetAvailableTables();
        QueryExecutionResult GetTableSample(string tableName, int limit = 10);
        string GetSchemaContext();
    }

    /// <summary>
    /// Oracle database service implementation
    /// </summary>
    public class OracleDatabaseService : IDatabaseService
    {
        private readonly string _connectionString;
        private readonly ILogger _logger;

        public OracleDatabaseService(string connectionString, ILogger logger)
        {
            _connectionString = connectionString ?? throw new ArgumentNullException(nameof(connectionString));
            _logger = logger ?? throw new ArgumentNullException(nameof(logger));
        }

        /// <summary>
        /// Execute a SQL query and return results
        /// </summary>
        public QueryExecutionResult ExecuteQuery(string sqlQuery)
        {
            var result = new QueryExecutionResult
            {
                Columns = new List<string>(),
                Rows = new List<Dictionary<string, object>>()
            };

            try
            {
                _logger.Info($"Executing query: {sqlQuery}");

                using (var connection = new OracleConnection(_connectionString))
                {
                    connection.Open();

                    using (var command = new OracleCommand(sqlQuery, connection))
                    {
                        command.CommandTimeout = 60; // 60 second timeout

                        using (var reader = command.ExecuteReader(CommandBehavior.SequentialAccess))
                        {
                            // Get column names
                            for (int i = 0; i < reader.FieldCount; i++)
                            {
                                result.Columns.Add(reader.GetName(i));
                            }

                            // Read all rows
                            while (reader.Read())
                            {
                                var row = new Dictionary<string, object>();

                                for (int i = 0; i < reader.FieldCount; i++)
                                {
                                    var columnName = result.Columns[i];
                                    var value = reader.IsDBNull(i) ? null : reader.GetValue(i);
                                    row[columnName] = FormatValue(value);
                                }

                                result.Rows.Add(row);
                            }
                        }
                    }

                    connection.Close();
                }

                result.RowCount = result.Rows.Count;
                result.Success = true;

                _logger.Info($"Query executed successfully. Returned {result.RowCount} rows.");

                return result;
            }
            catch (Exception ex)
            {
                _logger.Error($"Error executing query: {ex.Message}", ex);
                result.Success = false;
                result.ErrorMessage = $"Database error: {ex.Message}";
                return result;
            }
        }

        /// <summary>
        /// Get all available tables in the database
        /// </summary>
        public List<TableSchema> GetAvailableTables()
        {
            var tables = new List<TableSchema>();

            try
            {
                using (var connection = new OracleConnection(_connectionString))
                {
                    connection.Open();

                    // Query Oracle system tables for user-owned tables
                    var query = @"
                        SELECT TABLE_NAME 
                        FROM USER_TABLES 
                        ORDER BY TABLE_NAME";

                    using (var command = new OracleCommand(query, connection))
                    {
                        using (var reader = command.ExecuteReader())
                        {
                            while (reader.Read())
                            {
                                var tableName = reader.GetString(0);
                                var columns = GetTableColumns(connection, tableName);

                                tables.Add(new TableSchema
                                {
                                    TableName = tableName,
                                    Columns = columns
                                });
                            }
                        }
                    }

                    connection.Close();
                }

                return tables;
            }
            catch (Exception ex)
            {
                _logger.Error($"Error fetching tables: {ex.Message}", ex);
                return tables;
            }
        }

        /// <summary>
        /// Get sample data from a specific table
        /// </summary>
        public QueryExecutionResult GetTableSample(string tableName, int limit = 10)
        {
            var sqlQuery = $"SELECT * FROM {tableName} WHERE ROWNUM <= {limit}";
            return ExecuteQuery(sqlQuery);
        }

        /// <summary>
        /// Get schema context for AI service
        /// </summary>
        public string GetSchemaContext()
        {
            try
            {
                var tables = GetAvailableTables();
                var context = new StringBuilder();

                context.AppendLine("Database Schema:");
                context.AppendLine();

                foreach (var table in tables)
                {
                    context.AppendLine($"TABLE: {table.TableName}");
                    context.AppendLine("Columns:");

                    foreach (var column in table.Columns)
                    {
                        context.AppendLine($"  - {column.ColumnName} ({column.DataType})");
                    }

                    context.AppendLine();
                }

                return context.ToString();
            }
            catch (Exception ex)
            {
                _logger.Error($"Error getting schema context: {ex.Message}", ex);
                return "Error: Unable to retrieve schema information";
            }
        }

        /// <summary>
        /// Get columns for a specific table
        /// </summary>
        private List<ColumnInfo> GetTableColumns(OracleConnection connection, string tableName)
        {
            var columns = new List<ColumnInfo>();

            try
            {
                var query = $@"
                    SELECT COLUMN_NAME, DATA_TYPE 
                    FROM USER_TAB_COLUMNS 
                    WHERE TABLE_NAME = '{tableName}' 
                    ORDER BY COLUMN_ID";

                using (var command = new OracleCommand(query, connection))
                {
                    using (var reader = command.ExecuteReader())
                    {
                        while (reader.Read())
                        {
                            columns.Add(new ColumnInfo
                            {
                                ColumnName = reader.GetString(0),
                                DataType = reader.GetString(1)
                            });
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                _logger.Error($"Error fetching columns for {tableName}: {ex.Message}", ex);
            }

            return columns;
        }

        /// <summary>
        /// Format database values for JSON serialization
        /// </summary>
        private object FormatValue(object value)
        {
            if (value == null)
                return null;

            var type = value.GetType();

            // Format dates nicely
            if (type == typeof(DateTime))
                return ((DateTime)value).ToString("yyyy-MM-dd HH:mm:ss");

            // Format numbers
            if (type == typeof(decimal) || type == typeof(double))
                return value;

            // Default string representation
            return value.ToString();
        }
    }
}
