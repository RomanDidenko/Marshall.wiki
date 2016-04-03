# Deployment

To deploy reports to local server "DatabasesAndReports\Reports\deploy.cmd" batch file should be run with destination server name as a parameter.
There are few batch files to perform deployment to different servers. One of them is localhost.cmd.
Deployment process:
- deletes all reports on the server
- load a report from **ReportsList.txt** file
- if applyGlobalization is set to true (in PublishLombardReports.rss file), adds Culture nullable string parameters
- deploys a report to the destination server
- sets a report data source
- sets a report RDCE property to GenericReportTransformer that enables report dynamic transformations with Lombard.ReportingServices.DictionaryTranslaterTransformation (Innosys.ReportingServices.GenericReportTransformer).

To register a report to be deployed to a reporting services, a report entry should be added to the ReportsList.txt file in next format:

> Report Name, Folder Name where report rdl file is located, Folder name where to deploy report to

For example:

> Invoice_Surety_G5_GCost_LetterHead, Lombard Reports/Finance, Finance

To ignore a line in the ReportsList.txt file, add '--' to the line:

> -- Risk    
-- BondDetailSubReport,Surety/Lombard Reports/Risk, Risk

# Reporting Services configuration

To enable reports translation reporting services must be preconfigured.
To do this **LICMarshall\InfrastructureServices\ReportingServices\Deployment\Deploy.ps1** or LICMarshall\InfrastructureServices\ReportingServices\Deployment\Deploy-Remote.ps1 powershell script should be exected.
The script 
- copies dll files from LICMarshall\InfrastructureServices\ReportingServices\Deployment\Binaries folder into a reporting service bin folder (project should be built to have required dll files in source folder);
- transforms reporting service configuration files with transformations available in LICMarshall\InfrastructureServices\ReportingServices\Deployment\Transformations folder.

After reporting services configuration is done, a report Culture parameter is used to load a dictionary file withing local Document Management service and perform translation of a report text boxes (\<TextRun>\<Value>TEXT\</Value>\</TextRun>) that does not start with '=' (\<TextRun>\<Value>='TEXT' + Now()\</Value>\</TextRun>).

The url format to download a dictionary file is specified in rsreportserver.config file:
http://localhost/Surety.Innosys.DocumentManagement.Service?type=117&amp;indexType=37&amp;indexValue={0}
where indexValue is a culture name to perform translation to.

## Report text format
Innosys.Reports assembly implements Text class with Format and MultiFormat methods.
The assembly should be deployed to RepotingService to be available for a report. Lombard.ReportingServices project contains Deploy.ps1 script that does all required deployments and configurations.

A report developer has to add assembly reference to a report to be able to use Text class: https://msdn.microsoft.com/en-us/library/ms155974.aspx

**Assembly should be added without version just with name**:
```xml
  <CodeModules>
    <CodeModule>Innosys.Reports</CodeModule>
  </CodeModules>
```

**Format** method supports formatting with standard .Net format string plus few custom one:
- supported currency formatting with specific currency symbol: Text.Format("Total: {0:c2:M$}", 2000.1234) -> "Total: M$2000.12" (for en-ZA culture);
- supported formatting of the text with arguments translation: Text.Format("State: {0:TR}", Record.State) -> "Estado: Aprobado" (for es-ES and Record.State equal to 'Approved' state);
- format method translates format mask with culture specific dictionary if any found with the document management service

**MultiFormat** method allows to execute subsequent formats. Primary use case is to facilitate currency formatting.
- Text.MultiFormat("Total: {{0:c2:{0}}} on {{1:d}}", New Object() { Record.CurrencySymbol }, New Object() { Record.Amount, Record.Date }) -> "Total: 2000.12M$ on 10/10/2012"

It is important to not use strings outside Format and MultiFormat methods as they would not be translated. Currency formater works only with these methods.
Format and MultiFormat methods may contain format string like "text a" + vbLf + "text b" if multi line text should be formated.

## Report translation logs
Reports translation functionality logs information into reporting services logs folder:
"c:\Program Files\Microsoft SQL Server\MSRS12.MSSQLSERVER\Reporting Services\LogFiles\Lombard.ReportingServices.xxx.log".
Logging level can be adjusted in ReportServer\web.config file, logger minlevel should be changed to "Info" (default value is "Error")