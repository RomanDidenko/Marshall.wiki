<p>Marshall UI classes have the following structure:</p>
 
 * `PluginManager` - container of implemented plugins
  * `PluginBase` - base class for every implemented plugin, contains collection of view that plugin can display
    * `ViewBase` - base class that implements view, that plugin can show, contains collection of `WorkItems` (commands) that the view can perform.
      * `WorkItemBase` - base class that implements action that can be performed by view 
  
<p>Every mention above class can be (and almost always should be) decorated with `SecurityContainerUserRightAttribute` to specify what role user should have to be able to interact with instance of the class: in case of view, user would not be able to see view if he has no correspondent role in place, in case of `WorkItem`, user would be able to execute (to see) it if he has no correspondent role in place:</p>

``` C#
[SecurityContainerUserRight(TradeCreditRoles.PolicyPlugIn)]
public class PolicyPlugIn : PluginBase
{
    ....
{
```

It is recommended to create separate class with roles for every plugin or/and logically separated functionality.
<p>Let us discus implementation of every component one by one.</p>

<h2 id="ui-plugin-implementation"><a href="http://innojhb01.bbdnet.bbd.co.za/MarshallGuidelines/#TOC">UI Plugin implementation</a></h2>
<p>Main requirements to plugins implementation</p>
 
 * class must be implemented in new project; 
 * class constructor should initialize only components that potantialy can be accessed before plugin would be first time selected by user. For example plugin implements a view that responsible for loading and showing Credit Policy. To be able to open the policy from any other plugin in system via sending message to the view, the view should be initialized already and wait for the message; 
 * class should be decorated with `SecurityContainerUserRightAttribute` specifying which role user has to have to access plugin; 
 * class should override `Id`, `Name`, `Icon` and `ActiveActions` properties to provide relevant plugin information
 
 * `Id` - unique identifier of the instance in system. If it is expected to have few instances of the same class, `Id` property should return unique value for every instance; 
 * `ActiveActions` - navigation control that is show on left-side of Marshall UI and should give user oportunity to navigate between plugin's views. It is recommended to use `NavigationControl` class as navigation control; 
  
 * class has to override `Dispose` method to clean up all resourses that being created by class: views, navigation etc. 
 * class can override `InitializePlugIn` class to perform initialization of plugin view, navigation control etc. Method can be called few times by system and to prevent multitimes initialization `IsPluginInitialized` should be checked: 
 
<pre class="sourceCode cs"><code class="sourceCode cs">
    <span class="kw"><span class="keyword">public</span></span> <span class="kw"><span class="keyword">override</span></span> <span class="dt"><span class="keyword">void</span></span> <span class="fu">InitializePlugIn</span>()
    {
        <span class="kw"><span class="keyword">if</span></span> (!<span class="kw"><span class="keyword">this</span></span>.<span class="fu">IsPluginInitialized</span>)
        {
            <span class="co"><span class="comment">// SearchView already initialized to be able to open policy</span></span>
            <span class="co"><span class="comment">// from any plugin in system with sending special message</span></span>
            <span class="kw"><span class="keyword">this</span></span>.<span class="fu">navigation</span> = <span class="kw"><span class="keyword">new</span></span> <span class="fu">NavigationControl</span>(<span class="kw"><span class="keyword">this</span></span>.<span class="fu">SearchView</span>);

            <span class="kw"><span class="keyword">base</span></span>.<span class="fu">InitializePlugIn</span>();
        }
    }</code></pre>