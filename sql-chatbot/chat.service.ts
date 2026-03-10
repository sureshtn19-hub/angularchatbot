import { Injectable } from '@angular/core';
import { HttpClient, HttpErrorResponse } from '@angular/common/http';
import { Observable, throwError } from 'rxjs';
import { catchError, timeout } from 'rxjs/operators';
import { environment } from '../../environments/environment';

/**
 * API Response interface matching .NET API structure
 */
export interface ApiResponse<T> {
  success: boolean;
  data: T;
  error?: {
    message: string;
    code?: string;
  };
  timestamp: string;
}

/**
 * Query request interface
 */
export interface QueryRequest {
  naturalLanguageQuery: string;
  databaseType?: string;
}

/**
 * Query response interface
 */
export interface QueryResponse {
  summary: string;
  hasTable: boolean;
  tableData?: {
    columns: string[];
    rows: any[];
    count: number;
    executionTime?: number;
  };
  sqlQuery?: string; // For debugging/transparency
}

@Injectable({
  providedIn: 'root'
})
export class ChatService {
  private apiUrl = environment.apiUrl || 'https://localhost:44300/api';
  private readonly REQUEST_TIMEOUT = 30000; // 30 seconds

  constructor(private http: HttpClient) {}

  /**
   * Send a natural language query to the API
   * @param query Natural language user query
   * @returns Observable of API response with query results
   */
  sendQuery(query: string): Observable<ApiResponse<QueryResponse>> {
    const request: QueryRequest = {
      naturalLanguageQuery: query,
      databaseType: 'Oracle'
    };

    return this.http.post<ApiResponse<QueryResponse>>(
      `${this.apiUrl}/chat/query`,
      request,
      {
        headers: {
          'Content-Type': 'application/json'
        }
      }
    ).pipe(
      timeout(this.REQUEST_TIMEOUT),
      catchError(this.handleError)
    );
  }

  /**
   * Check API health/connectivity
   */
  checkHealth(): Observable<any> {
    return this.http.get(`${this.apiUrl}/health`).pipe(
      timeout(5000),
      catchError(this.handleError)
    );
  }

  /**
   * Get available tables/schemas for context
   */
  getAvailableTables(): Observable<ApiResponse<any>> {
    return this.http.get<ApiResponse<any>>(
      `${this.apiUrl}/database/tables`
    ).pipe(
      timeout(this.REQUEST_TIMEOUT),
      catchError(this.handleError)
    );
  }

  /**
   * Get sample data from a specific table
   */
  getTableSample(tableName: string, limit: number = 10): Observable<ApiResponse<any>> {
    return this.http.get<ApiResponse<any>>(
      `${this.apiUrl}/database/tables/${tableName}/sample?limit=${limit}`
    ).pipe(
      timeout(this.REQUEST_TIMEOUT),
      catchError(this.handleError)
    );
  }

  /**
   * Execute a raw SQL query (for advanced users/debugging)
   */
  executeSqlQuery(sqlQuery: string): Observable<ApiResponse<QueryResponse>> {
    const request = {
      sqlQuery,
      databaseType: 'Oracle'
    };

    return this.http.post<ApiResponse<QueryResponse>>(
      `${this.apiUrl}/database/execute`,
      request
    ).pipe(
      timeout(this.REQUEST_TIMEOUT),
      catchError(this.handleError)
    );
  }

  /**
   * Handle HTTP errors gracefully
   */
  private handleError(error: HttpErrorResponse) {
    let errorMessage = 'An unknown error occurred';

    if (error.error instanceof ErrorEvent) {
      // Client-side error
      errorMessage = `Error: ${error.error.message}`;
    } else {
      // Server-side error
      if (error.status === 0) {
        errorMessage = 'Unable to connect to the server. Please check your connection.';
      } else if (error.status === 400) {
        errorMessage = error.error?.error?.message || 'Invalid request. Please check your input.';
      } else if (error.status === 401) {
        errorMessage = 'Unauthorized. Please log in.';
      } else if (error.status === 403) {
        errorMessage = 'Forbidden. You do not have permission to access this resource.';
      } else if (error.status === 404) {
        errorMessage = 'Resource not found.';
      } else if (error.status === 500) {
        errorMessage = 'Server error. Please try again later.';
      } else if (error.status === 504) {
        errorMessage = 'Gateway timeout. The request took too long.';
      } else {
        errorMessage = `Server error: ${error.status} ${error.statusText}`;
      }
    }

    console.error('API Error:', errorMessage, error);
    return throwError(() => new Error(errorMessage));
  }
}
