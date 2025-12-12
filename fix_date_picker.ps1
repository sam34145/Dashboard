# Fix date picker filtering issue
$htmlFile = "index.html"
$content = Get-Content $htmlFile -Raw -Encoding UTF8

# Replace the setupDatePicker function with a fixed version that includes logging and proper filtering
$oldDatePickerCode = @'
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
'@

$newDatePickerCode = @'
    function setupDatePicker() {
      const datePicker = document.getElementById('datePicker');
      if (datePicker) {
        console.log('✅ Date picker event listener attached');
        datePicker.addEventListener('change', function() {
          console.log('📅 Date picker changed to:', this.value);
          
          if (!this.value) {
            console.log('⚪ No date selected, showing all tickets');
            renderTable(currentViewIssues);
            return;
          }
          
          const selectedDate = new Date(this.value + 'T00:00:00');
          console.log('📅 Filtering for date:', selectedDate.toDateString());
          console.log('📊 Total tickets before filter:', currentViewIssues.length);
          
          const filtered = currentViewIssues.filter(issue => {
            const dueDate = issue.due_date ? new Date(issue.due_date + 'T00:00:00') : null;
            const createdDate = issue.created_on ? new Date(issue.created_on) : null;
            
            // Check due date
            if (dueDate) {
              const dueDateStr = dueDate.toISOString().split('T')[0];
              const selectedDateStr = selectedDate.toISOString().split('T')[0];
              if (dueDateStr === selectedDateStr) {
                console.log('✅ Match found (due date):', issue.id, issue.subject);
                return true;
              }
            }
            
            // Check created date
            if (createdDate) {
              const createdDateStr = createdDate.toISOString().split('T')[0];
              const selectedDateStr = selectedDate.toISOString().split('T')[0];
              if (createdDateStr === selectedDateStr) {
                console.log('✅ Match found (created date):', issue.id, issue.subject);
                return true;
              }
            }
            
            return false;
          });
          
          console.log('📊 Filtered tickets count:', filtered.length);
          renderTable(filtered);
        });
      } else {
        console.warn('⚠️ Date picker not found!');
      }
    }
'@

$content = $content.Replace($oldDatePickerCode, $newDatePickerCode)

# Save
[System.IO.File]::WriteAllText("$PWD\index.html", $content, [System.Text.UTF8Encoding]::new($false))

Write-Host "✅ Enhanced date picker with logging and fixed date comparison"
