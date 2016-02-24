A resource in a Resource \*.resx file can be accessed with correspondent auto-generated \*.Designer.cs Designer class.
In Marshall standard Designer class is replaced with customized version that uses *Lombard.Common.Globalization.TextDictionary* to perform resource text translation in run-time.

Designer class is generated based on two text templates located in 'Solution Items' solution folder:
- ResourceClassBodyTemplate.txt
- ResourceClassTemplate.txt

A developer must specify MSBuild:ResourceClassGenerator as Custom Tool for a Resource \*.resx file to have correct Designer class generated:

![Resource file Custom Tool as MSBuild-ResourceClassGenerator](ResourceCustomTool-MSBuild-ResourceClassGenerator.png)

Marshall CI build process verifies that every Resource \*.resx file with non empty Custom Tool has MSBuild:ResourceClassGenerator specified.

During a build, Marshall project regenerates a Designer file if Resource file, project file or designer class template file last written date is later than the Designer one.
