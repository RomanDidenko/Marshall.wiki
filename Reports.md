# Deployment

To deploy reports to local server "DatabasesAndReports\Reports\deploy.cmd" batch file should be run with destination server name as parameter.
There are few batch file to perform deployment to different servers. One of them is localhost.cmd.
Deployment process:
- deletes all reports on the server
- load a report from ReportsList.txt file
- if applyGlobalization is set to true (in PublishLombardReports.rss file), adds Culture nullable string parameters
- deploys a report to the destination server
- sets a report data source
# Reporting Services configuration