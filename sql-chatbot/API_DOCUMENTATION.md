# SQL Query ChatBot - API Documentation

## Base URL

```
Development: https://localhost:44300/api
Production:  https://api.yourdomain.com/api
```

---

## Endpoints

### 1. Send Query

**Endpoint:** `POST /chat/query`

**Description:** Convert natural language query to SQL and return results

**Request Body:**
```json
{
  "naturalLanguageQuery": "Show me all employees with salary greater than 50000",
  "databaseType": "Oracle",
  "sessionId": "optional-session-id"
}
```

**Response (Success):**
```json
{
  "success": true,
  "data": {
    "summary": "Found 5 records matching your query.",
    "hasTable": true,
    "sqlQuery": "SELECT * FROM EMPLOYEES WHERE SALARY > 50000",
    "tableData": {
      "columns": ["EMPLOYEE_ID", "FIRST_NAME", "LAST_NAME", "SALARY"],
      "rows": [
        {
          "EMPLOYEE_ID": 1,
          "FIRST_NAME": "John",
          "LAST_NAME": "Doe",
          "SALARY": 60000
        },
        {
          "EMPLOYEE_ID": 2,
          "FIRST_NAME": "Jane",
          "LAST_NAME": "Smith",
          "SALARY": 65000
        }
      ],
      "count": 5,
      "executionTime": 125
    }
  },
  "timestamp": "2024-01-15T10:30:45.123Z"
}
```

**Response (Error):**
```json
{
  "success": false,
  "error": {
    "message": "Failed to process query",
    "code": "QUERY_ERROR"
  },
  "timestamp": "2024-01-15T10:30:45.123Z"
}
```

**Status Codes:**
- `200 OK` - Query processed successfully
- `400 Bad Request` - Invalid query or parameters
- `500 Internal Server Error` - Server error

---

### 2. Get Available Tables

**Endpoint:** `GET /database/tables`

**Description:** Retrieve list of available tables and their schema

**Response:**
```json
{
  "success": true,
  "data": {
    "tables": [
      {
        "tableName": "EMPLOYEES",
        "columns": [
          {
            "columnName": "EMPLOYEE_ID",
            "dataType": "NUMBER"
          },
          {
            "columnName": "FIRST_NAME",
            "dataType": "VARCHAR2"
          },
          {
            "columnName": "SALARY",
            "dataType": "NUMBER"
          }
        ]
      },
      {
        "tableName": "DEPARTMENTS",
        "columns": [
          {
            "columnName": "DEPARTMENT_ID",
            "dataType": "NUMBER"
          },
          {
            "columnName": "DEPARTMENT_NAME",
            "dataType": "VARCHAR2"
          }
        ]
      }
    ]
  },
  "timestamp": "2024-01-15T10:30:45.123Z"
}
```

---

### 3. Get Table Sample

**Endpoint:** `GET /database/tables/{tableName}/sample`

**Query Parameters:**
- `tableName` (required) - Name of the table
- `limit` (optional) - Number of rows to return (default: 10)

**Example:**
```
GET /database/tables/EMPLOYEES/sample?limit=5
```

**Response:**
```json
{
  "success": true,
  "data": {
    "tableName": "EMPLOYEES",
    "columns": ["EMPLOYEE_ID", "FIRST_NAME", "LAST_NAME", "SALARY"],
    "sampleRows": [
      {
        "EMPLOYEE_ID": 1,
        "FIRST_NAME": "John",
        "LAST_NAME": "Doe",
        "SALARY": 60000
      },
      {
        "EMPLOYEE_ID": 2,
        "FIRST_NAME": "Jane",
        "LAST_NAME": "Smith",
        "SALARY": 65000
      }
    ]
  },
  "timestamp": "2024-01-15T10:30:45.123Z"
}
```

---

### 4. Health Check

**Endpoint:** `GET /health`

**Description:** Check API health status

**Response:**
```json
{
  "status": "healthy",
  "timestamp": "2024-01-15T10:30:45.123Z"
}
```

---

## Example Queries

### Example 1: Simple SELECT

**User Query:**
```
"Show me all employees"
```

**Generated SQL:**
```sql
SELECT * FROM EMPLOYEES
```

---

### Example 2: WHERE Clause

**User Query:**
```
"Find all employees in the Sales department with salary greater than 50000"
```

**Generated SQL:**
```sql
SELECT e.* 
FROM EMPLOYEES e
JOIN DEPARTMENTS d ON e.DEPARTMENT_ID = d.DEPARTMENT_ID
WHERE d.DEPARTMENT_NAME = 'Sales' AND e.SALARY > 50000
```

---

### Example 3: Aggregation

**User Query:**
```
"Show total sales by employee"
```

**Generated SQL:**
```sql
SELECT e.FIRST_NAME, e.LAST_NAME, SUM(s.AMOUNT) as TOTAL_SALES
FROM EMPLOYEES e
JOIN SALES s ON e.EMPLOYEE_ID = s.EMPLOYEE_ID
GROUP BY e.EMPLOYEE_ID, e.FIRST_NAME, e.LAST_NAME
ORDER BY TOTAL_SALES DESC
```

---

### Example 4: Date Operations

**User Query:**
```
"Show sales from today"
```

**Generated SQL:**
```sql
SELECT * FROM SALES
WHERE TRUNC(SALE_DATE) = TRUNC(SYSDATE)
```

---

## Error Handling

### Common Errors

**1. Invalid Query Format**
```json
{
  "success": false,
  "error": {
    "message": "Query cannot be empty",
    "code": "VALIDATION_ERROR"
  }
}
```

**2. Database Connection Error**
```json
{
  "success": false,
  "error": {
    "message": "Unable to connect to database",
    "code": "DB_CONNECTION_ERROR"
  }
}
```

**3. SQL Generation Error**
```json
{
  "success": false,
  "error": {
    "message": "Failed to generate SQL from natural language",
    "code": "AI_SERVICE_ERROR"
  }
}
```

**4. Timeout Error**
```json
{
  "success": false,
  "error": {
    "message": "Query execution timeout (30 seconds)",
    "code": "TIMEOUT_ERROR"
  }
}
```

---

## Rate Limiting

- **Default Limit:** 100 requests per minute per IP
- **Burst Limit:** 10 requests per 10 seconds
- **Response Headers:**
  - `X-RateLimit-Limit`: Total limit
  - `X-RateLimit-Remaining`: Requests remaining
  - `X-RateLimit-Reset`: Unix timestamp of reset

---

## Authentication (Optional)

If using JWT authentication:

```bash
curl -X POST https://localhost:44300/api/chat/query \
  -H "Authorization: Bearer YOUR_JWT_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"naturalLanguageQuery":"Show all employees"}'
```

---

## Response Time Metrics

| Operation | Typical Time | Max Time |
|-----------|------------|----------|
| SQL Generation | 2-5 seconds | 10 seconds |
| Query Execution | 1-3 seconds | 30 seconds |
| Total Response | 3-8 seconds | 30 seconds |

---

## Data Types Mapping

| Oracle Type | JSON Representation |
|------------|-------------------|
| NUMBER | number |
| VARCHAR2 | string |
| DATE | string (yyyy-MM-dd HH:mm:ss) |
| TIMESTAMP | string (ISO 8601) |
| CLOB | string |
| BLOB | base64 string |
| BOOLEAN | boolean |

---

## Testing with cURL

### Test Health Endpoint
```bash
curl -X GET https://localhost:44300/api/health
```

### Test Query Endpoint
```bash
curl -X POST https://localhost:44300/api/chat/query \
  -H "Content-Type: application/json" \
  -d '{
    "naturalLanguageQuery": "Show all employees",
    "databaseType": "Oracle"
  }'
```

### Get Available Tables
```bash
curl -X GET https://localhost:44300/api/database/tables
```

---

## WebSocket Support (Future Enhancement)

For real-time query results, consider implementing WebSocket:

```typescript
// Client
const socket = new WebSocket('wss://localhost:44300/api/ws');
socket.send(JSON.stringify({query: "Show all employees"}));
socket.onmessage = (event) => console.log(event.data);
```

---

## Batch Query Support (Future Enhancement)

```json
{
  "queries": [
    "Show all employees",
    "Show all departments",
    "Show top 10 sales"
  ]
}
```

---

## CORS Headers

Allowed origins (configurable):
```
Access-Control-Allow-Origin: *
Access-Control-Allow-Methods: GET, POST, PUT, DELETE, OPTIONS
Access-Control-Allow-Headers: Content-Type, Authorization
```

---

## Changelog

### Version 1.0 (Initial Release)
- Natural language to SQL conversion
- Oracle database support
- Real-time query results
- CSV export functionality

### Future Features
- Multiple database support (SQL Server, MySQL, PostgreSQL)
- Advanced filtering and sorting
- Saved query history
- Query suggestions based on schema
- Performance optimization recommendations
