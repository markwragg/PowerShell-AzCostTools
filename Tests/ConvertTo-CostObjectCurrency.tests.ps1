Describe ConvertTo-CostObjectCurrency {

    Import-Module (Join-Path $PSScriptRoot '/../AzCostTools') -Force

    InModuleScope AzCostTools {

        BeforeAll {
            # 1 USD = 0.5 GBP
            Mock ConvertTo-Currency { $Value * 0.5 }

            function New-CostObject ($Currency) {
                [pscustomobject]@{
                    PSTypeName      = 'Subscription.Cost.ComparePrev'
                    Name            = 'SomeSubscription'
                    Currency        = $Currency
                    Cost            = 100
                    DailyCost_Max   = 60
                    DailyCost       = @(
                        [pscustomobject]@{ Date = Get-Date '2024-02-01'; Cost = 40 }
                        @{ Date = Get-Date '2024-02-02'; Cost = 60 }
                    )
                    CostPerService  = @([pscustomobject]@{ Service = 'Microsoft.Compute'; Cost = 100 })
                    ActiveBudgets   = @([pscustomobject]@{ BudgetAmount = 200; BudgetTimeGrain = 'Monthly' })
                    PrevCost        = 50
                    CostChange      = 50
                    CostChange_Pct  = '100.00 %'
                    DailyCostChange = @([pscustomobject]@{ Date = Get-Date '2024-02-01'; Cost = 40; PrevCost = $null; CostChange = $null })
                }
            }
        }

        It 'Converts top-level and nested monetary values and sets the new currency' {
            $Result = New-CostObject 'USD' | ConvertTo-CostObjectCurrency -Currency 'GBP'

            $Result.Currency | Should -Be 'GBP'
            $Result.Cost | Should -Be 50
            $Result.DailyCost_Max | Should -Be 30
            $Result.PrevCost | Should -Be 25
            $Result.CostChange | Should -Be 25
            $Result.DailyCost.Cost | Should -Be @(20, 30)
            $Result.CostPerService[0].Cost | Should -Be 50
            $Result.ActiveBudgets[0].BudgetAmount | Should -Be 100
            $Result.DailyCostChange[0].Cost | Should -Be 20
        }

        It 'Leaves non-monetary and empty values unchanged' {
            $Result = New-CostObject 'USD' | ConvertTo-CostObjectCurrency -Currency 'GBP'

            $Result.CostChange_Pct | Should -Be '100.00 %'
            $Result.DailyCost[1].Date | Should -Be (Get-Date '2024-02-02')
            $Result.DailyCostChange[0].PrevCost | Should -BeNullOrEmpty
            $Result.PSObject.TypeNames[0] | Should -Be 'Subscription.Cost.ComparePrev'
        }

        It 'Looks up the exchange rate once per object' {
            New-CostObject 'USD' | ConvertTo-CostObjectCurrency -Currency 'GBP' | Out-Null

            Should -Invoke ConvertTo-Currency -Times 1 -Exactly
        }

        It 'Does not modify the input object' {
            $Original = New-CostObject 'USD'
            $Original | ConvertTo-CostObjectCurrency -Currency 'GBP' | Out-Null

            $Original.Currency | Should -Be 'USD'
            $Original.Cost | Should -Be 100
            $Original.DailyCost[0].Cost | Should -Be 40
        }

        It 'Returns the object unchanged when it is already in the target currency or has no currency' {
            New-CostObject 'GBP' | ConvertTo-CostObjectCurrency -Currency 'GBP' | Select-Object -ExpandProperty Cost | Should -Be 100
            New-CostObject $null | ConvertTo-CostObjectCurrency -Currency 'GBP' | Select-Object -ExpandProperty Cost | Should -Be 100

            Should -Invoke ConvertTo-Currency -Times 0 -Exactly
        }

        It 'Throws when the exchange rate cannot be found' {
            Mock ConvertTo-Currency { Write-Error 'Could not convert currency.' }

            { New-CostObject 'USD' | ConvertTo-CostObjectCurrency -Currency 'XXX' } | Should -Throw
        }
    }
}
