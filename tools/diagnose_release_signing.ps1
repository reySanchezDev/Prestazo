$ErrorActionPreference = 'Stop'

$projectRoot = Split-Path -Parent $PSScriptRoot
$propertiesPath = Join-Path $projectRoot 'android\key.properties'
$keystorePath = 'C:\Keys\Prestazo\prestazo-upload-keystore.jks'
$temporaryDirectory = Join-Path ([System.IO.Path]::GetTempPath()) ('prestazo-signing-diagnostic-' + [guid]::NewGuid().ToString('N'))
$sourcePath = Join-Path $temporaryDirectory 'PrestazoSigningDiagnostic.java'

if (-not (Test-Path -LiteralPath $propertiesPath -PathType Leaf)) {
    throw 'android/key.properties was not found. Run configure_release_signing.ps1 first.'
}
if (-not (Test-Path -LiteralPath $keystorePath -PathType Leaf)) {
    throw 'The authorized release keystore was not found.'
}

$gradleVersionOutput = (& (Join-Path $projectRoot 'android\gradlew.bat') -version 2>&1 | Out-String)
$jvmMatch = [regex]::Match($gradleVersionOutput, 'Daemon JVM:\s+(.+?)\s+\(')
if (-not $jvmMatch.Success) {
    throw 'Could not determine the Gradle daemon JDK.'
}

$javaHome = $jvmMatch.Groups[1].Value.Trim()
$javaExe = Join-Path $javaHome 'bin\java.exe'
$javacExe = Join-Path $javaHome 'bin\javac.exe'
if (-not (Test-Path -LiteralPath $javaExe) -or -not (Test-Path -LiteralPath $javacExe)) {
    throw 'The JDK used by Gradle does not contain java.exe and javac.exe.'
}

$javaSource = @'
import java.io.FileInputStream;
import java.security.Key;
import java.security.KeyStore;
import java.security.PrivateKey;
import java.util.Properties;

public final class PrestazoSigningDiagnostic {
    private static void report(String name, String value) {
        if (value == null) {
            System.out.println(name + ": missing");
            return;
        }
        boolean hasControl = false;
        boolean hasLeadingOrTrailingWhitespace = !value.equals(value.trim());
        for (int i = 0; i < value.length(); i++) {
            if (Character.isISOControl(value.charAt(i))) {
                hasControl = true;
            }
        }
        System.out.println(name + ": length=" + value.length()
            + ", controlChars=" + hasControl
            + ", leadingOrTrailingWhitespace=" + hasLeadingOrTrailingWhitespace);
    }

    public static void main(String[] args) throws Exception {
        Properties properties = new Properties();
        try (FileInputStream input = new FileInputStream(args[0])) {
            properties.load(input);
        }

        String storePath = properties.getProperty("storeFile");
        String storePassword = properties.getProperty("storePassword");
        String keyPassword = properties.getProperty("keyPassword");
        String alias = properties.getProperty("keyAlias");
        report("storePassword", storePassword);
        report("keyPassword", keyPassword);
        report("keyAlias", alias);

        if (storePath == null || storePassword == null || keyPassword == null || alias == null) {
            throw new IllegalStateException("Required signing property is missing.");
        }

        KeyStore store = KeyStore.getInstance("JKS");
        try (FileInputStream input = new FileInputStream(storePath)) {
            store.load(input, storePassword.toCharArray());
        }
        System.out.println("keystore: accessible");

        Key key = store.getKey(alias, keyPassword.toCharArray());
        if (!(key instanceof PrivateKey)) {
            throw new IllegalStateException("The alias does not resolve to a private key.");
        }
        System.out.println("alias: private-key-accessible");
        System.out.println("java: " + System.getProperty("java.version"));
    }
}
'@

try {
    New-Item -ItemType Directory -Path $temporaryDirectory -Force | Out-Null
    [System.IO.File]::WriteAllText($sourcePath, $javaSource, [System.Text.UTF8Encoding]::new($false))
    & $javacExe -d $temporaryDirectory $sourcePath
    if ($LASTEXITCODE -ne 0) {
        throw 'The Java diagnostic could not be compiled with the Gradle JDK.'
    }

    & $javaExe -cp $temporaryDirectory PrestazoSigningDiagnostic $propertiesPath
    if ($LASTEXITCODE -ne 0) {
        throw 'Java Properties/KeyStore diagnostic failed. No release build was started.'
    }
    Write-Host 'Release signing diagnostic passed with the same JDK used by Gradle.'
}
finally {
    Remove-Item -LiteralPath $temporaryDirectory -Recurse -Force -ErrorAction SilentlyContinue
}
