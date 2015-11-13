Marshall UI components have the following structure:
 
 * `PluginManager` - Contains all implemented plugins. Only a single `PluginManager` exists in the Marshall System.
  * `PluginBase` - base class that represents a plugin. Each plugin contains a collection of views that the plugin can display.
    * `ViewBase` - base class that represents views, to be displayed by a plugin. Each view contains a collection of `WorkItems` (commands) that the view can perform.
      * `WorkItemBase` - base class that represents a single action that can be performed by a view.
 
![] (MarshallUI.png) 

Every class mentioned above can be (and almost always should be) decorated with `SecurityContainerUserRightAttribute` to specify what role a user should have to be able to interact with that particular item. If the user does not have the appropriate role assigned, then the `Plugin`, `View` or `WorkItem` will not be visible to that user.

``` C#
[SecurityContainerUserRight(TradeCreditRoles.PolicyPlugIn)]
public class PolicyPlugIn : PluginBase
{
    ....
{
```

It is recommended to create separate classes to group roles for every plugin and/or logically separated functionality.

## UI Plugin implementation

The main requirements to keep in mind when implementing plugins are the following:
 
 * The class must be implemented in new project. 
 * The class constructor should initialize only components that can potentially be accessed before the plugin would be selected for the first time by a user. For example, suppose a plugin implements a view that's responsible for loading and showing Credit Policies. To be able to open the policy from any other plugin in the system by sending a message to the view, the view should be initialized beforehand and wait for such a message.
 * The class should be decorated with `SecurityContainerUserRightAttribute` specifying which role a user needs to access the plugin.
 * The class should override the `Id`, `Name`, `Icon` and `ActiveActions` properties to provide relevant plugin information. 
   * `Id` - This is the unique identifier of the instance in the system. 
   * `Name` - This is a descriptive name of the plugin that is shown to users. 
   * `Icon` - This is the icon that is displayed next to the plugin's name on the plugin list.
   * `ActiveActions` - This property is a navigation control that is shown on left side of the Marshall UI and should give the user the ability to navigate between the plugin's views. It is recommended to use a `NavigationControl` class for `ActiveActions`. 
  
 * The class has to override the `Dispose` method to clean up all resources that were created by the class, including views, navigation etc. 
 * The class can override the `InitializePlugIn()` method to perform initialization of plugin views, its navigation control etc. Note that the method can be called multiple times by the system. To prevent a plugin from being initialized multiple times unnecessarily, the `IsPluginInitialized` property should be checked, as shown below:
 
``` C#
public override void InitializePlugIn()
{
    if (!this.IsPluginInitialized)
    {
        // SearchView already initialized to be able to open policy
        // from any plugin in system by sending a special message
        this.navigation = new NavigationControl(this.SearchView);

        base.InitializePlugIn();
    }
}
```