# PowerShell script to add enhancements to index.html
$htmlFile = "index_enhanced.html"
$content = Get-Content $htmlFile -Raw -Encoding UTF8

# 1. Add styles for new features before closing </style> tag
$newStyles = @'

    /* ENHANCEMENTS: Make KPI cards clickable */
    .kpi-card {
      cursor: pointer;
      transition: all 0.3s ease;
    }
    .kpi-card:hover {
      transform: translateY(-4px);
      box-shadow: 0 12px 40px rgba(0, 0, 0, 0.4);
      border-color: var(--kpi-color);
    }

    /* ENHANCEMENTS: Modal for ticket popups */
    #ticketModal {
      display: none;
      position: fixed;
      top: 0;
      left: 0;
      width: 100%;
      height: 100%;
      background: rgba(3, 7, 18, 0.9);
      backdrop-filter: blur(10px);
      z-index: 10000;
      justify-content: center;
      align-items: center;
    }
    #ticketModal.active {
      display: flex;
    }
    .modal-content {
      background: var(--glass-surface);
      backdrop-filter: blur(20px);
      border: 1px solid var(--glass-border);
      border-radius: 20px;
      max-width: 900px;
      width: 90%;
      max-height: 80vh;
      display: flex;
      flex-direction: column;
      box-shadow: 0 20px 60px rgba(0, 0, 0, 0.5);
    }
    .modal-header {
      padding: 24px;
      border-bottom: 1px solid var(--glass-border);
      display: flex;
      justify-content: space-between;
      align-items: center;
    }
    .modal-title {
      font-size: 20px;
      font-weight: 700;
      color: var(--text-main);
      display: flex;
      align-items: center;
      gap: 12px;
    }
    .modal-close {
      background: rgba(255, 255, 255, 0.05);
      border: 1px solid var(--glass-border);
      border-radius: 10px;
      width: 36px;
      height: 36px;
      display: flex;
      align-items: center;
      justify-content: center;
      cursor: pointer;
      color: var(--text-muted);
      transition: all 0.2s;
    }
    .modal-close:hover {
      background: rgba(255, 255, 255, 0.1);
      color: var(--text-main);
    }
    .modal-body {
      padding: 24px;
      overflow-y: auto;
      flex: 1;
    }
    .modal-ticket {
      background: rgba(255, 255, 255, 0.03);
      border: 1px solid var(--glass-border);
      border-radius: 12px;
      padding: 16px;
      margin-bottom: 12px;
      cursor: pointer;
      transition: all 0.2s;
    }
    .modal-ticket:hover {
      background: rgba(255, 255, 255, 0.06);
      border-color: var(--accent-primary);
      transform: translateX(4px);
    }
    .modal-ticket-header {
      display: flex;
      justify-content: space-between;
      align-items: start;
      margin-bottom: 8px;
    }
    .modal-ticket-id {
      font-family: 'Courier New', monospace;
      font-weight: bold;
      color: var(--accent-primary);
      font-size: 14px;
    }
    .modal-ticket-subject {
      font-weight: 600;
      color: var(--text-main);
      margin-bottom: 8px;
    }
    .modal-ticket-meta {
      display: flex;
      gap: 16px;
      font-size: 13px;
      color: var(--text-muted);
    }

    /* ENHANCEMENTS: Date picker styling */
    input[type="date"].btn {
      padding: 10px 16px;
      border-radius: 10px;
      border: 1px solid var(--glass-border);
      background: rgba(255, 255, 255, 0.03);
      color: #fff;
      font-weight: 600;
      font-size: 13px;
      cursor: pointer;
      min-width: 180px;
    }
    input[type="date"].btn:hover {
      background: rgba(255, 255, 255, 0.08);
    }
    input[type="date"].btn::-webkit-calendar-picker-indicator {
      filter: invert(1);
      cursor: pointer;
    }

    /* ENHANCEMENTS: Table column filters */
    .column-filter {
      margin-left: 8px;
      cursor: pointer;
      color: var(--text-muted);
      font-size: 11px;
      transition: color 0.2s;
    }
    .column-filter:hover {
      color: var(--accent-primary);
    }
    .column-filter.active {
      color: var(--accent-primary);
    }
    .filter-dropdown {
      position: absolute;
      top: 100%;
      left: 0;
      background: #1f2937;
      border: 1px solid var(--glass-border);
      border-radius: 10px;
      box-shadow: 0 10px 40px rgba(0, 0, 0, 0.5);
      z-index: 1000;
      min-width: 200px;
      max-height: 300px;
      overflow-y: auto;
      display: none;
      margin-top: 4px;
    }
    .filter-dropdown.active {
      display: block;
    }
    .filter-option {
      padding: 10px 16px;
      cursor: pointer;
      color: #d1d5db;
      transition: background 0.2s;
      font-size: 13px;
    }
    .filter-option:hover {
      background: var(--accent-primary);
      color: #fff;
    }
    .filter-option.selected {
      background: rgba(99, 102, 241, 0.2);
    }
    .filter-clear {
      padding: 10px 16px;
      border-top: 1px solid var(--glass-border);
      color: var(--accent-primary);
      cursor: pointer;
      font-weight: 600;
      text-align: center;
      font-size: 13px;
    }
    .filter-clear:hover {
      background: rgba(99, 102, 241, 0.1);
    }

    /* ENHANCEMENTS: Showstopper indicator */
    .showstopper-indicator {
      color: var(--col-danger);
      font-weight: 800;
      margin-left: 2px;
    }
'@

$content = $content -replace '</style>', "$newStyles`n  </style>"

# 2. Add modal HTML before closing </body> tag
$modalHTML = @'

  <!-- ENHANCEMENTS: Ticket Modal -->
  <div id="ticketModal">
    <div class="modal-content">
      <div class="modal-header">
        <div class="modal-title">
          <i class="fa-solid fa-list"></i>
          <span id="modalTitleText">Tickets</span>
        </div>
        <div class="modal-close" onclick="closeTicketModal()">
          <i class="fa-solid fa-times"></i>
        </div>
      </div>
      <div class="modal-body" id="modalBody"></div>
    </div>
  </div>
'@

$content = $content -replace '</body>', "$modalHTML`n</body>"

# 3. Replace Export PDF button with date picker
$content = $content -replace '<button id="exportPdf"[^>]*>.*?</button>', '<input type="date" id="datePicker" class="btn" title="Filter by date">'

# Save the modified content
[System.IO.File]::WriteAllText("$PWD\index_enhanced.html", $content, [System.Text.UTF8Encoding]::new($false))

Write-Host "✅ Step 1: HTML structure enhanced"
