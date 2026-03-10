import { Component, OnInit, ViewChild, ElementRef, AfterViewChecked } from '@angular/core';
import { FormControl, Validators } from '@angular/forms';
import { ChatService } from './services/chat.service';
import { trigger, transition, style, animate } from '@angular/animations';

interface Message {
  id: string;
  text: string;
  sender: 'user' | 'bot';
  timestamp: Date;
  type: 'text' | 'table' | 'error';
  tableData?: TableResponse;
  isLoading?: boolean;
}

interface TableResponse {
  columns: string[];
  rows: any[];
  count: number;
  executionTime?: number;
}

@Component({
  selector: 'app-chat',
  templateUrl: './chat.component.html',
  styleUrls: ['./chat.component.scss'],
  animations: [
    trigger('messageEnter', [
      transition(':enter', [
        style({ opacity: 0, transform: 'translateY(10px)' }),
        animate('300ms ease-out', style({ opacity: 1, transform: 'translateY(0)' }))
      ])
    ]),
    trigger('tableEnter', [
      transition(':enter', [
        style({ opacity: 0, transform: 'scaleY(0.95)' }),
        animate('400ms cubic-bezier(0.34, 1.56, 0.64, 1)', style({ opacity: 1, transform: 'scaleY(1)' }))
      ])
    ])
  ]
})
export class ChatComponent implements OnInit, AfterViewChecked {
  @ViewChild('messagesContainer', { static: false }) private messagesContainer!: ElementRef;

  messages: Message[] = [];
  messageControl = new FormControl('', [Validators.required]);
  isLoading = false;
  isChatActive = false;
  private shouldScroll = false;

  constructor(private chatService: ChatService) {}

  ngOnInit(): void {
    this.loadWelcomeMessage();
  }

  ngAfterViewChecked(): void {
    if (this.shouldScroll) {
      this.scrollToBottom();
      this.shouldScroll = false;
    }
  }

  sendMessage(): void {
    if (!this.messageControl.valid || this.isLoading) {
      return;
    }

    const userMessage = this.messageControl.value?.trim();
    if (!userMessage) {
      return;
    }

    // Add user message
    this.addMessage(userMessage, 'user', 'text');
    this.messageControl.reset();
    this.isChatActive = true;
    this.isLoading = true;
    this.shouldScroll = true;

    // Add loading indicator
    const loadingId = this.generateId();
    this.messages.push({
      id: loadingId,
      text: '',
      sender: 'bot',
      timestamp: new Date(),
      type: 'text',
      isLoading: true
    });

    // Call API
    this.chatService.sendQuery(userMessage).subscribe({
      next: (response: any) => {
        // Remove loading indicator
        this.messages = this.messages.filter(m => m.id !== loadingId);

        if (response.success) {
          if (response.data.hasTable) {
            // Add table response
            this.addTableMessage(response.data.tableData, response.data.summary);
          } else {
            // Add text response
            this.addMessage(response.data.summary, 'bot', 'text');
          }
        } else {
          this.addMessage(
            `Error: ${response.error?.message || 'Failed to process query'}`,
            'bot',
            'error'
          );
        }

        this.isLoading = false;
        this.shouldScroll = true;
      },
      error: (error) => {
        // Remove loading indicator
        this.messages = this.messages.filter(m => m.id !== loadingId);
        this.addMessage(
          `Connection error: ${error.message || 'Unable to reach the server'}`,
          'bot',
          'error'
        );
        this.isLoading = false;
        this.shouldScroll = true;
      }
    });
  }

  private addMessage(text: string, sender: 'user' | 'bot', type: 'text' | 'error'): void {
    this.messages.push({
      id: this.generateId(),
      text,
      sender,
      timestamp: new Date(),
      type
    });
    this.shouldScroll = true;
  }

  private addTableMessage(tableData: TableResponse, summary: string): void {
    this.messages.push({
      id: this.generateId(),
      text: summary,
      sender: 'bot',
      timestamp: new Date(),
      type: 'table',
      tableData
    });
  }

  private loadWelcomeMessage(): void {
    this.messages.push({
      id: this.generateId(),
      text: 'Welcome to SQL Query Assistant! I can help you query your Oracle database using natural language. Just ask me anything about your data.',
      sender: 'bot',
      timestamp: new Date(),
      type: 'text'
    });
  }

  private scrollToBottom(): void {
    try {
      setTimeout(() => {
        if (this.messagesContainer) {
          this.messagesContainer.nativeElement.scrollTop =
            this.messagesContainer.nativeElement.scrollHeight;
        }
      }, 0);
    } catch (e) {
      console.error('Scroll error:', e);
    }
  }

  private generateId(): string {
    return `msg_${Date.now()}_${Math.random().toString(36).substr(2, 9)}`;
  }

  formatTime(date: Date): string {
    return date.toLocaleTimeString('en-US', { hour: '2-digit', minute: '2-digit' });
  }

  getVisibleRows(rows: any[], maxRows: number = 5): any[] {
    return rows.slice(0, maxRows);
  }

  hasMoreRows(rows: any[], maxRows: number = 5): boolean {
    return rows.length > maxRows;
  }

  getHiddenRowCount(rows: any[], maxRows: number = 5): number {
    return rows.length - maxRows;
  }

  exportAsCSV(tableData: TableResponse): void {
    const headers = tableData.columns.join(',');
    const rows = tableData.rows.map(row =>
      tableData.columns.map(col => {
        const value = row[col];
        const stringValue = String(value ?? '');
        return stringValue.includes(',') ? `"${stringValue}"` : stringValue;
      }).join(',')
    );
    const csv = [headers, ...rows].join('\n');

    const blob = new Blob([csv], { type: 'text/csv' });
    const url = window.URL.createObjectURL(blob);
    const link = document.createElement('a');
    link.href = url;
    link.download = `query_results_${Date.now()}.csv`;
    link.click();
    window.URL.revokeObjectURL(url);
  }
}
