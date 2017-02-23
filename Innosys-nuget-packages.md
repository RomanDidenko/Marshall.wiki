To publish changes made in Innosys projects follow next steps:

1. Increase modified assembly version: increase 3rd version number if a change is backward compatible, 2nd version number if a change requires client code update or changes behavior.

2. Update 'release-notes.md' release note file. If one is not available yet - create new file. The file example with release notes format can be found in Innosys.DocumentManagement.Service project.

3. Some assemblies belong to a nuget package of 'parent' project when it makes no sense to use them stand alone. For example, Innosys.DocumentManagement.DataAccess is part of Innosys.DocumentManagement.Service nuget package. Any changes in the DataAccess project will lead to assembly version update in the Service project. 

4. After code review and testing, use InnoSource\.nuget\build-release-packages.cmd to build packages and then InnoSource\.nuget\publish-packages.cmd to publish them. Keep in mind only packages with updated version will be published successfully