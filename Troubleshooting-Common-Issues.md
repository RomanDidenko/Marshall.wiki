##Visual Studio

* **Some projects in the Solution fail to load**

  Check the Output window. If it is filled with errors such as "The Web Application Project `Lombard.GeneralAndCommercialWebServices` is configured to use IIS.  Unable to access the IIS metabase. You do not have sufficient privilege to access IIS web sites on your machine.", close Visual Studio, and run it as Administrator.

##IIS

* **HTTP 500.19**

 This occurs when a Marshall service attempts to set a configuration option that is designated as "Read Only" by IIS. To resolve this, open IIS Manager, select your server (not your Default Web Site), and select "Feature Delegation". In the displayed list, ensure that the following settings are in effect:

  * Authentication - Anonymous: Read/Write
  * Authentication - Basic: Read/Write
  * Authentication - Forms: Read/Write
  * Authentication - Windows: Read/Write. **Important: if this option in not in the list, see "Enabling Windows Authentication".**
  * SSL Settings - Read/Write

 After changing the above settings, restart the IIS web server.

* **All requests to Marshall services (ServiceHost, etc) result in HTTP 404 errors**

 This error can be caused by Skype listening on port 80 and 443, which interferes with IIS and anything hosted on it. To resolve this, launch Skype, go to `Tools -> Options -> Advanced -> Connection` and uncheck the "Use port 80 and 443 for additional incoming connections" option.

![](SkypeAdvancedSettings.PNG)

* **Enabling Windows Authentication**

 Windows Authentication is an optional feature of most versions of Windows. It is not installed by default. To install it, open the Start Menu and search for `Turn Windows features on or off`. In the displayed list, expand `Internet Information Services -> World Wide Web Services -> Security` and check "Windows Authentication".

<table>
<tr>
<td><img src="Warning.png" width="64"/> </td>
<td> <b>Windows Authentication is only available in Professional (or higher) versions of Windows. Windows Home Edition does not have this feature, and it is required for Marshall to run.</b></td>
</tr>
</table>

##SQL

* **SqlException: _Execution of user code in the .NET Framework is disabled. Enable "clr enabled" configuration option._** 

 The `clr_enabled` setting must be switched on in the Surety_Marshall database. To do this, locate the `Restore Surety Marshall.sql` script in the `Production Tools\SQL\Restore` folder. Inside, locate and run the following lines in the script:

``` sql
ALTER DATABASE Surety_Marshall SET TRUSTWORTHY ON;
go

exec sp_configure 'show advanced options', 1;
exec sp_configure 'clr_enable','1';
exec sp_configure 'show advanced options', 1;
exec sp_configure 'Ole Automation Procedures', 1;
exec sp_configure 'lightweight pooling', 0;
GO
RECONFIGURE;
GO 

```