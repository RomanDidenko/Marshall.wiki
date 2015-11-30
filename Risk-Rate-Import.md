1. Locate the **RiskRatesImport** folder, located in the Marshall source folder.
2. Ensure that the [2007 Office System Driver: Data Connectivity Components] is installed. It can be downloaded from here: (http://www.microsoft.com/en-us/download/confirmation.aspx?id=23734)
3. Edit `Configuration.dtsConfig` in the `Configuration` subfolder, and specify the following values:

 ``` xml
 <Configuration ConfiguredType="Property" Path="\Package.Connections[KI Source Excel].Properties[ExcelFilePath]" ValueType="String">` - path to the XLSX file containing risk rate data
 <Configuration ConfiguredType="Property" Path="\Package.Connections[Marshall Database].Properties[ConnectionString]" ValueType="String">` - connection string to destination TradeCredit database
 <Configuration ConfiguredType="Property" Path="\Package.Variables[User::IsKIRates].Properties[Value]" ValueType="Boolean">` - This value indicates whether new rates should be imported as KI (-1) or Lombard (0) rates
 <Configuration ConfiguredType="Property" Path="\Package.Variables[User::RiskRatesDate].Properties[Value]" ValueType="DateTime">` - date of the Risk Rates, provided by Lombard
 ```
4. Edit the XLSX file provided in the configuration above. It should have:
 * in the first row, column A and B, should contain the column headers. These headers should be `Debtor_Unique_Number` and `KI_Score`
 * in column A - debtor `DBC_UNIQ_NUM` values.
 * in column B - Risk Rate from 0 to 9 or 91.
 * Finally, ensure that any cells in spreadsheet that does not contain data or the column headers have no values in them. Even a single space can cause issues.
 An sample XLS data file is available here: `RiskRatesImport\Configuration\DataTemplate.xlsx`
5. Start the SSIS package, located here: `RiskRatesImport\Package.dtsx`
6. On the Configurations section add the `Configuration.dtsConfig` file edited above.
7. On the Execution Options section tick the **'Fail package on validation warnings'** and **'Validate package without execution'** options.
8. Ensure that the SQL server is accessible with the provided SQL connection string as well as the XLS file from the machine where the SSIS package is started.
9. Execute the package by clicking on the `Execute` button. If you see the following screen, go back to step 2: **MISSING**
10. If you see no errors, untick the **'Validate package without execution'** option on the Execution Options section and Execute package the again by clicking on the `Execute` button.
11. To verify whether the rates imported successfully, query them on the destination database using the following query:
```sql
SELECT *
FROM rsk.RISKRATES
WHERE RRR_DATE = CAST(GETDATE() AS DATE)
```