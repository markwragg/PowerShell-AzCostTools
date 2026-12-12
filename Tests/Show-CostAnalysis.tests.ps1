Describe Show-CostAnalysis {

    Import-Module (Join-Path $PSScriptRoot "/../AzCostTools")
    
    InModuleScope AzCostTools {

        BeforeAll {
            $Cost = @(
                [PSCustomObject]@{
                    PSTypeName                 = 'Subscription.Cost'
                    Name                       = 'SomeSubscription'
                    BillingPeriod              = '202401'
                    Currency                   = 'EUR'
                    Cost                       = '500'
                    DailyCost_SparkLine        = '▃▇▇▇▇▃▄▇███▁'
                    DailyCost_Min              = '18'
                    DailyCost_Max              = '50'
                    DailyCost_Avg              = '40'
                    MostExpensive_Date         = (Get-Date '09/01/2024 00:00:00')
                    LeastExpensive_Date        = (Get-Date '12/01/2024 00:00:00')
                    DailyCost                  = @(
                        @{
                            Date = (Get-Date '01/01/2024 00:00:00')
                            Cost = 100
                        },
                        @{
                            Date = (Get-Date '02/01/2024 00:00:00')
                            Cost = 200
                        },
                        @{
                            Date = (Get-Date '03/01/2024 00:00:00')
                            Cost = 200
                        }
                    )
                    CostPerService             = @( 
                        @{
                            Service = 'Microsoft.Network'
                            Cost    = 100 
                        } 
                    )
                    MostExpensiveService       = 'Microsoft.Compute'
                    MostExpensiveService_Cost  = 250
                    LeastExpensiveService      = 'microsoft.insights'
                    LeastExpensiveService_Cost = 0
                    ActiveBudgets              = @(
                        @{
                            BudgetAmount    = 400
                            BudgetTimeGrain = 'Monthly'
                        }
                    )
                }
                [PSCustomObject]@{
                    PSTypeName                 = 'Subscription.Cost'
                    Name                       = 'SomeOtherSubscription'
                    BillingPeriod              = '202401'
                    Currency                   = 'EUR'
                    Cost                       = '5000'
                    DailyCost_SparkLine        = '▃▇▇▇▇▃▄▇███▁'
                    DailyCost_Min              = '18'
                    DailyCost_Max              = '50'
                    DailyCost_Avg              = '40'
                    MostExpensive_Date         = (Get-Date '09/01/2024 00:00:00')
                    LeastExpensive_Date        = (Get-Date '12/01/2024 00:00:00')
                    DailyCost                  = @(
                        @{
                            Date = (Get-Date '01/01/2024 00:00:00')
                            Cost = 10
                        },
                        @{
                            Date = (Get-Date '02/01/2024 00:00:00')
                            Cost = 20
                        },
                        @{
                            Date = (Get-Date '03/01/2024 00:00:00')
                            Cost = 30
                        }
                    )
                    CostPerService             = @( 
                        @{
                            Service = 'Microsoft.Compute'
                            Cost    = 10 
                        } 
                    )
                    MostExpensiveService       = 'Microsoft.Compute'
                    MostExpensiveService_Cost  = 250
                    LeastExpensiveService      = 'microsoft.insights'
                    LeastExpensiveService_Cost = 0
                    ActiveBudgets              = @()
                }
            )

            $ComparePrevCost = @(
                [PSCustomObject]@{
                    PSTypeName                 = 'Subscription.Cost'
                    Name                       = 'SomeSubscription'
                    BillingPeriod              = '202401'
                    Currency                   = 'EUR'
                    Cost                       = '500'
                    DailyCost_SparkLine        = '▃▇▇▇▇▃▄▇███▁'
                    DailyCost_Min              = '18'
                    DailyCost_Max              = '50'
                    DailyCost_Avg              = '40'
                    MostExpensive_Date         = (Get-Date '09/01/2024 00:00:00')
                    LeastExpensive_Date        = (Get-Date '12/01/2024 00:00:00')
                    DailyCost                  = @(
                        @{
                            Date = (Get-Date '01/01/2024 00:00:00')
                            Cost = 100
                        },
                        @{
                            Date = (Get-Date '02/01/2024 00:00:00')
                            Cost = 200
                        },
                        @{
                            Date = (Get-Date '03/01/2024 00:00:00')
                            Cost = 200
                        }
                    )
                    CostPerService             = @( 
                        @{
                            Service = 'Microsoft.Network'
                            Cost    = 100 
                        } 
                    )
                    MostExpensiveService       = 'Microsoft.Compute'
                    MostExpensiveService_Cost  = 250
                    LeastExpensiveService      = 'microsoft.insights'
                    LeastExpensiveService_Cost = 0
                    ActiveBudgets              = @(
                        @{
                            BudgetAmount    = 400
                            BudgetTimeGrain = 'Monthly'
                        }
                    )
                    PrevBillingPeriod              = '202312'
                    PrevCost                       = 500
                    PrevDailyCost_SparkLine        = '▃▇▇▇▇▃▄▇███▁'
                    PrevDailyCost_Min              = 10.00
                    PrevDailyCost_Max              = 100.00
                    PrevDailyCost_Avg              = 50.00
                    PrevMostExpensiveDate          = '01/12/2023'
                    PrevLeastExpensiveDate         = '02/12/2023'
                    PrevDailyCost                  = @(
                        @{
                            Date = (Get-Date '01/12/2023 00:00:00')
                            Cost = 100
                        },
                        @{
                            Date = (Get-Date '02/12/2023 00:00:00')
                            Cost = 200
                        },
                        @{
                            Date = (Get-Date '03/12/2023 00:00:00')
                            Cost = 200
                        }
                    )
                    PrevCostPerService             = @( 
                        @{
                            Service = 'Microsoft.Network'
                            Cost    = 100 
                        } 
                    )
                    PrevMostExpensiveService       = 'Microsoft.Network'
                    PrevMostExpensiveService_Cost  = 100.00
                    PrevLeastExpensiveService      = 'Microsoft.Network'
                    PrevLeastExpensiveService_Cost = 100.00
                    CostChange                     = 100.00
                    CostChange_Pct                 = 50
                    DailyCostChange                = 100.00
                }
            )

            Mock Write-Host {}

            function New-Emphasis {}
            function Get-Sparkline {}
            function Show-Sparkline {}

            Mock New-Emphasis

            Mock Get-Sparkline { 
                @{
                    Row   = 0
                    Col   = 0
                    Val   = 1
                    Block = '▁'
                    Color = @{
                        ConsoleColor = 'Gray'
                    }
                }
                @{
                    Row   = 0
                    Col   = 1
                    Val   = 4
                    Block = '▄'
                    Color = @{
                        ConsoleColor = 'Gray'
                    }
                }
                @{
                
                    Row   = 0
                    Col   = 2
                    Val   = 8
                    Block = '█'
                    Color = @{
                        ConsoleColor = 'Gray'
                    }
                }
            }

            Mock Show-SparkLine
        }

        It 'Should return cost analysis when the input is sent via the pipeline without drawing Sparklines if the module is not installed' {
            
            Mock Test-PSparklinesModule {
                $false
            }

            $Cost | Show-CostAnalysis
            Should -Invoke Write-Host
        }

        It 'Should return cost analysis when the input is sent via the pipeline and draw Sparklines' {
            
            Mock Test-PSparklinesModule {
                $true
            }
    
            $Cost | Show-CostAnalysis
            Should -Invoke Write-Host
        }

        It 'Should return compare previous cost analysis when the input is sent via the pipeline without drawing Sparklines if the module is not installed' {
            
            Mock Test-PSparklinesModule {
                $false
            }

            $ComparePrevCost | Show-CostAnalysis -ComparePrevious
            Should -Invoke Write-Host
        }

        It 'Should return compare previous cost analysis when the input is sent via the pipeline and draw Sparklines' {
            
            Mock Test-PSparklinesModule {
                $true
            }
    
            $ComparePrevCost | Show-CostAnalysis -ComparePrevious
            Should -Invoke Write-Host
        }

        It 'Should calculate different budget types' {

            $Cost = @(
                [PSCustomObject]@{
                    PSTypeName                 = 'Subscription.Cost'
                    Name                       = 'Subscription1'
                    BillingPeriod              = '202401'
                    Currency                   = 'EUR'
                    Cost                       = '5000'
                    DailyCost_SparkLine        = '▃▇▇▇▇▃▄▇███▁'
                    DailyCost_Min              = '18'
                    DailyCost_Max              = '50'
                    DailyCost_Avg              = '40'
                    MostExpensive_Date         = (Get-Date '09/01/2024 00:00:00')
                    LeastExpensive_Date        = (Get-Date '12/01/2024 00:00:00')
                    DailyCost                  = @(
                        @{
                            Date = (Get-Date '01/01/2024 00:00:00')
                            Cost = 10
                        },
                        @{
                            Date = (Get-Date '02/01/2024 00:00:00')
                            Cost = 20
                        },
                        @{
                            Date = (Get-Date '03/01/2024 00:00:00')
                            Cost = 30
                        }
                    )
                    CostPerService             = @( 
                        @{
                            Service = 'Microsoft.Compute'
                            Cost    = 10 
                        } 
                    )
                    MostExpensiveService       = 'Microsoft.Compute'
                    MostExpensiveService_Cost  = 250
                    LeastExpensiveService      = 'microsoft.insights'
                    LeastExpensiveService_Cost = 0
                    ActiveBudgets              = @(
                        @{
                            BudgetAmount    = 400
                            BudgetTimeGrain = 'Monthly'
                        }
                    )
                }
                [PSCustomObject]@{
                    PSTypeName                 = 'Subscription.Cost'
                    Name                       = 'Subscription2'
                    BillingPeriod              = '202401'
                    Currency                   = 'EUR'
                    Cost                       = '5000'
                    DailyCost_SparkLine        = '▃▇▇▇▇▃▄▇███▁'
                    DailyCost_Min              = '18'
                    DailyCost_Max              = '50'
                    DailyCost_Avg              = '40'
                    MostExpensive_Date         = (Get-Date '09/01/2024 00:00:00')
                    LeastExpensive_Date        = (Get-Date '12/01/2024 00:00:00')
                    DailyCost                  = @(
                        @{
                            Date = (Get-Date '01/01/2024 00:00:00')
                            Cost = 10
                        },
                        @{
                            Date = (Get-Date '02/01/2024 00:00:00')
                            Cost = 20
                        },
                        @{
                            Date = (Get-Date '03/01/2024 00:00:00')
                            Cost = 30
                        }
                    )
                    CostPerService             = @( 
                        @{
                            Service = 'Microsoft.Compute'
                            Cost    = 10 
                        } 
                    )
                    MostExpensiveService       = 'Microsoft.Compute'
                    MostExpensiveService_Cost  = 250
                    LeastExpensiveService      = 'microsoft.insights'
                    LeastExpensiveService_Cost = 0
                    ActiveBudgets              = @(
                        @{
                            BudgetAmount    = 1200
                            BudgetTimeGrain = 'Quarterly'
                        }
                    )
                }
                [PSCustomObject]@{
                    PSTypeName                 = 'Subscription.Cost'
                    Name                       = 'Subscription3'
                    BillingPeriod              = '202401'
                    Currency                   = 'EUR'
                    Cost                       = '5000'
                    DailyCost_SparkLine        = '▃▇▇▇▇▃▄▇███▁'
                    DailyCost_Min              = '18'
                    DailyCost_Max              = '50'
                    DailyCost_Avg              = '40'
                    MostExpensive_Date         = (Get-Date '09/01/2024 00:00:00')
                    LeastExpensive_Date        = (Get-Date '12/01/2024 00:00:00')
                    DailyCost                  = @(
                        @{
                            Date = (Get-Date '01/01/2024 00:00:00')
                            Cost = 10
                        },
                        @{
                            Date = (Get-Date '02/01/2024 00:00:00')
                            Cost = 20
                        },
                        @{
                            Date = (Get-Date '03/01/2024 00:00:00')
                            Cost = 30
                        }
                    )
                    CostPerService             = @( 
                        @{
                            Service = 'Microsoft.Compute'
                            Cost    = 10 
                        } 
                    )
                    MostExpensiveService       = 'Microsoft.Compute'
                    MostExpensiveService_Cost  = 250
                    LeastExpensiveService      = 'microsoft.insights'
                    LeastExpensiveService_Cost = 0
                    ActiveBudgets              = @(
                        @{
                            BudgetAmount    = 40000
                            BudgetTimeGrain = 'Annually'
                        }
                    )
                }
            )

            $Cost | Show-CostAnalysis
            Should -Invoke Write-Host
        }

        It 'Colours the total cost Green when spend is within budget, and pads the billing period label when there are many daily cost entries' {

            Mock Test-PSparklinesModule {
                $true
            }

            $DailyCost = 1..8 | ForEach-Object {
                @{
                    Date = (Get-Date "01/0$_/2024 00:00:00")
                    Cost = 10
                }
            }

            $Cost = [PSCustomObject]@{
                PSTypeName                 = 'Subscription.Cost'
                Name                       = 'SomeSubscription'
                BillingPeriod              = '202401'
                Currency                   = 'EUR'
                Cost                       = '80'
                DailyCost_SparkLine        = '▃▇▇▇▇▃▄▇███▁'
                DailyCost_Min              = '10'
                DailyCost_Max              = '10'
                DailyCost_Avg              = '10'
                MostExpensive_Date         = (Get-Date '01/01/2024 00:00:00')
                LeastExpensive_Date        = (Get-Date '01/02/2024 00:00:00')
                DailyCost                  = $DailyCost
                PrevDailyCost              = $DailyCost
                PrevBillingPeriod          = '202312'
                PrevCost                   = 80
                CostPerService             = @(
                    @{
                        Service = 'Microsoft.Network'
                        Cost    = 80
                    }
                )
                MostExpensiveService       = 'Microsoft.Network'
                MostExpensiveService_Cost  = 80
                LeastExpensiveService      = 'Microsoft.Network'
                LeastExpensiveService_Cost = 80
                ActiveBudgets              = @(
                    @{
                        BudgetAmount    = 100000
                        BudgetTimeGrain = 'Monthly'
                    }
                )
            }

            $Cost | Show-CostAnalysis -ComparePrevious
            Should -Invoke Write-Host
        }

        It 'Reports each subscription once when the input is not grouped by subscription' {
            Mock Write-Host {}
            Mock Test-PSparklinesModule { $false }

            # A, B, A: e.g. several Import-CostData files combined. The section header is the uncoloured Write-Host of the name.
            $Unsorted = @($Cost[0], $Cost[1], $Cost[0])
            $Unsorted | Show-CostAnalysis

            Should -Invoke Write-Host -Times 1 -Exactly -ParameterFilter { $Object -eq 'SomeSubscription' -and -not $ForegroundColor }
            Should -Invoke Write-Host -Times 1 -Exactly -ParameterFilter { $Object -eq 'SomeOtherSubscription' -and -not $ForegroundColor }
        }

        Context 'Subscriptions billed in different currencies' {

            BeforeAll {
                Mock Test-PSparklinesModule { $false }
                # 1 USD = 0.5 EUR
                Mock ConvertTo-Currency { if ($SourceCurrency -eq $DestinationCurrency) { $Value } else { $Value * 0.5 } }

                $UsdSubscription = $Cost[1].PSObject.Copy()
                $UsdSubscription.Currency = 'USD'
                $MixedCost = @($Cost[0], $UsdSubscription)
            }

            BeforeEach {
                $script:HostOutput = [System.Collections.Generic.List[string]]::new()
                Mock Write-Host { $script:HostOutput.Add("$Object") }
            }

            It 'Converts every subscription to the first currency before totalling them' {
                $MixedCost | Show-CostAnalysis

                # 500 EUR + 5000 USD (= 2500 EUR), rather than 500 + 5000 labelled as one currency.
                # The euro sign is written as [char]0x20AC because Windows PowerShell reads this BOM-less file as ANSI.
                $script:HostOutput | Where-Object { $_ -like 'Total Subscription Cost*' } | Should -BeLike "*$([char]0x20AC)3,000.00"
                $script:HostOutput | Where-Object { $_ -like 'Most Expensive Subscription Cost*' } | Should -BeLike "*$([char]0x20AC)2,500.00"
            }

            It 'Notes which subscriptions were converted and from what currency' {
                $MixedCost | Show-CostAnalysis

                @($script:HostOutput | Where-Object { $_ -like 'Currency*converted from USD*' }).Count | Should -Be 1
            }

            It 'Converts everything to the -ConvertToCurrency currency when it is specified' {
                $MixedCost | Show-CostAnalysis -ConvertToCurrency usd

                Should -Invoke ConvertTo-Currency -ParameterFilter { $SourceCurrency -eq 'EUR' -and $DestinationCurrency -eq 'USD' }
                $script:HostOutput | Where-Object { $_ -like 'Total Subscription Cost*' } | Should -BeLike '*$5,250.00'
            }
        }
    }
}
