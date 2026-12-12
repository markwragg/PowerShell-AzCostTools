function Group-ConsumptionByKey {
    <#
    .SYNOPSIS
        Groups consumption records into a case-insensitive hashtable keyed by the result of a scriptblock.

    .DESCRIPTION
        Used by Get-ResourceGroupCost and Get-StorageCost to bucket a billing period's consumption records once
        (e.g. by resource group or storage account name), so each group can then be looked up directly rather than
        re-filtering the full record set with Where-Object for every group. Records whose key evaluates to null or
        empty are skipped. Each value is an object[] of the records in that group.

    .PARAMETER Consumption
        The consumption records to group.

    .PARAMETER Key
        A scriptblock that returns the grouping key for the record passed to it as $args[0].
    #>
    [CmdletBinding()]
    [OutputType([hashtable])]
    param(
        $Consumption,

        [Parameter(Mandatory)]
        [scriptblock]
        $Key
    )

    $Groups = @{}

    foreach ($Record in $Consumption) {
        $GroupKey = & $Key $Record

        if ($GroupKey) {
            if (-not $Groups.ContainsKey($GroupKey)) {
                $Groups[$GroupKey] = [System.Collections.Generic.List[object]]::new()
            }
            $Groups[$GroupKey].Add($Record)
        }
    }

    $Result = @{}
    foreach ($GroupKey in $Groups.Keys) {
        $Result[$GroupKey] = $Groups[$GroupKey].ToArray()
    }

    $Result
}
