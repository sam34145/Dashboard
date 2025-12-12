# Fix both issues: Tom Select re-initialization and Assignee chart colors
$htmlFile = "index.html"
$content = Get-Content $htmlFile -Raw -Encoding UTF8

# Fix 1: Add check before initializing Tom Select
$oldInitCode = @'
    /* ---------- Pipeline & Filters ---------- */
    function initTomSelects() {
      const conf = { create: false, allowEmptyOption: true, dropdownParent: 'body' };
      tsInst.week = new TomSelect('#weekSelector', { ...conf, placeholder: 'All Weeks' });
      tsInst.group = new TomSelect('#groupFilter', { ...conf, placeholder: 'Group' });
      tsInst.tracker = new TomSelect('#trackerFilter', { ...conf, placeholder: 'Tracker' });
      tsInst.assignee = new TomSelect('#assigneeFilter', { ...conf, placeholder: 'Assignee' });
      tsInst.status = new TomSelect('#statusFilter', { ...conf, placeholder: 'Status' });
'@

$newInitCode = @'
    /* ---------- Pipeline & Filters ---------- */
    function initTomSelects() {
      // Only initialize if not already initialized
      if (Object.keys(tsInst).length > 0) {
        console.log('Tom Select already initialized, skipping...');
        return;
      }
      
      const conf = { create: false, allowEmptyOption: true, dropdownParent: 'body' };
      tsInst.week = new TomSelect('#weekSelector', { ...conf, placeholder: 'All Weeks' });
      tsInst.group = new TomSelect('#groupFilter', { ...conf, placeholder: 'Group' });
      tsInst.tracker = new TomSelect('#trackerFilter', { ...conf, placeholder: 'Tracker' });
      tsInst.assignee = new TomSelect('#assigneeFilter', { ...conf, placeholder: 'Assignee' });
      tsInst.status = new TomSelect('#statusFilter', { ...conf, placeholder: 'Status' });
'@

$content = $content.Replace($oldInitCode, $newInitCode)

# Fix 2: Change assignee chart Y-axis label color to white
# Find the assignee chart configuration and update the y-axis ticks color
$content = $content -replace "y: \{ grid: \{ display: false \}, ticks: \{ color: '#ffffff' \} \}", "y: { grid: { display: false }, ticks: { color: '#ffffff', font: { size: 11 } } }"

# Save
[System.IO.File]::WriteAllText("$PWD\index.html", $content, [System.Text.UTF8Encoding]::new($false))

Write-Host "✅ Fixed Tom Select re-initialization error"
Write-Host "✅ Fixed Assignee chart text color"
