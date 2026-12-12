# Module initialisation code, run once when the module is imported (after all functions have been loaded).
#
# During development this file is dot-sourced by AzCostTools.psm1. The build (Build\Tasks\CombineFunctionsAndStage.ps1)
# appends its content to the end of the combined AzCostTools.psm1 instead, because the source AzCostTools.psm1 is not
# shipped in the released module.

# Where cached data (such as currency exchange rates) is stored. Kept in the user's profile rather than the module
# folder, which isn't writable when the module is installed for all users.
$script:AzCostToolsDataPath = Join-Path -Path $HOME -ChildPath '.azcosttools'

if (-not (Test-PSparklinesModule)) {
    Write-Warning "Dependency module 'PSparklines' not installed. Sparklines will not be generated. To fix execute: Install-Module PSparklines -Scope CurrentUser"
}
