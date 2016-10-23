Marshall Globalization project has a goal to provide ability to
- display text resources in a localization according to provided culture without system restart;
- spot missing resources used in code latest during compilation.

### Implementation and usage of text resources

- Text resources that are used in code (except auto-generated UI Control code) are organized in Resource (*.resx) files
- A text resource should be accessible by a resource key for current thread culture or dedicated resource method that accept a culture




 using Resource Designer auto-generated class
# 


reference text resources by auto generated resource keys to 

Marshall globalization requires all text resources to be located in resource files.

Marshall system extends 
A resource in a Resource \*.resx file can be accessed with correspondent auto-generated \*.Designer.cs Designer class.
In Marshall, standard Designer class is replaced with customized class that utilizes *Lombard.Common.Globalization.TextDictionary* class to perform a text resource translation in run-time.

A Resource Designer class is generated according to two text templates located in the 'Solution Items' folder in the Marshall solution:
- ResourceClassBodyTemplate.txt
- ResourceClassTemplate.txt

![Resource Class Text Templates](Resource-Designer-text-template-files.png)

To generate a Designer class according to templates, a Resource file should have **MSBuild:ResourceClassGenerator specified as Custom Tool**:

![Resource file Custom Tool as MSBuild-ResourceClassGenerator](ResourceCustomTool-MSBuild-ResourceClassGenerator.png)

Innosys.ResourceClassGenerator nuget package must be installed on every solution project.
The nuget package is implemented as part of Innosys projects.

Marshall CI build process verifies that every Resource \*.resx file with non empty Custom Tool has MSBuild:ResourceClassGenerator specified (see TFSBuild.proj, VerifyProjectFiles task with its ProhibitedRegex configuration).

During a build, Marshall project regenerates a Designer file if Resource file, project file or designer class template file last written date is later than the Designer one. It is done by Innosys.ResourceClassGenerator.targets registered in a project.
