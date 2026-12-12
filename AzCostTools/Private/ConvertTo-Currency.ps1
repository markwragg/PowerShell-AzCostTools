function ConvertTo-Currency {
    <#
    .SYNOPSIS
        Converts a value from one currency to another using exchange rates from open.er-api.com.

    .DESCRIPTION
        Exchange rates are cached as <SourceCurrency>.json in the user's AzCostTools data folder ($HOME\.azcosttools)
        until the API's published next update time, and held in memory for the rest of the session so the cache file
        isn't re-read for every value converted.
    #>
    param(
        [parameter(Mandatory)]
        [string]
        $SourceCurrency,

        [parameter(Mandatory)]
        [string]
        $DestinationCurrency,

        [parameter(ValueFromPipeline, Mandatory)]
        [decimal]
        $Value
    )

    begin {
        if ($null -eq $script:ExchangeRateCache) {
            $script:ExchangeRateCache = @{}
        }

        $DataPath = if ($script:AzCostToolsDataPath) { $script:AzCostToolsDataPath } else { Join-Path -Path $HOME -ChildPath '.azcosttools' }

        function Test-ExchangeRateExpired ($ExchangeRates) {
            -not $ExchangeRates -or [datetime]::UtcNow -gt [datetimeoffset]::FromUnixTimeSeconds([long]$ExchangeRates.time_next_update_unix).UtcDateTime
        }
    }

    process {
        if ($SourceCurrency -eq $DestinationCurrency) {
            return $Value
        }

        $ExchangeRates = $script:ExchangeRateCache[$SourceCurrency]

        if (Test-ExchangeRateExpired $ExchangeRates) {

            $SourceCurrencyFile = Join-Path -Path $DataPath -ChildPath "${SourceCurrency}.json"

            if (Test-Path $SourceCurrencyFile) {
                $ExchangeRates = Get-Content $SourceCurrencyFile -Raw | ConvertFrom-Json
            }

            if (Test-ExchangeRateExpired $ExchangeRates) {
                $ExchangeRates = Invoke-RestMethod "https://open.er-api.com/v6/latest/${SourceCurrency}"

                # Only cache a successful response, so a failed lookup is retried next time rather than persisted.
                if ($ExchangeRates.rates) {
                    if (-not (Test-Path $DataPath)) {
                        New-Item -Path $DataPath -ItemType Directory -Force | Out-Null
                    }
                    $ExchangeRates | ConvertTo-Json | Out-File $SourceCurrencyFile -Force
                }
            }

            if ($ExchangeRates.rates) {
                $script:ExchangeRateCache[$SourceCurrency] = $ExchangeRates
            }
        }

        $Rate = $ExchangeRates.rates.$DestinationCurrency

        if ($Rate) {
            # The rate arrives as a [double]. Casting that straight to [decimal] keeps the double's binary rounding error
            # on newer .NET versions (e.g. 1.266552 -> 1.26655199999999999...), so parse its shortest round-trip form instead.
            $Value * [decimal]::Parse(([double]$Rate).ToString('R', [cultureinfo]::InvariantCulture), [System.Globalization.NumberStyles]::Float, [cultureinfo]::InvariantCulture)
        }
        else {
            Write-Error "Could not convert currency from $SourceCurrency to $DestinationCurrency."
        }
    }
}
