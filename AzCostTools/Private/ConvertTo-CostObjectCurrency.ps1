function ConvertTo-CostObjectCurrency {
    <#
    .SYNOPSIS
        Returns a copy of a Subscription.Cost object with all of its monetary values converted to another currency.

    .DESCRIPTION
        Used by Show-CostAnalysis so that cost objects in different currencies (e.g. subscriptions billed in different
        currencies) can be totalled, charted and compared with budgets on a like-for-like basis. The input object is
        not modified. Objects already in the target currency, or with no currency (no consumption), are returned as-is.

    .PARAMETER CostObject
        A cost object as returned by Get-SubscriptionCost (with or without -ComparePrevious), Import-CostExport or Import-CostData.

    .PARAMETER Currency
        The 3 letter code of the currency to convert to.
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory, ValueFromPipeline)]
        $CostObject,

        [Parameter(Mandatory)]
        [string]
        $Currency
    )

    process {
        if (-not $CostObject.Currency -or $CostObject.Currency -eq $Currency) {
            return $CostObject
        }

        # Look up the rate once per object rather than once per value.
        $Rate = [decimal]1 | ConvertTo-Currency -SourceCurrency $CostObject.Currency -DestinationCurrency $Currency -ErrorAction Stop

        if ($null -eq $Rate) {
            throw "Could not convert cost data for '$($CostObject.Name)' from $($CostObject.Currency) to $Currency."
        }

        function Convert-Amount ($Amount) {
            if ($null -eq $Amount -or "$Amount" -eq '') { $Amount } else { [decimal]$Amount * $Rate }
        }

        function Convert-Collection ($Items, [string[]]$Properties) {
            , @(foreach ($Item in $Items) {
                    $Copy = [ordered]@{}
                    # Items may be hashtables (e.g. hand-built data) as well as objects, so copy either kind.
                    if ($Item -is [System.Collections.IDictionary]) {
                        foreach ($Key in $Item.Keys) { $Copy[$Key] = $Item[$Key] }
                    }
                    else {
                        foreach ($Property in $Item.PSObject.Properties) { $Copy[$Property.Name] = $Property.Value }
                    }
                    foreach ($Property in $Properties) {
                        if ($Copy.Contains($Property)) { $Copy[$Property] = Convert-Amount $Copy[$Property] }
                    }
                    [pscustomobject]$Copy
                })
        }

        $Converted = $CostObject.PSObject.Copy()

        $Amounts = 'Cost', 'DailyCost_Min', 'DailyCost_Max', 'DailyCost_Avg', 'MostExpensiveService_Cost', 'LeastExpensiveService_Cost',
        'PrevCost', 'PrevDailyCost_Min', 'PrevDailyCost_Max', 'PrevDailyCost_Avg', 'PrevMostExpensiveService_Cost', 'PrevLeastExpensiveService_Cost',
        'CostChange'

        foreach ($Name in $Amounts) {
            if ($Converted.PSObject.Properties[$Name]) {
                $Converted.$Name = Convert-Amount $Converted.$Name
            }
        }

        $Collections = @{
            DailyCost          = @('Cost')
            PrevDailyCost      = @('Cost')
            CostPerService     = @('Cost')
            PrevCostPerService = @('Cost')
            DailyCostChange    = @('Cost', 'PrevCost', 'CostChange')
            ActiveBudgets      = @('BudgetAmount')
        }

        foreach ($Name in $Collections.Keys) {
            if ($Converted.PSObject.Properties[$Name]) {
                $Converted.$Name = Convert-Collection $Converted.$Name $Collections[$Name]
            }
        }

        $Converted.Currency = $Currency
        $Converted
    }
}
