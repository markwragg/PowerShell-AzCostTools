function Test-PSparklinesModule {
    <#
    .SYNOPSIS
        Returns true if the PSparklines module is installed.

    .DESCRIPTION
        The result is cached in module scope after the first check: Get-Module -ListAvailable scans every module path,
        which is slow, and this function is called several times for every cost object generated. Re-import the module
        after installing PSparklines for it to be detected.
    #>
    if ($null -eq $script:PSparklinesModuleInstalled) {
        $script:PSparklinesModuleInstalled = [bool](Get-Module PSparklines -ListAvailable)
    }

    $script:PSparklinesModuleInstalled
}
