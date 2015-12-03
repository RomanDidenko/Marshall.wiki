![](Stub.png)

## Using a script

A Powershell script is available to install all the required certificates. It is located in the 'Production Tools\Certificates' folder, with the name `install.ps1`. If this script fails to install the certificates correctly. use the below manual method instead.

## Manual Method
 * Open the Microsoft Management Console (mmc.exe, directly from the Start menu search box).
 * Select File -> Add/Remove Snap-in.
 * In the dialogue window that displays, select _Certificates_ and click on _Add_. This will open another dialogue window.
 * The next dialogue window, select _Computer Account_, then _Local Computer_. After completing this step, the management console should look like this:
 ![](mmcScreenshot.png)
 * Once the management console is set up to display security certificates, the next step is to import the Lombard and External Users security certificates. To import a certificate, right click on the destination category (referred to as a 'store'), and select _"All Tasks -> Import..."_. Next browse to the certificate file (.pfx) and select it. **When prompted for a password, enter `InnoSauce`.**
 * There are four certificates, all located in the 'Production Tools\Certificates' folder. These certificates should be imported into the following stores:
  * In the `Personal\Certificates` store, import the `ExternalUsersService` and `LombardSTS` certificates.
  * In the `Trusted People\Certificates` store, import the `ExternalUsersService` and `LombardSTS` certificates (these certificates are used twice).
  * In the `Trusted Root Certification Authorities\Certificates` store, import the `Lombard Root Authority` and `ExternalUsersService Root Authority` certificates.