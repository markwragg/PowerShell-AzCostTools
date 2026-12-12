Describe 'Module initialisation (init.ps1)' {

    BeforeAll {
        $ModulePath = Join-Path $PSScriptRoot '/../AzCostTools'
    }

    It 'Is run when the module is imported' {
        Import-Module $ModulePath -Force -WarningAction SilentlyContinue

        & (Get-Module AzCostTools) { $script:AzCostToolsDataPath } | Should -Be (Join-Path $HOME '.azcosttools')
    }

    It 'Warns when the PSparklines module is not installed' {
        $InitScript = Join-Path $ModulePath 'init.ps1'

        function Test-PSparklinesModule { $false }
        Mock Write-Warning {}

        . $InitScript

        Should -Invoke Write-Warning -Times 1 -Exactly -ParameterFilter { $Message -like '*Install-Module PSparklines*' }
    }

    It 'Does not warn when the PSparklines module is installed' {
        $InitScript = Join-Path $ModulePath 'init.ps1'

        function Test-PSparklinesModule { $true }
        Mock Write-Warning {}

        . $InitScript

        Should -Invoke Write-Warning -Times 0 -Exactly
    }
}
