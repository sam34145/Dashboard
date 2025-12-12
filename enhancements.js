/* Dashboard Enhancements Script */
/* This script adds: 
   1. Clickable KPI cards with modal popups
   2. Date picker functionality
   3. Excel-style table column filters
   4. Fixed showstopper status display
   5. Improved chart colors
*/

// =============================================================================
// 1. ADD STYLES FOR NEW FEATURES
// =============================================================================
const enhancementStyles = `
/* Make KPI cards clickable */
.kpi-card {
  cursor: pointer;
  transition: all 0.3s ease;
}

.kpi-card:hover {
  transform: translateY(-4px);
  box-shadow: 0 12px 40px rgba(0, 0, 0, 0.4);
  border-color: var(--kpi-color);
}

/* Modal Overlay */
#ticketModal {
  display: none;
  position: fixed;
  top: 0;
  left: 0;
  width: 100%;
  height: 100%;
  background: rgba(3, 7, 18, 0.85);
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

/* Date Picker Styling */
#datePickerInput {
  padding: 10px 16px;
  border-radius: 10px;
  border: 1px solid var(--glass-border);
  background: rgba(255, 255, 255, 0.03);
  color: #fff;
  font-weight: 600;
  font-size: 13px;
  cursor: pointer;
  transition: all 0.2s;
  min-width: 180px;
}

#datePickerInput:hover {
  background: rgba(255, 255, 255, 0.08);
}

#datePickerInput::-webkit-calendar-picker-indicator {
  filter: invert(1);
  cursor: pointer;
}

/* Table Column Filter Icons */
th {
  position: relative;
}

.column-filter-icon {
  margin-left: 8px;
  cursor: pointer;
  color: var(--text-muted);
  font-size: 12px;
  transition: color 0.2s;
}

.column-filter-icon:hover {
  color: var(--accent-primary);
}

.column-filter-icon.active {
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
}

.filter-dropdown.active {
  display: block;
}

.filter-option {
  padding: 10px 16px;
  cursor: pointer;
  color: #d1d5db;
  transition: background 0.2s;
  display: flex;
  align-items: center;
  gap: 8px;
}

.filter-option:hover {
  background: var(--accent-primary);
  color: #fff;
}

.filter-option input[type="checkbox"] {
  margin: 0;
}

.filter-clear {
  padding: 10px 16px;
  border-top: 1px solid var(--glass-border);
  color: var(--accent-primary);
  cursor: pointer;
  font-weight: 600;
  text-align: center;
}

.filter-clear:hover {
  background: rgba(99, 102, 241, 0.1);
}

/* Showstopper indicator in status badge */
.showstopper-indicator {
  color: var(--col-danger);
  font-weight: 800;
  margin-left: 2px;
}
`;

// Inject styles
const styleSheet = document.createElement('style');
styleSheet.textContent = enhancementStyles;
document.head.appendChild(styleSheet);

// =============================================================================
// 2. CREATE MODAL HTML
// =============================================================================
const modalHTML = `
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
    <div class="modal-body" id="modalBody">
      <!-- Tickets will be inserted here -->
    </div>
  </div>
</div>
`;

// Inject modal at the end of body
document.body.insertAdjacentHTML('beforeend', modalHTML);

// =============================================================================
// 3. MODAL FUNCTIONS
// =============================================================================

window.openTicketModal = function (title, tickets) {
    const modal = document.getElementById('ticketModal');
    const modalTitle = document.getElementById('modalTitleText');
    const modalBody = document.getElementById('modalBody');

    modalTitle.textContent = title;

    if (tickets.length === 0) {
        modalBody.innerHTML = '<div style="text-align:center;color:var(--text-muted);padding:40px;">No tickets found</div>';
    } else {
        modalBody.innerHTML = tickets.map(ticket => `
      <div class="modal-ticket" onclick="window.open('${BASE_URL}/issues/${ticket.id}', '_blank')">
        <div class="modal-ticket-header">
          <span class="modal-ticket-id">#${ticket.id}</span>
          ${getStatusBadgeEnhanced(ticket)}
        </div>
        <div class="modal-ticket-subject">${escapeHtml(ticket.subject)}</div>
        <div class="modal-ticket-meta">
          <span><i class="fa-solid fa-user"></i> ${ticket.assigned_to ? escapeHtml(ticket.assigned_to.name) : 'Unassigned'}</span>
          <span><i class="fa-solid fa-users"></i> ${escapeHtml(getCustomField(ticket, 'Group') || '-')}</span>
          <span><i class="fa-solid fa-tag"></i> ${ticket.tracker ? escapeHtml(ticket.tracker.name) : '-'}</span>
        </div>
      </div>
    `).join('');
    }

    modal.classList.add('active');
};

window.closeTicketModal = function () {
    document.getElementById('ticketModal').classList.remove('active');
};

// Close modal on background click
document.addEventListener('click', function (e) {
    if (e.target.id === 'ticketModal') {
        closeTicketModal();
    }
});

// =============================================================================
// 4. ENHANCED STATUS BADGE FUNCTION (Fixed Showstopper Logic)
// =============================================================================

window.getStatusBadgeEnhanced = function (ticket) {
    const status = ticket.status?.name || '';
    const priority = ticket.priority?.name || '';
    const isShowstopper = priority === 'Showstopper';

    let badgeClass = 'badge';
    const statusLower = status.toLowerCase();

    if (statusLower === 'new') badgeClass += ' new';
    else if (statusLower.includes('progress')) badgeClass += ' progress';
    else if (statusLower === 'delivered') badgeClass += ' delivered';
    else if (statusLower === 'closed') badgeClass += ' closed';
    else if (statusLower === 'parked') badgeClass += ' badge';
    else if (statusLower === 'dropped') badgeClass += ' badge';

    const showstopperSuffix = isShowstopper ? '<span class="showstopper-indicator">(S)</span>' : '';

    return `<span class="${badgeClass}">${escapeHtml(status)}${showstopperSuffix}</span>`;
};

// Override the existing getStatusBadge function
window.originalGetStatusBadge = window.getStatusBadge;
window.getStatusBadge = window.getStatusBadgeEnhanced;

// =============================================================================
// 5. MAKE KPI CARDS CLICKABLE
// =============================================================================

function addKPIClickHandlers() {
    // Get all KPI cards
    const kpiCards = document.querySelectorAll('.kpi-card');

    kpiCards.forEach((card, index) => {
        card.addEventListener('click', function () {
            let filteredTickets = [];
            let title = '';

            // Determine which KPI was clicked based on its data or position
            const kpiLabel = card.querySelector('.kpi-label').textContent.trim().toUpperCase();

            if (kpiLabel.includes('TOTAL')) {
                title = 'All Tickets';
                filteredTickets = currentViewIssues;
            } else if (kpiLabel.includes('NEW')) {
                title = 'New Tickets';
                filteredTickets = currentViewIssues.filter(i => i.status?.name === 'New');
            } else if (kpiLabel.includes('DELIVERED')) {
                title = 'Delivered Tickets';
                filteredTickets = currentViewIssues.filter(i => i.status?.name === 'Delivered');
            } else if (kpiLabel.includes('CLOSED')) {
                title = 'Closed Tickets';
                filteredTickets = currentViewIssues.filter(i => i.status?.name === 'Closed');
            } else if (kpiLabel.includes('SHOWSTOPPER')) {
                title = 'Showstopper Tickets';
                filteredTickets = currentViewIssues.filter(i => i.priority?.name === 'Showstopper');
            }

            openTicketModal(title, filteredTickets);
        });
    });
}

// =============================================================================
// 6. ADD DATE PICKER
// =============================================================================

function addDatePicker() {
    // Find the Export PDF button and replace it with date picker
    const exportPdfBtn = document.getElementById('exportPdf');
    if (exportPdfBtn) {
        const datePickerHTML = `
      <input type="date" id="datePickerInput" class="btn" placeholder="Select Date" />
    `;
        exportPdfBtn.outerHTML = datePickerHTML;

        // Add event listener for date selection
        setTimeout(() => {
            const datePicker = document.getElementById('datePickerInput');
            if (datePicker) {
                datePicker.addEventListener('change', function () {
                    filterByDate(this.value);
                });
            }
        }, 100);
    }
}

function filterByDate(dateStr) {
    if (!dateStr) {
        // If no date selected, show all current view issues
        renderTable(currentViewIssues);
        return;
    }

    const selectedDate = new Date(dateStr);
    const dateFiltered = currentViewIssues.filter(issue => {
        // Check both due_date and created_on
        const dueDate = issue.due_date ? new Date(issue.due_date) : null;
        const createdDate = issue.created_on ? new Date(issue.created_on) : null;

        if (dueDate && dueDate.toDateString() === selectedDate.toDateString()) return true;
        if (createdDate && createdDate.toDateString() === selectedDate.toDateString()) return true;

        return false;
    });

    renderTable(dateFiltered);
}

// =============================================================================
// 7. ADD TABLE COLUMN FILTERS
// =============================================================================

let tableFilters = {
    status: [],
    assignee: [],
    group: []
};

function addTableColumnFilters() {
    const table = document.getElementById('issuesTable');
    const thead = table.querySelector('thead tr');
    const headers = thead.querySelectorAll('th');

    // Add filter icons to Status, Assignee, and Group columns
    headers.forEach((th, index) => {
        const headerText = th.textContent.trim();

        if (headerText === 'Status' || headerText === 'Assignee' || headerText === 'Group') {
            const filterType = headerText.toLowerCase();
            th.innerHTML += ` <i class="fa-solid fa-filter column-filter-icon" data-filter="${filterType}"></i>`;
            th.style.position = 'relative';

            // Create filter dropdown
            const dropdown = document.createElement('div');
            dropdown.className = 'filter-dropdown';
            dropdown.id = `filter-${filterType}`;
            th.appendChild(dropdown);
        }
    });

    // Add click handlers for filter icons
    document.querySelectorAll('.column-filter-icon').forEach(icon => {
        icon.addEventListener('click', function (e) {
            e.stopPropagation();
            const filterType = this.getAttribute('data-filter');
            toggleFilterDropdown(filterType);
        });
    });

    // Close dropdowns when clicking outside
    document.addEventListener('click', function (e) {
        if (!e.target.closest('.filter-dropdown') && !e.target.classList.contains('column-filter-icon')) {
            document.querySelectorAll('.filter-dropdown').forEach(dd => dd.classList.remove('active'));
        }
    });
}

function toggleFilterDropdown(filterType) {
    const dropdown = document.getElementById(`filter-${filterType}`);
    const isActive = dropdown.classList.contains('active');

    // Close all dropdowns
    document.querySelectorAll('.filter-dropdown').forEach(dd => dd.classList.remove('active'));

    if (!isActive) {
        // Populate and show this dropdown
        populateFilterDropdown(filterType, dropdown);
        dropdown.classList.add('active');
    }
}

function populateFilterDropdown(filterType, dropdown) {
    const values = new Set();

    // Collect unique values from current view
    currentViewIssues.forEach(issue => {
        let value = '';
        if (filterType === 'status') {
            value = issue.status?.name || '';
        } else if (filterType === 'assignee') {
            value = issue.assigned_to?.name || 'Unassigned';
        } else if (filterType === 'group') {
            value = getCustomField(issue, 'Group') || 'Unassigned';
        }
        if (value) values.add(value);
    });

    // Build filter options
    let html = '';
    [...values].sort().forEach(value => {
        const checked = tableFilters[filterType].includes(value) ? 'checked' : '';
        html += `
      <div class="filter-option">
        <input type="checkbox" ${checked} onchange="updateTableFilter('${filterType}', '${escapeHtml(value)}', this.checked)">
        <span>${escapeHtml(value)}</span>
      </div>
    `;
    });

    html += `<div class="filter-clear" onclick="clearTableFilter('${filterType}')">Clear Filter</div>`;

    dropdown.innerHTML = html;
}

window.updateTableFilter = function (filterType, value, checked) {
    if (checked) {
        if (!tableFilters[filterType].includes(value)) {
            tableFilters[filterType].push(value);
        }
    } else {
        tableFilters[filterType] = tableFilters[filterType].filter(v => v !== value);
    }

    applyTableFilters();
    updateFilterIcon(filterType);
};

window.clearTableFilter = function (filterType) {
    tableFilters[filterType] = [];
    applyTableFilters();
    updateFilterIcon(filterType);
    document.getElementById(`filter-${filterType}`).classList.remove('active');
};

function updateFilterIcon(filterType) {
    const icon = document.querySelector(`.column-filter-icon[data-filter="${filterType}"]`);
    if (tableFilters[filterType].length > 0) {
        icon.classList.add('active');
    } else {
        icon.classList.remove('active');
    }
}

function applyTableFilters() {
    const tbody = document.querySelector('#issuesTable tbody');
    const rows = tbody.querySelectorAll('tr');

    rows.forEach(row => {
        const cells = row.querySelectorAll('td');
        let show = true;

        // Check status filter
        if (tableFilters.status.length > 0) {
            const statusText = cells[3]?.textContent.trim().replace('(S)', '').trim() || '';
            if (!tableFilters.status.some(f => statusText.includes(f))) {
                show = false;
            }
        }

        // Check assignee filter
        if (tableFilters.assignee.length > 0) {
            const assigneeText = cells[2]?.textContent.trim() || 'Unassigned';
            if (!tableFilters.assignee.includes(assigneeText)) {
                show = false;
            }
        }

        // Check group filter
        if (tableFilters.group.length > 0) {
            const groupText = cells[4]?.textContent.trim() || 'Unassigned';
            if (!tableFilters.group.includes(groupText)) {
                show = false;
            }
        }

        row.style.display = show ? '' : 'none';
    });
}

// =============================================================================
// 8. INITIALIZE ENHANCEMENTS
// =============================================================================

// Wait for the page to be fully loaded
function initializeEnhancements() {
    console.log('🎨 Initializing dashboard enhancements...');

    // Add KPI click handlers
    addKPIClickHandlers();
    console.log('✅ KPI cards are now clickable');

    // Add date picker
    addDatePicker();
    console.log('✅ Date picker added');

    // Add table column filters
    addTableColumnFilters();
    console.log('✅ Table column filters added');

    // Re-render table with enhanced status badges
    if (typeof currentViewIssues !== 'undefined' && currentViewIssues.length > 0) {
        renderTable(currentViewIssues);
        console.log('✅ Table re-rendered with enhanced status badges');
    }

    console.log('🎉 All enhancements loaded successfully!');
}

// Run enhancements after a short delay to ensure everything is loaded
setTimeout(initializeEnhancements, 1000);
