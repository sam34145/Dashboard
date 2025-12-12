# PowerShell script to add JavaScript enhancements
$htmlFile = "index_enhanced.html"
$content = Get-Content $htmlFile -Raw -Encoding UTF8

# Find the boot() function call and add enhancements before it
$jsEnhancements = @'

    /* ========== ENHANCEMENTS: New Features ========== */

    // Enhanced status badge that shows actual status + (S) for showstoppers
    function getStatusBadgeEnhanced(issue) {
      const status = issue.status?.name || '';
      const priority = issue.priority?.name || '';
      const isShowstopper = priority === 'Showstopper';
      
      let badgeClass = 'badge';
      const statusLower = status.toLowerCase();
      
      if (statusLower === 'new') badgeClass += ' new';
      else if (statusLower.includes('progress')) badgeClass += ' progress';
      else if (statusLower === 'delivered') badgeClass += ' delivered';
      else if (statusLower === 'closed') badgeClass += ' closed';
      else if (statusLower === 'parked' || statusLower === 'dropped') badgeClass += ' badge';
      
      const showstopperSuffix = isShowstopper ? '<span class="showstopper-indicator">(S)</span>' : '';
      
      return `<span class="${badgeClass}">${escapeHtml(status)}${showstopperSuffix}</span>`;
    }

    // Modal functions
    function openTicketModal(title, tickets) {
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
    }

    function closeTicketModal() {
      document.getElementById('ticketModal').classList.remove('active');
    }

    // Close modal on background click
    document.addEventListener('click', function(e) {
      if (e.target.id === 'ticketModal') {
        closeTicketModal();
      }
    });

    // Table filters
    let tableFilters = {
      status: new Set(),
      assignee: new Set(),
      group: new Set()
    };

    function addTableFilters() {
      const thead = document.querySelector('#issuesTable thead tr');
      const headers = thead.querySelectorAll('th');
      
      headers.forEach((th, index) => {
        const text = th.textContent.trim();
        if (text === 'Status' || text === 'Assignee' || text === 'Group') {
          const filterType = text.toLowerCase();
          th.style.position = 'relative';
          th.innerHTML = `${text} <i class="fa-solid fa-filter column-filter" data-filter="${filterType}"></i>`;
          
          const dropdown = document.createElement('div');
          dropdown.className = 'filter-dropdown';
          dropdown.id = `filter-${filterType}`;
          th.appendChild(dropdown);
          
          th.querySelector('.column-filter').addEventListener('click', function(e) {
            e.stopPropagation();
            toggleFilterDropdown(filterType);
          });
        }
      });
      
      document.addEventListener('click', function(e) {
        if (!e.target.closest('.filter-dropdown') && !e.target.classList.contains('column-filter')) {
          document.querySelectorAll('.filter-dropdown').forEach(dd => dd.classList.remove('active'));
        }
      });
    }

    function toggleFilterDropdown(filterType) {
      const dropdown = document.getElementById(`filter-${filterType}`);
      const isActive = dropdown.classList.contains('active');
      
      document.querySelectorAll('.filter-dropdown').forEach(dd => dd.classList.remove('active'));
      
      if (!isActive) {
        populateFilterDropdown(filterType, dropdown);
        dropdown.classList.add('active');
      }
    }

    function populateFilterDropdown(filterType, dropdown) {
      const values = new Set();
      
      currentViewIssues.forEach(issue => {
        let value = '';
        if (filterType === 'status') value = issue.status?.name || '';
        else if (filterType === 'assignee') value = issue.assigned_to?.name || 'Unassigned';
        else if (filterType === 'group') value = getCustomField(issue, 'Group') || 'Unassigned';
        if (value) values.add(value);
      });
      
      let html = '';
      [...values].sort().forEach(value => {
        const selected = tableFilters[filterType].has(value) ? 'selected' : '';
        html += `<div class="filter-option ${selected}" onclick="toggleTableFilter('${filterType}', '${escapeHtml(value).replace(/'/g, "\\'")}')">${escapeHtml(value)}</div>`;
      });
      
      html += `<div class="filter-clear" onclick="clearTableFilter('${filterType}')">Clear Filter</div>`;
      dropdown.innerHTML = html;
    }

    function toggleTableFilter(filterType, value) {
      if (tableFilters[filterType].has(value)) {
        tableFilters[filterType].delete(value);
      } else {
        tableFilters[filterType].add(value);
      }
      
      applyTableFilters();
      const icon = document.querySelector(`.column-filter[data-filter="${filterType}"]`);
      if (tableFilters[filterType].size > 0) icon.classList.add('active');
      else icon.classList.remove('active');
      
      populateFilterDropdown(filterType, document.getElementById(`filter-${filterType}`));
    }

    function clearTableFilter(filterType) {
      tableFilters[filterType].clear();
      applyTableFilters();
      document.querySelector(`.column-filter[data-filter="${filterType}"]`).classList.remove('active');
      document.getElementById(`filter-${filterType}`).classList.remove('active');
    }

    function applyTableFilters() {
      const tbody = document.querySelector('#issuesTable tbody');
      const rows = tbody.querySelectorAll('tr');
      
      rows.forEach(row => {
        const cells = row.querySelectorAll('td');
        let show = true;
        
        if (tableFilters.status.size > 0) {
          const statusText = cells[3]?.textContent.trim().replace('(S)', '').trim() || '';
          if (![...tableFilters.status].some(f => statusText.includes(f))) show = false;
        }
        
        if (tableFilters.assignee.size > 0) {
          const assigneeText = cells[2]?.textContent.trim() || 'Unassigned';
          if (!tableFilters.assignee.has(assigneeText)) show = false;
        }
        
        if (tableFilters.group.size > 0) {
          const groupText = cells[4]?.textContent.trim() || 'Unassigned';
          if (!tableFilters.group.has(groupText)) show = false;
        }
        
        row.style.display = show ? '' : 'none';
      });
    }

    // Date picker functionality
    function setupDatePicker() {
      const datePicker = document.getElementById('datePicker');
      if (datePicker) {
        datePicker.addEventListener('change', function() {
          if (!this.value) {
            renderTable(currentViewIssues);
            return;
          }
          
          const selectedDate = new Date(this.value);
          const filtered = currentViewIssues.filter(issue => {
            const dueDate = issue.due_date ? new Date(issue.due_date) : null;
            const createdDate = issue.created_on ? new Date(issue.created_on) : null;
            
            if (dueDate && dueDate.toDateString() === selectedDate.toDateString()) return true;
            if (createdDate && createdDate.toDateString() === selectedDate.toDateString()) return true;
            return false;
          });
          
          renderTable(filtered);
        });
      }
    }

    // Make KPI cards clickable
    function makeKPICardsClickable() {
      document.querySelectorAll('.kpi-card').forEach((card, index) => {
        card.addEventListener('click', function() {
          const label = card.querySelector('.kpi-label').textContent.trim().toUpperCase();
          let title = '';
          let tickets = [];
          
          if (label.includes('TOTAL')) {
            title = 'All Tickets';
            tickets = currentViewIssues;
          } else if (label.includes('NEW')) {
            title = 'New Tickets';
            tickets = currentViewIssues.filter(i => i.status?.name === 'New');
          } else if (label.includes('DELIVERED')) {
            title = 'Delivered Tickets';
            tickets = currentViewIssues.filter(i => i.status?.name === 'Delivered');
          } else if (label.includes('CLOSED')) {
            title = 'Closed Tickets';
            tickets = currentViewIssues.filter(i => i.status?.name === 'Closed');
          } else if (label.includes('SHOWSTOPPER')) {
            title = 'Showstopper Tickets';
            tickets = currentViewIssues.filter(i => i.priority?.name === 'Showstopper');
          }
          
          openTicketModal(title, tickets);
        });
      });
    }

    // Initialize all enhancements
    function initEnhancements() {
      addTableFilters();
      setupDatePicker();
      makeKPICardsClickable();
      console.log('✅ Dashboard enhancements loaded successfully!');
    }

    /* ========== END ENHANCEMENTS ========== */

'@

# Insert before boot() call
$content = $content -replace '(\s+)boot\(\);', "$jsEnhancements`n`$1boot();`n`$1// Initialize enhancements after boot completes`n`$1setTimeout(initEnhancements, 500);"

# Also update the renderTable function to use enhanced status badges
$content = $content -replace 'getStatusBadge\(sName, pName\)', 'getStatusBadgeEnhanced(issue)'

# Save
[System.IO.File]::WriteAllText("$PWD\index_enhanced.html", $content, [System.Text.UTF8Encoding]::new($false))

Write-Host "✅ Step 2: JavaScript enhancements added"
