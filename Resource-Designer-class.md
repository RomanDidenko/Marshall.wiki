Marshall Globalization project has a goal to provide ability to
- display text resources in a translation according to provided culture without system restart;
- spot missing resources used in code not later than code compilation;
- translation of text resources can be maintained by professional translators and require no development time;
- a professional translator should translate every unique phrase only once;
- it should be possible to change translations without system deployment.

To implement outlined requirements few capabilities were implemented in Marshall System:
- Dictionary of unique phrases used in system stored in a culture related file
- Access to resources from Resource Files (*.resx) with auto-generated Resource Designer Class using resource key or method
- UI Control component to perform Control Resource translation according to UI thread culture
- SSRS report translation according to phrase dictionaries for requested culture

- all text resources are organized in Resource (*.resx) files
- every text resource that intended to be accessed in the code (not in auto-generated UI Control Designer classes) has correspondent auto-generated Designer class.
- Resource Designer class exposures text resources via 
 -- Properties (returns thread current culture translation)
 -- Indexer that accepts resource key
 -- Method that accepts a culture to get translation for
- Resource Designer class provides a key for every resource in Resource file
- Resource Designer class is synchronized with correspondent Resource file by Visual Studio after Resource file modification or by MSBuild during build process
- Resource Designer class utilizes translation dictionaries to perform phrase translation. 



### Implementation and usage of text resources

- Text resources that are used in code (except auto-generated UI Control code) are organized in Resource (*.resx) files
- A text resource should be accessible by a resource key for current thread culture or dedicated resource method that accept a culture

``` C#
[Export(typeof(WordingTemplateManager))]

```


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
