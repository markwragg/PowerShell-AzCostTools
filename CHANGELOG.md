# Change Log

## [1.2.0] - 2026-12-12

* Fix: `Show-CostAnalysis` added up costs from subscriptions billed in different currencies as if they were all in one currency. Everything is now reported in one currency (`-ConvertToCurrency` if given, otherwise the currency of the first cost object), and subscriptions billed in another currency are converted to it before totalling, charting and comparing with budgets. Each converted subscription is labelled with the currency it was converted from.
* Fix: The daily cost comparison (`DailyCostChange`) compared the 29th-31st of a month with the last day of a shorter previous month (e.g. 29-31 March all against 29 February), counting that day's cost several times. Days the previous month doesn't have now have empty `PrevDate`/`PrevCost`/`CostChange` values.
* Fix: Currency conversion could return values with trailing rounding digits (e.g. 126.65519999999999 rather than 126.6552) on newer versions of .NET.
* Fix: The warning shown on import when PSparklines isn't installed was missing from the released module, because the build doesn't ship the source `AzCostTools.psm1`. Load-time code now lives in `init.ps1`, which the build adds to the combined module.
* Exchange rates are now cached in `$HOME\.azcosttools` instead of the module folder, which isn't writable when the module is installed for all users. They are also kept in memory for the session, and a failed exchange rate lookup is no longer cached.

* Fix: `PrevMostExpensiveDate`/`PrevLeastExpensiveDate` returned by `Get-SubscriptionCost`, `Get-ResourceGroupCost` and `Get-StorageCost` with `-ComparePrevious` were calculated from the current period's daily costs instead of the previous period's.
* Fix: `Get-SubscriptionCost -ComparePrevious` threw a divide-by-zero error, and lost that month's result, when the previous period had no cost. `CostChange_Pct` is now empty in that case, as it already was for `Get-ResourceGroupCost`/`Get-StorageCost`.
* Fix: `Get-SubscriptionCost` silently returned a zero-cost result when `Get-AzConsumptionUsageDetail` failed for any reason other than `BadRequest`. It now writes an error instead.
* Fix: `Get-SubscriptionCost`, `Get-ResourceGroupCost` and `Get-CostAdvisor` compared the requested subscription with the context from before the command ran rather than the current one. If you asked for another subscription first and then the one you started in, the second query never switched back and returned the other subscription's data again.
* Fix: `Get-CostAdvisor` now puts the Az context back to the subscription you started in when it finishes.
* Fix: `-ExcludeSparklines` on `Get-ResourceGroupCost`/`Get-StorageCost` didn't stop sparklines from being generated (they were only removed from the output afterwards), because of how `Test-PSparklinesModule -and -not $ExcludeSparklines` is parsed.
* Fix: When no names were given, `Get-ResourceGroupCost`/`Get-StorageCost` used the resource groups/storage accounts found in the first billing month for every earlier month, so names that only appeared in earlier months were missed. `Get-ResourceGroupCost` also passed those names on to later API calls as a filter, which meant one API call per resource group.
* Fix: `Show-CostAnalysis` listed a subscription more than once if the input wasn't grouped by subscription, for example when combining several `Import-CostData` files.
* Fix: Corrected the module name in the `Install-Module` hint shown when PSparklines is not installed.
* Performance: `Get-ResourceGroupCost`/`Get-StorageCost` now group each period's records once instead of re-scanning every record for each resource group or account.
* Performance: `Get-EaConsumptionUsageDetail` and `Export-CostData` no longer build their results with `+=` on an array, which took time proportional to the square of the record count.
* Performance: `Test-PSparklinesModule` now remembers its result instead of searching every module path several times for each cost object.

## [1.1.1] - 2026-09-24

* Implemented `Get-ResourceGroupCost` to retrieve Azure cost data for one or more Resource Groups and compare to the previous month.
* Implemented `Export-CostData` and `Import-CostData` to save cost data returned by `Get-SubscriptionCost`/`Get-ResourceGroupCost`/`Get-StorageCost`/`Get-CostAdvisor` to disk and reload it later for analysis/comparison, without needing to re-query Azure.
* Implemented `Import-CostExport` to load Azure Cost Management "Actual Cost" scheduled export data directly from a Storage Account container, returned in the same shape as `Get-SubscriptionCost`.
* Fix: `Get-SubscriptionCost -ComparePrevious` was requesting the current billing period twice instead of also requesting the previous billing period, so `PrevCost`/`CostChange`/`CostChange_Pct` were comparing the current month against itself.
* Fix: `Get-EaConsumptionUsageDetail` (the Enterprise Agreement fallback used when `Get-AzConsumptionUsageDetail` returns a `BadRequest`) didn't return an `InstanceId` property, so `Get-ResourceGroupCost` run without `-ResourceGroupName` had nothing to auto-discover resource group names from and silently returned no results for EA subscriptions.

## [0.0.5] - 2024-09-10

* Fix: Updated the retrieval of Enterprise Agreement costs to return the `costInBillingCurrency` property (previously it was returning `CostInUSD` so was likely inaccurate for subscriptions billed in other currencies). Thanks [@Sebastianbuus](https://github.com/Sebastianbuus)!

## [0.0.4] - 2024-09-08

* Fix: Implemented a workaround to retrieve costs for Enterprise Agreement subscriptions. The script will automatically attempt this if a Bad Request error is returned, or it can be forced by using the `-EaSubscription` switch with `Get-SubscriptionCost`. It assumes a modern type subscription, but if you have a legacy subscription you can also specify `-EaSubscriptionKind legacy`. Thanks to [@brianstringfellow](https://github.com/brianstringfellow) for the workaround, and [@Tiberriver256](https://github.com/Tiberriver256) for raising the issue under [#6](https://github.com/markwragg/PowerShell-AzCostTools/issues/6).

## [0.0.3] - 2024-06-02

* Implemented `Get-CostAdvisor` to return Azure advisor cost recommendations for one or more subscriptions ([#5](https://github.com/markwragg/PowerShell-AzCostTools/issues/5)).

## [0.0.2] - 2024-03-02

* Implemented `Get-StorageCost` to retrieve Azure Storage account cost data and compare to the previous month.
* Added `-ComparePreviousOffset` parameter to `Get-SubscriptionCost` configure how many months previous to compare cost data for.
* Added `-ComparePrevious` parameter to `Show-CostAnalysis` to output sparkline charts and analysis for the comparison costs.
* Various fixes and documentation improvements.

## [0.0.1] - 2024-01-14

* Implemented `Get-SubscriptionCost` to retrieve Azure subscription cost data and optionally compare to the previous month, while also returning additional insight.
* Implemented `Show-CostAnalysis` to further visually analyse the data returned by `Get-SubscriptionCost`.

## [0.0.0] - 2024-01-09

* Initial commit
