$Public = @( Get-ChildItem -Path "$PSScriptRoot\Public\*.ps1" -Recurse )
$Private = @( Get-ChildItem -Path "$PSScriptRoot\Private\*.ps1" -Recurse )

@($Public + $Private) | ForEach-Object {
    Try {
        . $_.FullName
    }
    Catch {
        Write-Error -Message "Failed to import function $($_.FullName): $_"
    }
}

# Module initialisation code lives in init.ps1 so the build can include it in the combined module file.
. "$PSScriptRoot\init.ps1"

Export-ModuleMember -Function $Public.BaseName
