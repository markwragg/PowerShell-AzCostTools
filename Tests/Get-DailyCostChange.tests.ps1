Describe 'Get-DailyCostChange' {

    BeforeAll {
        . $PSScriptRoot/../AzCostTools/Private/Get-DailyCostChange.ps1
    }

    Context 'When given a valid input' {

        It 'Returns the expected output' {
            # Arrange
            $DailyCost = @(
                [pscustomobject]@{
                    Date = Get-Date ('2022-02-01')
                    Cost = 10
                },
                [pscustomobject]@{
                    Date = Get-Date ('2022-02-02')
                    Cost = 20
                }
            )

            $PrevDailyCost = @(
                [pscustomobject]@{
                    Date = Get-Date ('2022-01-01')
                    Cost = 5
                }
            )

            # Act
            $result = Get-DailyCostChange -DailyCost $DailyCost -PrevDailyCost $PrevDailyCost

            # Assert
            $result | Should -BeOfType 'pscustomobject'
            $result.Count | Should -Be 2
            $result[0].Date | Should -Be (Get-Date '2022-02-01')
            $result[0].PrevDate | Should -Be (Get-Date '2022-01-01')
            $result[0].Cost | Should -Be 10
            $result[0].PrevCost | Should -Be 5
            $result[0].CostChange | Should -Be 5

            $result[1].Date | Should -Be (Get-Date '2022-02-02')
            $result[1].PrevDate | Should -Be $(Get-Date '2022-01-02')
            $result[1].Cost | Should -Be 20
            $result[1].PrevCost | Should -Be 0
            $result[1].CostChange | Should -Be 20
        }
    }

    Context 'When the previous month is shorter than the current month' {

        BeforeAll {
            $DailyCost = foreach ($Day in 27..31) {
                [pscustomobject]@{ Date = Get-Date "2024-03-$Day"; Cost = 10 }
            }

            $PrevDailyCost = foreach ($Day in 27..29) {
                [pscustomobject]@{ Date = Get-Date "2024-02-$Day"; Cost = $Day }
            }

            $script:Result = Get-DailyCostChange -DailyCost $DailyCost -PrevDailyCost $PrevDailyCost
        }

        It 'Compares days that exist in both months with the same day of the previous month' {
            $Result[2].PrevDate | Should -Be (Get-Date '2024-02-29')
            $Result[2].PrevCost | Should -Be 29
            $Result[2].CostChange | Should -Be -19
        }

        It 'Returns null comparison values for days the previous month does not have, rather than reusing its last day' {
            foreach ($Day in $Result[3..4]) {
                $Day.Cost | Should -Be 10
                $Day.PrevDate | Should -BeNullOrEmpty
                $Day.PrevCost | Should -BeNullOrEmpty
                $Day.CostChange | Should -BeNullOrEmpty
            }
        }

        It 'Counts each previous day at most once' {
            ($Result.PrevCost | Measure-Object -Sum).Sum | Should -Be (27 + 28 + 29)
        }
    }

    Context 'When comparing against a month several months back' {

        It 'Uses the offset and still handles a shorter month' {
            $DailyCost = @(
                [pscustomobject]@{ Date = Get-Date '2024-05-30'; Cost = 10 }
                [pscustomobject]@{ Date = Get-Date '2024-05-31'; Cost = 10 }
            )
            $PrevDailyCost = @(
                [pscustomobject]@{ Date = Get-Date '2024-02-29'; Cost = 99 }
            )

            $Result = Get-DailyCostChange -DailyCost $DailyCost -PrevDailyCost $PrevDailyCost -ComparePreviousOffset 3

            $Result.Count | Should -Be 2
            foreach ($Day in $Result) {
                $Day.PrevDate | Should -BeNullOrEmpty
                $Day.PrevCost | Should -BeNullOrEmpty
            }
        }
    }
}
