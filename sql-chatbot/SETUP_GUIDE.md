# SQL Query ChatBot - Setup & Installation Guide

## Architecture Overview

```
┌─────────────────────────────────────────────────────────────┐
│                   Angular 16 Frontend (Chatbot UI)            │
│  - Modern reactive chat interface                            │
│  - Real-time message updates                                 │
│  - Table display and CSV export                             │
└─────────────────────────────┬───────────────────────────────┘
                              │ HTTP/REST API
                              ▼
┌─────────────────────────────────────────────────────────────┐
│         .NET 4.5 ASP.NET Web API (Backend)                  │
│  ┌──────────────────────────────────────────────────────┐   │
│  │ ChatController                                       │   │
│  │ - Handles query requests                             │   │
│  │ - Orchestrates AI and Database services              │   │
│  └──────────────────────────────────────────────────────┘   │
│           │                              │                   │
│           ▼                              ▼                   │
│  ┌──────────────────┐        ┌────────────────────────┐     │
│  │ AI Service       │        │ Database Service       │     │
│  │ (OpenAI GPT-4)   │        │ (Oracle Query Exec)    │     │
│  │ - Transform NL   │        │ - Execute SQL          │     │
│  │  to SQL          │        │ - Format Results       │     │
│  └──────────────────┘        └────────────────────────┘     │
└─────────────────────────────────────────────────────────────┘
                              │
                              ▼
                   ┌──────────────────────┐
                   │  Oracle Database     │
                   │  - Store data        │
                   │  - Execute queries   │
                   └──────────────────────┘
```

---

## ANGULAR 16 FRONTEND SETUP

### Prerequisites
- Node.js 16+ and npm
- Angular CLI 16

### Installation Steps

#### 1. Create Angular Project
```bash
ng new sql-chatbot --routing --style=scss
cd sql-chatbot
ng version
```

#### 2. Install Dependencies
```bash
npm install
npm install @angular/animations @angular/common @angular/forms @angular/http
```

#### 3. File Structure
```
src/
├── app/
│   ├── components/
│   │   └── chat/
│   │       ├── chat.component.ts        (Main component logic)
│   │       ├── chat.component.html      (Template)
│   │       └── chat.component.scss      (Styles)
│   ├── services/
│   │   └── chat.service.ts              (API communication)
│   ├── app.component.ts
│   ├── app.component.html
│   ├── app.module.ts                    (Module configuration)
│   └── environments/
│       ├── environment.ts               (Dev config)
│       └── environment.prod.ts          (Prod config)
├── index.html
├── styles.scss
└── main.ts
```

#### 4. Copy Component Files
Place the following files in the appropriate directories:
- `chat.component.ts` → `src/app/components/chat/`
- `chat.component.html` → `src/app/components/chat/`
- `chat.component.scss` → `src/app/components/chat/`
- `chat.service.ts` → `src/app/services/`
- `app.module.ts` → `src/app/`
- `environment.ts` → `src/environments/`
- `environment.prod.ts` → `src/environments/`

#### 5. Update Global Styles
Edit `src/styles.scss`:
```scss
* {
  margin: 0;
  padding: 0;
  box-sizing: border-box;
}

html, body {
  width: 100%;
  height: 100%;
  font-family: 'Outfit', sans-serif;
  background: #f8fafc;
}
```

#### 6. Update App Component
Edit `src/app/app.component.ts`:
```typescript
import { Component } from '@angular/core';

@Component({
  selector: 'app-root',
  template: '<app-chat></app-chat>',
  styles: []
})
export class AppComponent {}
```

#### 7. Configure API URL
Edit `src/environments/environment.ts`:
```typescript
export const environment = {
  production: false,
  apiUrl: 'https://localhost:44300/api'  // Your .NET API URL
};
```

#### 8. Run Angular App
```bash
ng serve
# Navigate to http://localhost:4200
```

#### 9. Build for Production
```bash
ng build --configuration production
# Output in dist/ folder
```

---

## .NET 4.5 API BACKEND SETUP

### Prerequisites
- Visual Studio 2015 or later
- .NET Framework 4.5 or higher
- Oracle Client libraries
- OpenAI API Key

### Installation Steps

#### 1. Create ASP.NET Web API Project
```
File → New → Project
→ Web → ASP.NET Web Application
→ Select "Web API" template
```

#### 2. Install NuGet Packages
```powershell
# Package Manager Console
Install-Package Newtonsoft.Json -Version 13.0.3
Install-Package Unity -Version 5.11.10
Install-Package Unity.WebApi -Version 5.4.0
Install-Package ODP.NET -Version 21.7.0
```

#### 3. Add Project Files
Copy these files to your project:

**Controllers:**
- `ChatController.cs` → `Controllers/`

**Services:**
- `AiService.cs` → `Services/`
- `OracleDatabaseService.cs` → `Services/`

**Models:**
- `Models.cs` → `Models/`

**Infrastructure:**
- `Logger.cs` → `Infrastructure/`

**Configuration:**
- `WebApiConfig.cs` → `App_Start/`

#### 4. Update Web.config

Add connection string and API keys:

```xml
<configuration>
  <connectionStrings>
    <add name="OracleConnection" 
         connectionString="Data Source=ORCL;User Id=YourUser;Password=YourPassword;" 
         providerName="System.Data.OracleClient" />
  </connectionStrings>

  <appSettings>
    <!-- OpenAI Configuration -->
    <add key="OpenAI:ApiKey" value="sk-your-api-key-here" />
    <add key="OpenAI:ApiUrl" value="https://api.openai.com/v1" />
  </appSettings>

  <system.webServer>
    <httpProtocol>
      <customHeaders>
        <add name="Access-Control-Allow-Origin" value="*" />
        <add name="Access-Control-Allow-Methods" value="GET, POST, PUT, DELETE, OPTIONS" />
        <add name="Access-Control-Allow-Headers" value="Content-Type, Authorization" />
      </customHeaders>
    </httpProtocol>
  </system.webServer>
</configuration>
```

#### 5. Update Global.asax

```csharp
protected void Application_Start()
{
    GlobalConfiguration.Configure(WebApiConfig.Register);
}
```

#### 6. Configure CORS (if needed)
In `WebApiConfig.cs`, CORS is already enabled for all origins. For production, update:

```csharp
var cors = new EnableCorsAttribute(
    origins: "https://yourdomain.com",  // Specify your Angular domain
    headers: "*",
    methods: "*"
);
```

#### 7. Build and Run

```
Build → Build Solution
Debug → Start Debugging (F5)
```

API will be available at: `https://localhost:44300/api`

---

## ORACLE DATABASE SETUP

### Create Test Tables

```sql
-- Create Employees Table
CREATE TABLE EMPLOYEES (
    EMPLOYEE_ID NUMBER PRIMARY KEY,
    FIRST_NAME VARCHAR2(50),
    LAST_NAME VARCHAR2(50),
    EMAIL VARCHAR2(100),
    PHONE_NUMBER VARCHAR2(20),
    HIRE_DATE DATE,
    SALARY NUMBER(8,2),
    DEPARTMENT_ID NUMBER
);

-- Create Departments Table
CREATE TABLE DEPARTMENTS (
    DEPARTMENT_ID NUMBER PRIMARY KEY,
    DEPARTMENT_NAME VARCHAR2(100),
    LOCATION VARCHAR2(100)
);

-- Create Sales Table
CREATE TABLE SALES (
    SALE_ID NUMBER PRIMARY KEY,
    EMPLOYEE_ID NUMBER,
    SALE_DATE DATE,
    AMOUNT NUMBER(10,2),
    PRODUCT VARCHAR2(100)
);

-- Insert Sample Data
INSERT INTO EMPLOYEES VALUES (1, 'John', 'Doe', 'john.doe@company.com', '555-0101', SYSDATE, 60000, 10);
INSERT INTO EMPLOYEES VALUES (2, 'Jane', 'Smith', 'jane.smith@company.com', '555-0102', SYSDATE, 65000, 20);
INSERT INTO EMPLOYEES VALUES (3, 'Bob', 'Johnson', 'bob.johnson@company.com', '555-0103', SYSDATE, 55000, 10);

INSERT INTO DEPARTMENTS VALUES (10, 'Sales', 'New York');
INSERT INTO DEPARTMENTS VALUES (20, 'Marketing', 'Los Angeles');

INSERT INTO SALES VALUES (1, 1, SYSDATE, 5000, 'Product A');
INSERT INTO SALES VALUES (2, 2, SYSDATE, 7500, 'Product B');
INSERT INTO SALES VALUES (3, 1, SYSDATE-1, 3000, 'Product C');

COMMIT;
```

---

## OPENAI API CONFIGURATION

### Get OpenAI API Key

1. Go to https://platform.openai.com/api-keys
2. Sign in or create account
3. Create new API key
4. Copy and save securely

### Add to Web.config

```xml
<appSettings>
  <add key="OpenAI:ApiKey" value="sk-proj-YOUR-KEY-HERE" />
  <add key="OpenAI:ApiUrl" value="https://api.openai.com/v1" />
</appSettings>
```

### Cost Considerations

- GPT-4: ~$0.03 per 1K tokens
- GPT-3.5-turbo: ~$0.005 per 1K tokens (faster, cheaper)

To use GPT-3.5-turbo instead (cheaper):
In `AiService.cs`, change:
```csharp
model = "gpt-3.5-turbo"  // Instead of "gpt-4"
```

---

## ENVIRONMENT VARIABLES (Recommended for Production)

### Angular

Create `.env` file:
```
NG_APP_API_URL=https://api.yourdomain.com/api
```

In `environment.prod.ts`:
```typescript
export const environment = {
  production: true,
  apiUrl: process.env['NG_APP_API_URL']
};
```

### .NET

Use User Secrets for development:
```powershell
dotnet user-secrets set "OpenAI:ApiKey" "sk-your-key"
dotnet user-secrets set "ConnectionStrings:OracleConnection" "your-connection-string"
```

---

## TESTING

### Test Angular App

```bash
# Run unit tests
ng test

# Run E2E tests
ng e2e
```

### Test .NET API

```powershell
# In Visual Studio
Test → Run All Tests
```

### Test Full Flow

1. Start Angular: `ng serve`
2. Start .NET API: Press F5 in Visual Studio
3. Open browser: http://localhost:4200
4. Type query: "List all employees"
5. Check browser console for API calls
6. Verify results display in table

---

## DEPLOYMENT

### Deploy Angular to Cloud

#### Option 1: Azure Static Web Apps
```bash
ng build --configuration production
# Upload dist/ folder to Azure Static Web Apps
```

#### Option 2: AWS S3 + CloudFront
```bash
ng build --configuration production
aws s3 sync dist/ s3://your-bucket-name/
```

#### Option 3: Netlify
```bash
npm install -g netlify-cli
netlify deploy --prod --dir=dist/sql-chatbot
```

### Deploy .NET API to Cloud

#### Option 1: Azure App Service
```
Right-click project → Publish
→ Select "Azure App Service"
→ Follow wizard
```

#### Option 2: AWS EC2
1. Publish as self-contained:
```powershell
dotnet publish -c Release -o ./publish
```
2. Upload to EC2
3. Set up IIS

---

## TROUBLESHOOTING

### Angular Issues

**CORS Error:**
- Check API URL in environment files
- Verify .NET API CORS configuration

**Service Not Found:**
- Ensure providers array in app.module.ts
- Check imports

**Styling Issues:**
- Clear browser cache
- Run `ng serve` with `--poll` flag

### .NET API Issues

**Connection String Error:**
- Verify Oracle client is installed
- Test connection in SQL Developer
- Check connection string format

**OpenAI API Error:**
- Verify API key is valid
- Check API rate limits
- Ensure account has credits

**CORS Error:**
- Add origin to EnableCorsAttribute
- Check headers configuration

---

## SECURITY BEST PRACTICES

1. **API Key Management**
   - Never commit API keys to git
   - Use environment variables
   - Rotate keys regularly

2. **SQL Injection Prevention**
   - Validate all user inputs
   - Use parameterized queries (done in AI service)
   - Limit SQL to SELECT only

3. **Authentication**
   - Add JWT authentication to API
   - Implement role-based access
   - Secure API endpoints

4. **HTTPS**
   - Always use HTTPS in production
   - Install SSL certificate
   - Redirect HTTP to HTTPS

---

## PERFORMANCE OPTIMIZATION

1. **Caching**
   - Cache database schema
   - Cache frequently asked queries
   - Implement response caching

2. **Pagination**
   - Limit initial results to 100 rows
   - Implement "Load More" functionality
   - Use database-level pagination

3. **API Optimization**
   - Implement query timeout (30 seconds)
   - Limit concurrent requests
   - Monitor API performance

---

## MONITORING & LOGGING

1. **Enable Logging**
   - Check logs in `logs/` directory
   - Monitor API response times
   - Track query generation errors

2. **Error Tracking**
   - Implement Application Insights
   - Monitor error rates
   - Alert on failures

---

## SUPPORT & RESOURCES

- Angular Documentation: https://angular.io/docs
- .NET Documentation: https://learn.microsoft.com/en-us/dotnet/
- Oracle Database: https://www.oracle.com/database/
- OpenAI API: https://platform.openai.com/docs
