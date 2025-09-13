# Windows SSH Management Script
# Functions: Detect, Install, Configure, Start/Stop SSH Service

param(
    [Parameter(Mandatory=$false)]
    [ValidateSet("check", "install", "start", "stop", "config", "help")]
    [string]$Action = "help",
    
    [Parameter(Mandatory=$false)]
    [int]$Port = 22
)

# Check if running with administrator privileges
function Test-Administrator {
    $currentUser = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($currentUser)
    return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

# Check SSH service status
function Test-SSHService {
    Write-Host "Checking SSH service status..." -ForegroundColor Yellow
    
    # Check if OpenSSH Server is installed
    $sshServer = Get-WindowsCapability -Online | Where-Object Name -like 'OpenSSH.Server*'
    $sshClient = Get-WindowsCapability -Online | Where-Object Name -like 'OpenSSH.Client*'
    
    Write-Host "`n=== SSH Service Status ===" -ForegroundColor Cyan
    Write-Host "OpenSSH Client: " -NoNewline
    if ($sshClient.State -eq "Installed") {
        Write-Host "Installed" -ForegroundColor Green
    } else {
        Write-Host "Not Installed" -ForegroundColor Red
    }
    
    Write-Host "OpenSSH Server: " -NoNewline
    if ($sshServer.State -eq "Installed") {
        Write-Host "Installed" -ForegroundColor Green
        
        # Check service status
        $service = Get-Service -Name sshd -ErrorAction SilentlyContinue
        if ($service) {
            Write-Host "SSH Service Status: " -NoNewline
            if ($service.Status -eq "Running") {
                Write-Host "Running" -ForegroundColor Green
            } else {
                Write-Host $service.Status -ForegroundColor Yellow
            }
            Write-Host "Startup Type: $($service.StartType)" -ForegroundColor White
        }
        
        # Check current port configuration
        $configPath = "$env:ProgramData\ssh\sshd_config"
        if (Test-Path $configPath) {
            $portLine = Get-Content $configPath | Where-Object { $_ -match "^Port\s+(\d+)" }
            if ($portLine) {
                $currentPort = ($portLine -split "\s+")[1]
                Write-Host "Current SSH Port: $currentPort" -ForegroundColor White
            } else {
                Write-Host "Current SSH Port: 22 (default)" -ForegroundColor White
            }
        }
    } else {
        Write-Host "Not Installed" -ForegroundColor Red
    }
}

# Install SSH service
function Install-SSHService {
    Write-Host "Installing OpenSSH service..." -ForegroundColor Yellow
    
    try {
        # Install OpenSSH Client and Server
        Add-WindowsCapability -Online -Name OpenSSH.Client~~~~0.0.1.0
        Add-WindowsCapability -Online -Name OpenSSH.Server~~~~0.0.1.0
        
        Write-Host "OpenSSH installation completed!" -ForegroundColor Green
        
        # Start and set to automatic startup
        Start-Service sshd
        Set-Service -Name sshd -StartupType 'Automatic'
        
        # Confirm firewall rules
        if (!(Get-NetFirewallRule -Name "OpenSSH-Server-In-TCP" -ErrorAction SilentlyContinue)) {
            New-NetFirewallRule -Name 'OpenSSH-Server-In-TCP' -DisplayName 'OpenSSH Server (sshd)' -Enabled True -Direction Inbound -Protocol TCP -Action Allow -LocalPort 22
            Write-Host "Added SSH firewall rule (port 22)" -ForegroundColor Green
        }
        
        Write-Host "SSH service started and set to automatic startup" -ForegroundColor Green
        
    } catch {
        Write-Host "Installation failed: $($_.Exception.Message)" -ForegroundColor Red
    }
}

# Start SSH service
function Start-SSHService {
    Write-Host "Starting SSH service..." -ForegroundColor Yellow
    
    try {
        Start-Service sshd
        Set-Service -Name sshd -StartupType 'Automatic'
        Write-Host "SSH service started" -ForegroundColor Green
    } catch {
        Write-Host "Start failed: $($_.Exception.Message)" -ForegroundColor Red
    }
}

# Stop SSH service
function Stop-SSHService {
    Write-Host "Stopping SSH service..." -ForegroundColor Yellow
    
    try {
        Stop-Service sshd
        Set-Service -Name sshd -StartupType 'Manual'
        Write-Host "SSH service stopped" -ForegroundColor Green
    } catch {
        Write-Host "Stop failed: $($_.Exception.Message)" -ForegroundColor Red
    }
}

# Configure SSH port
function Set-SSHPort {
    param([int]$NewPort)
    
    Write-Host "Configuring SSH port to: $NewPort" -ForegroundColor Yellow
    
    $configPath = "$env:ProgramData\ssh\sshd_config"
    
    try {
        # Backup original config file
        if (Test-Path $configPath) {
            Copy-Item $configPath "$configPath.backup.$(Get-Date -Format 'yyyyMMdd_HHmmss')"
            Write-Host "Backed up original config file" -ForegroundColor Green
        }
        
        # Read config file
        $config = Get-Content $configPath -ErrorAction SilentlyContinue
        if (!$config) {
            $config = @()
        }
        
        # Update or add port configuration
        $portFound = $false
        for ($i = 0; $i -lt $config.Length; $i++) {
            if ($config[$i] -match "^#?Port\s+") {
                $config[$i] = "Port $NewPort"
                $portFound = $true
                break
            }
        }
        
        if (!$portFound) {
            $config = @("Port $NewPort") + $config
        }
        
        # Write config file
        $config | Set-Content $configPath
        Write-Host "SSH port configured to: $NewPort" -ForegroundColor Green
        
        # Update firewall rules
        Update-FirewallRule -Port $NewPort
        
        # Restart SSH service
        Write-Host "Restarting SSH service to apply new configuration..." -ForegroundColor Yellow
        Restart-Service sshd
        Write-Host "SSH service restarted" -ForegroundColor Green
        
    } catch {
        Write-Host "Configuration failed: $($_.Exception.Message)" -ForegroundColor Red
    }
}

# Update firewall rules
function Update-FirewallRule {
    param([int]$Port)
    
    Write-Host "Updating firewall rules..." -ForegroundColor Yellow
    
    try {
        # Remove old SSH firewall rules
        Get-NetFirewallRule -DisplayName "*SSH*" -ErrorAction SilentlyContinue | Remove-NetFirewallRule
        
        # Add new firewall rule
        New-NetFirewallRule -Name "OpenSSH-Server-In-TCP-$Port" -DisplayName "OpenSSH Server (Port $Port)" -Enabled True -Direction Inbound -Protocol TCP -Action Allow -LocalPort $Port
        Write-Host "Added firewall rule for port: $Port" -ForegroundColor Green
        
    } catch {
        Write-Host "Firewall rule update failed: $($_.Exception.Message)" -ForegroundColor Red
    }
}

# Show help information
function Show-Help {
    Write-Host "`n=== Windows SSH Management Script ===" -ForegroundColor Cyan
    Write-Host "Usage: .\ssh_manager_en.ps1 -Action <action> [-Port <port_number>]" -ForegroundColor White
    Write-Host "`nAvailable actions:" -ForegroundColor Yellow
    Write-Host "  check    - Check SSH service status" -ForegroundColor White
    Write-Host "  install  - Install SSH service" -ForegroundColor White
    Write-Host "  start    - Start SSH service" -ForegroundColor White
    Write-Host "  stop     - Stop SSH service" -ForegroundColor White
    Write-Host "  config   - Configure SSH port (requires -Port parameter)" -ForegroundColor White
    Write-Host "  help     - Show this help information" -ForegroundColor White
    Write-Host "`nExamples:" -ForegroundColor Yellow
    Write-Host "  .\ssh_manager_en.ps1 -Action check" -ForegroundColor Gray
    Write-Host "  .\ssh_manager_en.ps1 -Action install" -ForegroundColor Gray
    Write-Host "  .\ssh_manager_en.ps1 -Action config -Port 2222" -ForegroundColor Gray
    Write-Host "  .\ssh_manager_en.ps1 -Action start" -ForegroundColor Gray
    Write-Host "  .\ssh_manager_en.ps1 -Action stop" -ForegroundColor Gray
}

# Main program
function Main {
    Write-Host "Windows SSH Management Script" -ForegroundColor Cyan
    Write-Host "=============================" -ForegroundColor Cyan
    
    # Check administrator privileges
    if (-not (Test-Administrator)) {
        Write-Host "ERROR: This script requires administrator privileges!" -ForegroundColor Red
        Write-Host "Please run PowerShell as administrator and execute this script again." -ForegroundColor Yellow
        exit 1
    }
    
    switch ($Action.ToLower()) {
        "check" {
            Test-SSHService
        }
        "install" {
            Install-SSHService
        }
        "start" {
            Start-SSHService
        }
        "stop" {
            Stop-SSHService
        }
        "config" {
            if ($Port -eq 22 -and $PSBoundParameters.ContainsKey('Port') -eq $false) {
                Write-Host "ERROR: Port parameter required when configuring port" -ForegroundColor Red
                Write-Host "Example: .\ssh_manager_en.ps1 -Action config -Port 2222" -ForegroundColor Yellow
            } else {
                Set-SSHPort -NewPort $Port
            }
        }
        "help" {
            Show-Help
        }
        default {
            Show-Help
        }
    }
}

# Execute main program
Main
