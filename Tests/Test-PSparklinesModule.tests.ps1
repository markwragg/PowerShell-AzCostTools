Describe Test-PSparklinesModule {

    BeforeAll {
        . $PSScriptRoot/../AzCostTools/Private/Test-PSparklinesModule.ps1
    }

    BeforeEach {
        # The function caches its result; clear it so each test exercises the Get-Module check.
        $script:PSparklinesModuleInstalled = $null
    }

    It 'Should return false if the module is not installed' {

        Mock Get-Module -ParameterFilter { $Name -eq 'PSparklines' } {}

        Test-PSparklinesModule | Should -Be $false
    }

    It 'Should return true if the module is installed' {

        Mock Get-Module -ParameterFilter { $Name -eq 'PSparklines' } {
            [pscustomobject]@{
                Name = 'PSparklines'
            }
        }

        Test-PSparklinesModule | Should -Be $true
    }

    It 'Should cache the result and not call Get-Module again' {

        Mock Get-Module -ParameterFilter { $Name -eq 'PSparklines' } {
            [pscustomobject]@{
                Name = 'PSparklines'
            }
        }

        Test-PSparklinesModule | Should -Be $true
        Test-PSparklinesModule | Should -Be $true

        Should -Invoke Get-Module -Times 1 -Exactly
    }
}
