## Code, assembly versions and nuget packages
Marshall project has some requirements to code, assembly versions and nuget packages.

Validation of the requirements is performed during the build.

Manual validation can be executed starting ".\LICMarshall\Solution Items\Perform-Code-Analysis.ps1" powershell script.

The script is part of primary Marshall solution and available in 'Solution Items' folder.

## Code style

Code style is validated by StyleCop. StyleCop check should be performed before code push. The build process performs code style validation and fails a build if any issues are found.