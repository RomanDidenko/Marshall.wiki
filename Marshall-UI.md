Marshall UI classes have the following structure:
 
 * `PluginManager` - Contains all implemented plugins. Only a single `PluginManager` exists in the Marshall System.
  * `PluginBase` - base class for every implemented plugin. Each plugin contains a collection of views that the plugin can display.
    * `ViewBase` - base class that implements views, to be displayed by a plugin. Each view contains a collection of `WorkItems` (commands) that the view can perform.
      * `WorkItemBase` - base class that implements a single action that can be performed by a view.
  
Every mention above class can be (and almost always should be) decorated with `SecurityContainerUserRightAttribute` to specify what role user should have to be able to interact with instance of the class: in case of view, user would not be able to see view if he has no correspondent role in place, in case of `WorkItem`, user would be able to execute (to see) it if he has no correspondent role in place:

``` C#
[SecurityContainerUserRight(TradeCreditRoles.PolicyPlugIn)]
public class PolicyPlugIn : PluginBase
{
    ....
{
```

It is recommended to create separate class with roles for every plugin or/and logically separated functionality.
Let us discuss implementation of every component one by one.


## UI Plugin implementation

The main requirements to keep in mind when implementing plugins are the following:
 
 * The class must be implemented in new project; 
 * The class constructor should initialize only components that potentially can be accessed before plugin would be selected for the first time by a user. For example, suppose a plugin implements a view that's responsible for loading and showing Credit Policies. To be able to open the policy from any other plugin in the system by sending a message to the view, the view should be initialized already and wait for such a message.
 * The class should be decorated with `SecurityContainerUserRightAttribute` specifying which role user needs to access the plugin.
 * The class should override the `Id`, `Name`, `Icon` and `ActiveActions` properties to provide relevant plugin information. 
   * `Id` - This is the unique identifier of the instance in the system. If it is expected to have multiple instances of the same class, the `Id` property should return a unique value for every instance.
   * `Name` - This is a descriptive name of the plugin that is shown to users. 
   * `Icon` - This is the icon graphic that is displayed next to the plugin's name on the plugin list.
   * `ActiveActions` - This propery is a navigation control that is shown on left-side of Marshall UI and should give the user the ability to navigate between the plugin's views. It is recommended to use a `NavigationControl` class for `ActiveActions`. 
  
 * The class has to override the `Dispose` method to clean up all resources that were created by the class, including views, navigation etc. 
 * The class can override the `InitializePlugIn()` method to perform initialization of plugin views, navigation control etc. The method can be called multiple times by the system. To prevent a plugin from being initialized multiple times unnecessarily, the `IsPluginInitialized` property should be checked, as shown below:
 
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