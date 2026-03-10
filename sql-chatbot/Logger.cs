using System;
using System.IO;
using System.Text;

namespace YourNamespace.Infrastructure
{
    /// <summary>
    /// Logger interface
    /// </summary>
    public interface ILogger
    {
        void Info(string message);
        void Warn(string message);
        void Error(string message, Exception ex = null);
        void Debug(string message);
    }

    /// <summary>
    /// File-based logger implementation
    /// </summary>
    public class FileLogger : ILogger
    {
        private readonly string _logDirectory;
        private static readonly object _lockObject = new object();

        public FileLogger(string logDirectory)
        {
            _logDirectory = logDirectory;

            if (!Directory.Exists(_logDirectory))
            {
                Directory.CreateDirectory(_logDirectory);
            }
        }

        /// <summary>
        /// Log info message
        /// </summary>
        public void Info(string message)
        {
            Log("INFO", message);
        }

        /// <summary>
        /// Log warning message
        /// </summary>
        public void Warn(string message)
        {
            Log("WARN", message);
        }

        /// <summary>
        /// Log error message with optional exception
        /// </summary>
        public void Error(string message, Exception ex = null)
        {
            var fullMessage = ex != null
                ? $"{message}\n{FormatException(ex)}"
                : message;

            Log("ERROR", fullMessage);
        }

        /// <summary>
        /// Log debug message
        /// </summary>
        public void Debug(string message)
        {
            Log("DEBUG", message);
        }

        /// <summary>
        /// Write log message to file
        /// </summary>
        private void Log(string level, string message)
        {
            try
            {
                lock (_lockObject)
                {
                    var logFileName = Path.Combine(
                        _logDirectory,
                        $"log_{DateTime.UtcNow:yyyy-MM-dd}.txt"
                    );

                    var logMessage = new StringBuilder();
                    logMessage.AppendLine($"[{DateTime.UtcNow:yyyy-MM-dd HH:mm:ss.fff}] [{level}] {message}");

                    File.AppendAllText(logFileName, logMessage.ToString(), Encoding.UTF8);
                }
            }
            catch
            {
                // Silently fail if logging fails
            }
        }

        /// <summary>
        /// Format exception for logging
        /// </summary>
        private string FormatException(Exception ex)
        {
            var sb = new StringBuilder();
            var currentException = ex;
            var depth = 0;

            while (currentException != null && depth < 5)
            {
                sb.AppendLine($"Exception {(depth > 0 ? depth.ToString() : "")}:");
                sb.AppendLine($"  Type: {currentException.GetType().FullName}");
                sb.AppendLine($"  Message: {currentException.Message}");
                sb.AppendLine($"  StackTrace: {currentException.StackTrace}");

                currentException = currentException.InnerException;
                depth++;
            }

            return sb.ToString();
        }
    }

    /// <summary>
    /// Console logger for development
    /// </summary>
    public class ConsoleLogger : ILogger
    {
        public void Info(string message) => Console.WriteLine($"[INFO] {message}");
        public void Warn(string message) => Console.WriteLine($"[WARN] {message}");
        public void Error(string message, Exception ex = null) =>
            Console.WriteLine($"[ERROR] {message}\n{ex}");
        public void Debug(string message) => Console.WriteLine($"[DEBUG] {message}");
    }
}
