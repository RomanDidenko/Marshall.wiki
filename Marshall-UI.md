<p>Marshall UI classes has next structure:</p>
<ul>
<li><p><em>PluginManager</em> - container of implemented plugins</p>
<ul>
<li><p><em>PluginBase</em> - base class for every implemented plugin, contains collection of view that plagin can display</p>
<ul>
<li><p><em>ViewBase</em> - base class that implements view, that plugin can show, contains collection of workitems (commands) that the view can perform</p>
<ul>
<li><em>WorkItemBase</em> - base class that implements action that can be performed by view</li>
</ul></li>
</ul></li>
</ul></li>
</ul>
<p>Every mention above class can be (and almost always should be) decorated with <em>SecurityContainerUserRightAttribute</em> to specify what role user should have to be able to interact with instance of the class: in case of view, user would not be able to see view if he has no correspondent role in place, in case of workitem, user would be able to execute (to see) it if he has no correspondent role in place:</p>
<pre class="sourceCode cs"><code class="sourceCode cs">    [<span class="fu">SecurityContainerUserRight</span>(TradeCreditRoles.<span class="fu">PolicyPlugIn</span>)]
    <span class="kw"><span class="keyword">public</span></span> <span class="kw"><span class="keyword">class</span></span> PolicyPlugIn : PluginBase</code></pre>
<p>It is recommended to create separate class with roles for every plugin or/and logicaly separated functionality.</p>
<p>Let us discus implementation of every component one by one.</p>
<h2 id="ui-plugin-implementation"><a href="http://innojhb01.bbdnet.bbd.co.za/MarshallGuidelines/#TOC">UI Plugin implementation</a></h2>
<p>Main requirements to plugins implementation</p>
<ul>
<li>class must be implemented in new project;</li>
<li>class constructor should initialize only components that potantialy can be accessed before plugin would be first time selected by user. For example plugin implements a view that responsible for loading and showing Credit Policy. To be able to open the policy from any other plugin in system via sending message to the view, the view should be initialized already and wait for the message;</li>
<li>class should be decorated with <em>SecurityContainerUserRightAttribute</em> specifing wich role user has to have to access plugin;</li>
<li>class should override <em>Id</em>, <em>Name</em>, <em>Icon</em> and <em>ActiveActions</em> properties to provide relevant plugin information
<ul>
<li><em>Id</em> - unique identitifier of the instance in system. If it is expected to have few instances of the same class, <em>Id</em> property should return unique value for every instance;</li>
<li><em>ActiveActions</em> - navigation control that is show on left-side of Marshall UI and should give user oportunity to navigate between plugin's views. It is recommended to use <em>NavigationControl</em> class as navigation control;</li>
</ul></li>
<li>class has to override <em>Dispose</em> method to clean up all resourses that being created by class: views, navigation etc.</li>
<li>class can override <em>InitializePlugIn</em> class to perform initialization of plugin view, navigation control etc. Method can be called few times by system and to prevent multitimes initialization <em>IsPluginInitialized</em> should be checked:</li>
</ul>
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