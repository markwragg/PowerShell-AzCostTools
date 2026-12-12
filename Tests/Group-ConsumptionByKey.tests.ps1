Describe Group-ConsumptionByKey {

    BeforeAll {
        . $PSScriptRoot/../AzCostTools/Private/Group-ConsumptionByKey.ps1

        $Records = @(
            [pscustomobject]@{ Name = 'A'; Cost = 1 }
            [pscustomobject]@{ Name = 'b'; Cost = 2 }
            [pscustomobject]@{ Name = 'a'; Cost = 3 }
            [pscustomobject]@{ Name = $null; Cost = 4 }
        )
    }

    It 'Groups records by the key returned by the scriptblock, ignoring case' {
        $Result = Group-ConsumptionByKey -Consumption $Records -Key { $args[0].Name }

        $Result.Keys.Count | Should -Be 2
        $Result['A'].Cost | Should -Be @(1, 3)
        $Result['B'].Cost | Should -Be @(2)
    }

    It 'Returns each group as an array, even when it holds a single record' {
        $Result = Group-ConsumptionByKey -Consumption $Records -Key { $args[0].Name }

        , $Result['b'] | Should -BeOfType [object[]]
    }

    It 'Skips records whose key is null or empty' {
        $Result = Group-ConsumptionByKey -Consumption $Records -Key { $args[0].Name }

        ($Result.Values | ForEach-Object { $_ }).Count | Should -Be 3
    }

    It 'Returns an empty hashtable when there is no consumption' {
        $Result = Group-ConsumptionByKey -Consumption $null -Key { $args[0].Name }

        $Result.Count | Should -Be 0
    }
}
