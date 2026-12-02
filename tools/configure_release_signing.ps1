$ErrorActionPreference = 'Stop'

$projectRoot = Split-Path -Parent $PSScriptRoot
$keystorePath = 'C:\Keys\Prestazo\prestazo-upload-keystore.jks'
$propertiesPath = Join-Path $projectRoot 'android\key.properties'

function Convert-SecureStringToPlainText([System.Security.SecureString]$SecureValue) {
    $bstr = [System.IntPtr]::Zero
    try {
        $bstr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($SecureValue)
        return [Runtime.InteropServices.Marshal]::PtrToStringBSTR($bstr)
    }
    finally {
        if ($bstr -ne [System.IntPtr]::Zero) {
            [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr)
        }
    }
}

function ConvertTo-JavaPropertiesValue([string]$Value) {
    $builder = New-Object System.Text.StringBuilder
    for ($index = 0; $index -lt $Value.Length; $index++) {
        $character = $Value[$index]
        $code = [int][char]$character
        switch ($character) {
            '\' { [void]$builder.Append('\\'); continue }
            '=' { [void]$builder.Append('\='); continue }
            ':' { [void]$builder.Append('\:'); continue }
            '#' { [void]$builder.Append('\#'); continue }
            '!' { [void]$builder.Append('\!'); continue }
            "`t" { [void]$builder.Append('\t'); continue }
            "`r" { [void]$builder.Append('\r'); continue }
            "`n" { [void]$builder.Append('\n'); continue }
            "`f" { [void]$builder.Append('\f'); continue }
        }
        if ($index -eq 0 -and $character -eq ' ') {
            [void]$builder.Append('\ ')
            continue
        }
        if ($code -lt 0x20 -or $code -gt 0x7E) {
            [void]$builder.Append(('\u{0:X4}' -f $code))
        }
        else {
            [void]$builder.Append($character)
        }
    }
    return $builder.ToString()
}

function Assert-UsableSigningPassword([string]$Name, [string]$Value) {
    if ([string]::IsNullOrEmpty($Value)) {
        throw "$Name cannot be empty."
    }
    if ($Value -match '[\x00-\x1F\x7F]') {
        throw "$Name contains a control character. Type it or paste it with the console context menu; do not use Ctrl+V in the hidden prompt."
    }
}

if (-not (Test-Path -LiteralPath $keystorePath -PathType Leaf)) {
    throw 'The authorized release keystore was not found at C:\Keys\Prestazo\prestazo-upload-keystore.jks.'
}

Write-Host 'Prestazo release signing configuration'
Write-Host 'Passwords are entered locally and are not displayed.'
$passwordSecure = Read-Host 'Keystore and alias password' -AsSecureString
$passwordConfirmationSecure = Read-Host 'Confirm password' -AsSecureString
$password = Convert-SecureStringToPlainText $passwordSecure
$passwordConfirmation = Convert-SecureStringToPlainText $passwordConfirmationSecure

try {
    Assert-UsableSigningPassword 'Signing password' $password
    Assert-UsableSigningPassword 'Password confirmation' $passwordConfirmation
    if ($password -cne $passwordConfirmation) {
        throw 'The password confirmation does not match.'
    }

    # This is the standard Flutter/Gradle local configuration. The passwords
    # are never passed as process arguments or printed to the console.
    $properties = @(
        'storeFile=C:/Keys/Prestazo/prestazo-upload-keystore.jks'
        "storePassword=$(ConvertTo-JavaPropertiesValue $password)"
        "keyPassword=$(ConvertTo-JavaPropertiesValue $password)"
        'keyAlias=prestazo'
    )
    [System.IO.File]::WriteAllLines(
        $propertiesPath,
        $properties,
        [System.Text.UTF8Encoding]::new($false)
    )

    Write-Host 'android/key.properties created locally for release signing.'
    Write-Host 'Gradle will use alias prestazo; no debug signing fallback is configured.'
    Write-Host 'The AAB fingerprint must be verified after the release build.'
}
catch {
    Remove-Item -LiteralPath $propertiesPath -Force -ErrorAction SilentlyContinue
    throw
}
finally {
    $password = $null
    $passwordConfirmation = $null
    $passwordSecure = $null
    $passwordConfirmationSecure = $null
}
