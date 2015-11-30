Every workflow (or application) type must have a class that manages processing of workflows of that particular type. Such a class is known as an _application type provider_. An application type provider class has to implement the `IApplicationTypeProvider` interface.

## Saving Workflows

Whenever a workflow has to be saved **without a change to its status**, The *Application Manager* executes methods found in the `IApplicationTypeProvider` interface in the following order:

1. `ValidateApplicationBeforeSaved`: Workflow validation should be performed. If validation fails, the method should return false and populate the business errors collection. The remaining steps will only occur if the workflow passes validation.

2. `BeforeApplicationSaved` (for existing workflows only): This method should execute actions related to workflow saving, such as custom workflow change tracking, etc.

3. `BeforeApplicationCreated` (for new workflows only): This method is similar to the previous method.

4. `GetApplicationDataForSaving`: This method has to return a serializable data container object. This object will be XML serialized and saved into the database, in the `APP_DATA` column of the `app.APPLICATIONS` table.

5. `AfterApplicationSaved`: This method should execute actions related to workflow saving that should occur after the workflow itself is saved, such as actions to satisfy foreign key constraints in the database.

Most of the above methods accept the application to be saved, a database context, and a collection of `BusinessError` objects as arguments. After these steps, the workflow should be reloaded.

Whenever a workflow has to be saved **including a change to its status**, the *Application Manager* executes methods found in the `IApplicationTypeProvider` interface in the following order:

1. Workflow validation should be performed. If validation fails, the method should return false and populate the business errors collection. The remaining steps will only occur if the workflow passes validation.

2. `BeforeApplicationStateChanged`: This method should execute actions related to workflow status changes, such as the creation of new bonds or invoices.

3. Next, the steps that are related to saving a workflow without a state change would be executed.

4. `AfterApplicationStateChanged`: This method should execute actions related to workflow state changes after the workflow itself is saved, such as actions to satisfy foreign key constraints in the database.

## Loading Workflows

When a workflow is loaded, the *Application Manager* executes *IApplicationTypeProvider* interface methods in next order:

1. `AfterApplicationLoaded`: method has to initialize workflow data based on deserialized XML data.
