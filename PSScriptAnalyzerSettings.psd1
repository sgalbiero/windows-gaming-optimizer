@{
    Severity = @('Error','Warning')
    ExcludeRules = @('PSUseShouldProcessForStateChangingFunctions')
    Rules = @{ PSUseCompatibleSyntax = @{ Enable=$true; TargetVersions=@('5.1','7.0') } }
}
