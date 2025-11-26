param([string]$ApiUrl = "https://code-saver.bdixmanager.workers.dev")

Clear-Host
Write-Host "╔══════════════════════════════════════╗" -ForegroundColor Cyan
Write-Host "║       FileLogger - View Files        ║" -ForegroundColor Cyan
Write-Host "║       Display Code Content           ║" -ForegroundColor Cyan
Write-Host "╚══════════════════════════════════════╝" -ForegroundColor Cyan
Write-Host ""

Write-Host "🔐 Login to Code Saver" -ForegroundColor Yellow
Write-Host ""

$username = Read-Host "Username"
$password = Read-Host "Password" -AsSecureString
$plainPassword = [Runtime.InteropServices.Marshal]::PtrToStringAuto([Runtime.InteropServices.Marshal]::SecureStringToCoTaskMemUnicode($password))

try {
    $loginBody = @{
        username = $username
        password = $plainPassword
    } | ConvertTo-Json
    
    $response = Invoke-RestMethod -Uri "$ApiUrl/api/auth/login" `
        -Method Post `
        -Headers @{ "Content-Type" = "application/json" } `
        -Body $loginBody `
        -ErrorAction Stop
    
    if ($response.success) {
        Write-Host "✅ Login successful!" -ForegroundColor Green
        Start-Sleep -Seconds 1
        $token = $response.token
    }
    else {
        Write-Host "❌ Login failed: $($response.error)" -ForegroundColor Red
        exit
    }
}
catch {
    Write-Host "❌ Connection error: $_" -ForegroundColor Red
    exit
}

# Get files
Clear-Host
Write-Host "╔══════════════════════════════════════╗" -ForegroundColor Cyan
Write-Host "║       FileLogger - View Files        ║" -ForegroundColor Cyan
Write-Host "╚══════════════════════════════════════╝" -ForegroundColor Cyan
Write-Host ""
Write-Host "📁 Fetching your saved files..." -ForegroundColor Yellow

try {
    $response = Invoke-RestMethod -Uri "$ApiUrl/api/files" `
        -Method Get `
        -Headers @{ 
            "Authorization" = "Bearer $token"
            "Content-Type" = "application/json"
        } `
        -ErrorAction Stop
    
    if ($response.success -and $response.files.Count -gt 0) {
        $files = $response.files
    }
    else {
        Write-Host "❌ No files found" -ForegroundColor Red
        exit
    }
}
catch {
    Write-Host "❌ Error fetching files: $_" -ForegroundColor Red
    exit
}

# Main loop
while ($true) {
    Clear-Host
    Write-Host "╔══════════════════════════════════════╗" -ForegroundColor Cyan
    Write-Host "║       FileLogger - View Files        ║" -ForegroundColor Cyan
    Write-Host "╚══════════════════════════════════════╝" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "📋 Select a file to view:" -ForegroundColor Yellow
    Write-Host ""
    
    for ($i = 0; $i -lt $files.Count; $i++) {
        $file = $files[$i]
        $lines = ($file.content -split "`n").Count
        Write-Host "  [$($i + 1)] $($file.filename) ($lines lines)" -ForegroundColor Cyan
    }
    
    Write-Host "  [0] View all files" -ForegroundColor Green
    Write-Host ""
    $selection = Read-Host "Enter number"
    $index = [int]$selection
    
    if ($index -eq 0) {
        # View all files
        Clear-Host
        Write-Host "════════════════════════════════════════" -ForegroundColor Cyan
        Write-Host "All Files" -ForegroundColor Yellow
        Write-Host "════════════════════════════════════════" -ForegroundColor Cyan
        Write-Host ""
        
        foreach ($file in $files) {
            Write-Host "════════════════════════════════════════" -ForegroundColor Cyan
            Write-Host "File: $($file.filename)" -ForegroundColor Yellow
            Write-Host "════════════════════════════════════════" -ForegroundColor Cyan
            Write-Host ""
            Write-Host $file.content
            Write-Host ""
        }
    }
    elseif ($index -lt 1 -or $index -gt $files.Count) {
        Write-Host "❌ Invalid selection" -ForegroundColor Red
        Start-Sleep -Seconds 2
        continue
    }
    else {
        $selectedFile = $files[$index - 1]
        
        # Display file content
        Clear-Host
        Write-Host "════════════════════════════════════════" -ForegroundColor Cyan
        Write-Host "File: $($selectedFile.filename)" -ForegroundColor Yellow
        Write-Host "════════════════════════════════════════" -ForegroundColor Cyan
        Write-Host ""
        
        Write-Host $selectedFile.content
    }
    
    Write-Host ""
    Write-Host "════════════════════════════════════════" -ForegroundColor Cyan
    Write-Host ""
    
    $continue = Read-Host "View another file? (y/n)"
    if ($continue -ne "y" -and $continue -ne "Y") {
        Write-Host "Goodbye!" -ForegroundColor Cyan
        break
    }
}
