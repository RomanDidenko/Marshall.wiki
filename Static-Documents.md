## Static Files

Marshall use some files stored with the Document Management Service. 
Files are cached on client UI side and changes are tracked by file CRC32 check-sum.

There are few types of files:
- dictionaries with phrases
- icons for facility securities (not sure)
- Lombard email logo image

## Deployment

Marshall solution, **Document Management Service project** contains **Deployment folder** with
- all required files in **Files folder**;
- **Deploy.ps1** powershell script that sends files to the Document Management Service to be stored with the service. Script accepts one parameter that define the name of the server where http://{server-name}/Surety.Innosys.DocumentManagement.Service service is hosted. Default value when parameter is not specified is **localhost**
- **files-description.csv** with description if available files and their parameter in next form:

```
Icons\Generic Green 16x16.png     | documentTypeId=77   | Index1Type=28 | Index1Value=FIT260809091132HSSDV921153400
Icons\Generic Orange 16x16.png    | documentTypeId=77   | Index1Type=28 | Index1Value=FIT260809091158HSSDV188500572

Dictionaries\dictionary-en.xml    | documentTypeId=116  | Index1Type=37 | Index1Value=en-US
Dictionaries\dictionary-en.xml    | documentTypeId=116  | Index1Type=37 | Index1Value=en
```

It is possible to specify more then one index value defining (Index(n)Type, Index(n)Value) pairs.

It is important to not include files under Deployment folder into output artifacts: files should have 
- Build Action = None 
- Copy to Output Directory = Do not copy.

Marshall deployment process execute Deploy.ps1 script every deployment and **replaces existing files** in Document Management Service with files stored in the project.

[Postman](https://app.getpostman.com/run-collection/700804f2b898d18b5f3f) shows you queries that are used to work with Static Documents.