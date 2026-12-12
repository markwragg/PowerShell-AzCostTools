function Get-DailyCostChange ($DailyCost, $PrevDailyCost, $ComparePreviousOffset = 1) {
    <#
    .SYNOPSIS
        Pairs each day's cost with the cost of the same day of the month in a previous billing period.

    .DESCRIPTION
        Days are matched by day of the month. If the previous month has no such day (e.g. the 29th-31st when comparing
        against February, or the 31st when comparing against a 30-day month), PrevDate, PrevCost and CostChange are
        returned as $null rather than comparing against the previous month's last day again, which would count that
        day's cost several times.
    #>

    # Index the previous period's costs by date once, rather than searching the whole list for every day.
    $PrevCostByDate = @{}
    foreach ($PrevDCost in $PrevDailyCost) {
        $PrevCostByDate[$PrevDCost.Date.Date] += [decimal]$PrevDCost.Cost
    }

    foreach ($DCost in $DailyCost) {

        $PrevDate = $DCost.Date.AddMonths(-$ComparePreviousOffset)

        # AddMonths clamps to the last day of a shorter month (31 March -> 28/29 February), so a day mismatch means
        # the previous month has no equivalent day to compare with.
        if ($PrevDate.Day -ne $DCost.Date.Day) {
            [pscustomobject]@{
                Date       = $DCost.Date
                PrevDate   = $null
                Cost       = [decimal]$DCost.Cost
                PrevCost   = $null
                CostChange = $null
            }
            continue
        }

        $PrevCost = $PrevCostByDate[$PrevDate.Date]
        if (-not $PrevCost) { $PrevCost = 0 }

        [pscustomobject]@{
            Date       = $DCost.Date
            PrevDate   = $PrevDate.Date
            Cost       = [decimal]$DCost.Cost
            PrevCost   = [decimal]$PrevCost
            CostChange = [decimal]($DCost.Cost - $PrevCost)
        }
    }
}
