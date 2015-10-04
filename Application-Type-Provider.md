Every workflow type has to have a class that manages a workflow processing. The class has to implement *IApplicationTypeProvider* interface.

When workflow has to be **saved without status change** *Application Manager* executes *IApplicationTypeProvider* interface methods in next order:

1. **ValidateApplicationBeforeSaved**: workflow validation should be performed. If validation fails, method returns false and populates business errors collection, processing is interrupted;

2. **BeforeApplicationSaved**: method should execute actions related to workflow saving like custom workflow change tracking etc;

3. **BeforeApplicationCreated**: method executed if workflow is new. Similar to previous method with the fact new application would be saved;

4. **GetApplicationDataForSaving**: method has to return data container class to be xml serialized and saved into database;

5. **AfterApplicationSaved**: method should execute actions related to workflow saving that with saved in database workflow to satisfy foreign key constraints in database;

After this workflow would be reloaded.

***

On **workflow loading** *Application Manager* executes *IApplicationTypeProvider* interface methods in next order:

1. **AfterApplicationLoaded**: method has to initialize workflow data based on deserialized xml data.

***

When workflow has to be **saved with status change** *Application Manager* executes *IApplicationTypeProvider* interface methods in next order:

1. **ValidateApplicationBeforeStateChanged**: workflow validation should be performed. If validation fails, method returns false and populates business errors collection, processing is interrupted;

2. **BeforeApplicationStateChanged**: method should execute actions related to workflow status change like new bond or invoices creation etc;

3. Operations that corresponds to workflow saving without state change would be executed next;

4. **AfterApplicationStateChanged**: method should execute actions related to workflow state change with saved in database workflow to satisfy foreign key constraints in database;