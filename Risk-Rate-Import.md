1. Locate **RiskRatesImport** folder in sources
2. Be sure have installed [2007 Office System Driver: Data Connectivity Components] (http://www.microsoft.com/en-us/download/confirmation.aspx?id=23734)
3. Edit RiskRatesImport\Configuration\\**Configuration.dtsConfig** and specify next values:
*  `<Configuration ConfiguredType="Property" Path="\Package.Connections[KI Source Excel].Properties[ExcelFilePath]" ValueType="String">` - path to the xls file with data
* `<Configuration ConfiguredType="Property" Path="\Package.Connections[Marshall Database].Properties[ConnectionString]" ValueType="String">` - connection string to destination TradeCredit database
* `<Configuration ConfiguredType="Property" Path="\Package.Variables[User::IsKIRates].Properties[Value]" ValueType="Boolean">` - value that indicates whether new rates should be imported as KI (-1) or Lombard (0) rates
* `<Configuration ConfiguredType="Property" Path="\Package.Variables[User::RiskRatesDate].Properties[Value]" ValueType="DateTime">` - date of Risk Rates, provided by Lombard
4. Edit xml file provided in configuration above. It should have:
 * in first row, column A and B, column headers **Debtor_Unique_Number** and **KI_Score**
 * in column A - debtor DBC_UNIQ_NUM
 * in column B - Risk Rate from 0 to 9 or 91
 * be sure any cells in spreadsheet that does not contain data or header title have no values, even spaces can cause issues
There is example xls data file: RiskRatesImport\Configuration\**DataTemplate.xlsx**
5. Start SSIS package: RiskRatesImport\**Package.dtsx**
6. On Configurations section add configuration edited above (Configuration.dtsConfig file)
7. On Execution Options section tick 
 * **'Fail package on validation warnings'**
 * **'Validate package without execution'**
8. Be sure sql server can be accessed with provided sql connection string as well as xls file from the machine where SSIS package is started
9. Execute package clicking on Execute button
10. If you see next screen you have to execute step #2:
11. If you see no errors, untick 'Validate package without execution' on Execution Options section and Execute package again clicking on Execute button
12. To be sure rates imported well query them on destination server:
```sql
SELECT *
FROM rsk.RISKRATES
WHERE RRR_DATE = CAST(GETDATE() AS DATE)
```