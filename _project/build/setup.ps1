#requires -PSEdition Core

<#
	.SYNOPSIS
	Tool used for compiling An Sonic the Hedgehog Engine
	.PARAMETER StayOnMenu
	If true, the script does not closes when it completes an action.
	Options: y, yes, true, 1
	.PARAMETER MenuOption
	If set, automatically starts an option from the menu without choosing

	Options: 0 to 5
	.EXAMPLE
	& setup.ps1 -MenuOption 0
	.EXAMPLE
	& setup.ps1 -StayOnMenu yes
	.EXAMPLE
	& setup.ps1 -StayOnMenu yes -MenuOption 3
	.NOTES
	Author: Sunnydev31 (@unrealsunnydev)
	Latest edition: 2026-12-27
#>

param(
	[Parameter()]
	[switch]$StayOnMenu,

	[Parameter()]
	[int]$MenuOption = -1,

	[Parameter()]
	[switch]$Transcript
)

Import-LocalizedData -BindingVariable 'Msg' -BaseDirectory "$PSScriptRoot/locales" -ErrorAction SilentlyContinue
Import-Module -Path (Split-Path $PSScriptRoot -Parent)\util.psm1

# Change the title of the windows
$Host.UI.RawUI.WindowTitle = $Msg['Menu'].Title

if ($Transcript) { Start-Transcript -Path ($PSScriptRoot, 'setup.log') }

$ProjectPath = (Resolve-Path "$PSScriptRoot/../..")
Set-Location $ProjectPath

<#
	.DESCRIPTION
	Function to simulate the "pause" command on Command Prompt on Windows.
	.NOTES
	This function calls "Command Prompt" if you're using Windows.
#>
function Set-Pause {
	if ($IsWindows) {
		Start-Process cmd -ArgumentList "/c", "pause" -NoNewWindow -Wait
	}
	else {
		Write-Host ($Msg.PausePrompt)
		[void][System.Console]::ReadKey($true)
	}
}

<#
	.SYNOPSYS
	Exits the current PowerShell session.
	.DESCRIPTION
	This function exit the current PowerShell section 
	and stops the transcription if available.
#>
function Stop-Session {
	param([Parameter(Position=0)][int]$ExitCode = 0)
	if ($Transcript) { Stop-Transcript }

	exit $ExitCode
}

function Write-Message {
	param(
		[Parameter(Mandatory=$true, Position=0)]
		[string]$Message,
		
		[Parameter(Position=1)]
		[ConsoleColor]$Color = [ConsoleColor]::White
	)

	if (-not $Transcript) {
		Write-Host $Message -ForegroundColor $Color
	}
	else {
		Write-Output $Message
	}
}

# MAIN FUNCTION to call haxelib
$HAXELIB = (Get-Command 'haxelib' -ErrorAction SilentlyContinue)
[bool]$HasHaxelib = $false
if ($null -ne $HAXELIB) {
	$HasHaxelib = $true
}
else {
	Write-Message ($Msg['HaxelibNotFound']) -Color Red
	Stop-Session 1
}

# Path to persist setup options
$ConfigPath = "$PSScriptRoot/setup_config.json"
$obj = @{ }

<#
	.DESCRIPTION
	Function to get a setup configuration

	.PARAMETER Name
	The name of the setting to get

	.OUTPUTS
	Object
#>
function Get-SetupConfig {
	param([Parameter(Mandatory = $true)] [object]$Name)

	try {
		if (Test-Path $ConfigPath) {
			$obj = Get-Content $ConfigPath -Raw | ConvertFrom-Json -ErrorAction Stop
			return $obj[$Name]
		}
	}
	catch {}
}

<#
	.DESCRIPTION
	Function to save a setup configuration

	.PARAMETER Name
	The name of the setting to save
	.PARAMETER Value
	The value of this setting

	.OUTPUTS
	Void
#>
function Set-SetupConfig {
	param(
		[Parameter(Mandatory = $true, Position = 0)]
		[object]$Name,
		
		[Parameter(Mandatory = $true, Position = 1)]
		[object]$Value
	)

	$obj += @{ $Name = $Value }
	try {
		$obj | ConvertTo-Json | Set-Content -Path $ConfigPath -Encoding UTF8
	}
	catch {
		Write-Warning ($Msg['Config'].FailedSave -f $_)
	}
}


<#
	.DESCRIPTION
	Function to start a Windows setup

	.OUTPUTS
	Void
#>
function Set-SetupWindows {
	$filename = 'vs_BuildTools.exe'

	try {
		Invoke-WebRequest -Uri ('https://aka.ms/vs/16/release/{0}' -f $filename) -OutFile $filename
		Write-Message ($Msg['InstallingMSVC'].Prompt)
	}
	catch {
		Write-Warning ($Msg['InstallingMSVC'].ErrorDownload -f $_)
		return
	}

	try {
		if (Test-Path $filename) {
			Start-Process -FilePath $filename -ArgumentList '--add', 'Microsoft.VisualStudio.Component.VC.Tools.x86.x64', '--add', 'Microsoft.VisualStudio.Component.Windows10SDK.19041', '--passive', '--nocache', '--downloadThenInstall' -Wait
			Remove-Item $filename
		}
	}
	catch {
		Write-Message ($Msg['InstallingMSVC'].ErrorPath -f $filename) -Color Red
		Stop-Transcript
	}

	Write-Message ($Msg['Finished'])
	Set-SetupConfig -Name SetupWindows -Value $true
	Set-Pause
	Clear-Host
}

<#
	.DESCRIPTION
	Function to start a Machintosh OS setup

	.NOTES
	This function are disabled by now

	.OUTPUTS
	Custom Exception
#>
function Set-SetupLinux {
	& $HAXELIB @('--never', 'run', 'lime', 'setup', 'linux')
	Set-SetupConfig -Name 'SetupLinux' -Value $true
}

<#
	.DESCRIPTION
	Function to start a Machintosh OS setup

	.NOTES
	This function are disabled by now

	.OUTPUTS
	Custom Exception
#>
function Set-SetupMacOS {
	Write-Message ($Msg['NotAvailable'])
}

<#
	.DESCRIPTION
	Function to start a Windows setup

	.NOTES
	This function only run `haxelib --never run lime setup android`
	And saves a config entry for this.
#>
function Set-SetupAndroid {
	& $HAXELIB @('--never', 'run', 'lime', 'setup', 'android')
	Set-SetupConfig -Name SetupAndroid -Value $true
}

$CompiledHXCPP = Get-SetupConfig -Name CompiledHXCPP
if ($null -eq $CompiledHXCPP) {
	$CompiledHXCPP = $false
}

<#
	.DESCRIPTION
	Function to start a game setup
	Install dependencies and configure lime
#>
function New-GameSetup {
	Write-Message ($Msg['Dependencies'].InstallingDependencies.Default)
	Write-Message ($Msg['Dependencies'].InstallingDependencies.SubText)
	Set-Pause

	& $HAXELIB @('--global', 'install', 'hmm')
	Start-Sleep 2

	Set-Location $ProjectPath
	& $HAXELIB @('--global', 'run', 'hmm', 'setup')
	Start-Sleep 2

	& 'hmm' 'install'
	Set-SetupConfig -Name SetupDone -Value $true

	Start-Sleep 2
	& $HAXELIB @('run', 'lime', 'setup')
	Set-Pause

	Remove-RedundantHaxelibs

	Write-Message $Msg['HXCPP'].Building Red

	try {
		if (-not $CompiledHXCPP) {
			Set-Location ("$ProjectPath/.haxelib/hxcpp/git/tools/hxcpp")
			& 'haxe' 'compile.hxml'
			Start-Sleep 2

			Set-Location $ProjectPath
			Set-SetupConfig -Name CompiledHXCPP -Value $true
		}
	}
	catch { $Msg['HXCPP'].FailedBuild -f $_ }

	Write-Message ($Msg['Finished'])

	if ($StayOnMenu) { Set-Location $PSScriptRoot }
}

<#
	.DESCRIPTION
	Function to remove setup of the game
#>
function Remove-GameSetup {
	Write-Message $Msg['Dependencies'].RemoveSetup.Removing

	<#
		Search in config if setup has done or if ".haxelib" exists
		If true, remove ALL dependencies
	#>
	if (((Get-SetupConfig -Name SetupDone) -eq $true) -or (Test-Path "$ProjectPath/haxelib")) {
		try { & 'hmm' 'clean' }
		catch {
			Write-Message ($Msg['Dependencies'].RemoveSetup.FailedRemove -f $_) -Color Red
			if ($Transcript) { Stop-Transcript }
		}
	}

	if (Test-Path $ConfigPath) {
		Remove-Item $ConfigPath -Force
	}

	Write-Message $Msg['Finished']
}

<#
	.DESCRIPTION
	Function to remove redundant haxelibs
	Removes all versions of a library except the one marked as ".current"

	.OUTPUTS
	Void

	.NOTES
	This function only works if you're using Haxelib portable mode (".haxelib" folder)
#>
function Remove-RedundantHaxelibs {
	if ($HasHaxelib) {
		Write-Message ($Msg['Dependencies'].Redundant.RemoveWarn)

		$libPath = "$ProjectPath/.haxelib"
		if (-not (Test-Path $libPath)) {
			Write-Message ($Msg['Dependencies'].Redundant.FolderNotFound)
			return
		}

		# For each lib...
		Get-ChildItem $libPath | Where-Object { ($_).PSIsContainer } | ForEach-Object {
			$libName = ($_).Name
			$libDir = ($_).FullName
			$currentFile = "$libDir/.current"
			if (Test-Path $currentFile) {
				$currentVersion = (Get-Content $currentFile -Raw).Replace('.', ',')
				Get-ChildItem $libDir | Where-Object { ($_).PSIsContainer -and (($_).Name -ne $currentVersion) } | ForEach-Object {
					try {
						Remove-Item -Recurse -Force ($_).FullName
						Write-Message ($Msg['Dependencies'].Redundant.VersionRemoved -f ($_).Name, $libName)
					}
					catch {
						Write-Message ($Msg['Dependencies'].Redundant.VersionRemoveFailed -f ($_).Name, $libName, $_) -Color Yellow
					}
				}
			}
		}
		Start-Sleep 1

		Write-Message $Msg['Done']
	}
	else {
		Write-Message ($Msg['RemoveFullSetup'].AbortedWithReason -f $Msg['RemoveFullSetup'].ErrorReasons.NotHaxelib) -Color Red
		return
	}
}

function Remove-FullSetup {
	$Confirm = Read-Host ($Msg['RemoveFullSetup'].Confirm -f $Msg['Options'].Yes, $Msg['Options'].No)
	if ($Confirm.ToLower() -ne $Msg['Options'].Yes) {
		Write-Message ($Msg['RemoveFullSetup'].Aborted)
		return
	}

	Remove-GameSetup

	# This function also remove game builds!
	if (Get-SetupConfig -Name SetupWindows) {
		Write-Message ($Msg['RemoveFullSetup'].PlatformWarn.Windows)
		& $HAXELIB @('run', 'lime', 'clean', 'windows')
	}

	if (Get-SetupConfig -Name SetupAndroid) {
		Write-Message ($Msg['RemoveFullSetup'].PlatformWarn.Android)
		& $HAXELIB @('run', 'lime', 'clean', 'android')
	}
}

do {
	[int]$NUM_OPTIONS = 7

	Write-Message ('===== {0} =====' -f $Msg['Menu'].Title)
	for ($i = 0; $i -lt ($NUM_OPTIONS + 1); $i++) {
		$text = ""
		if (($i -in ('0', '4', '5', '6')) -and (-not $HasHaxelib)) {
			$text = $Msg['Menu'].NotAvailable
		}
		else {
			$text = $Msg['Menu'].Options[$i]
		}

		Write-Message ('[{0}] {1}' -f ($i), $text)
		continue
	}
	Write-Message "`n"

	if ($null -ne $MenuOption -and $MenuOption -ne -1) {
		$MenuOptionNow = $MenuOption
	}
	else {
		$MenuOptionNow = Read-Host ($Msg['Menu'].Prompt -f 0, $NUM_OPTIONS)
	}

	switch ($MenuOptionNow) {
		'0' { if ($HasHaxelib) { New-GameSetup } }
		'1' { if ($IsWindows) { Set-SetupWindows } else { Write-Message ($Msg['Menu'].ErrorOS) Red } }
		'2' { if ($IsMacOS) { Set-SetupMacOS } else { Write-Message ($Msg['Menu'].ErrorOS) Red } }
		'3' { Set-SetupAndroid }
		'4' { if ($HasHaxelib) { Remove-GameSetup } }
		'5' { if ($HasHaxelib) { Remove-FullSetup } }
		'6' { if ($HasHaxelib) { Remove-RedundantHaxelibs } }
		'7' { Stop-Session }
		default { Write-Message ($Msg['Menu'].Error) Red }
	}

} while ($StayOnMenu -or ($MenuOption -eq -1))
Stop-Transcript
