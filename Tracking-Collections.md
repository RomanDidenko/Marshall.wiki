<p>Two tracking collections where implemented to provide information about</p>
<ul>
<li>Added items</li>
<li>Removed items</li>
<li>Modified items (only in case of mutable objects)</li>
</ul>
<p><em>TrackingList&lt;T&gt;</em> provides mentioned information in case if <em>T</em> implements <em>ITrackableObject</em> interface.</p>
<p><em>SimpleTrackingList&lt;T&gt;</em> does not track changes made in item data and cannot give modified items. Should be used for not mutable objects. For example <em>structures</em>, simple types like <em>decimal</em>, <em>int</em> etc., <em>string</em>, any objects that not expected to be changed or its changes not important.</p>
<p>Both classes implement:</p>
<ul>
<li><em>IBindingList</em> and <em>ICancelAddNew</em> (as well as few common interfaces) and can be used in scenarios with bindings;</li>
<li><em>ITrackableObject</em> interface and provide information if collection has changes or not (<em>IsChanged</em> property, <em>HasNativeChanges</em> property always return false). <em>AcceptChanges</em> interface method revert collection data to its original state: removed objects would be restored, added objects would be removed, and modified objects data would be reverted to original one.</li>
<li><em>GetAddedItems</em>, <em>GetDeletedItems</em>, <em>GetChangedItems</em> methods gives collection of added, deleted and changed items that can be used on data saving functionality.</li>
<li><em>GetChanges</em> method returns new trackable collection that contains information about changes only: all unchanged items excluded. Such data can be send for saving: any unmodified data would be excluded.</li>
<li><em>Merge</em> method adds items and all changes (<em>added</em>, <em>deleted</em>, <em>modified</em> items) from one trackable collection to another.</li>
<li><em>Remove</em>, <em>Add</em> methods remove and add item to collection and collection become modified (<em>IsChanged</em> == true). Methods should be used as result of user editing activity: user deleted or added some items.</li>
<li><em>Attach</em>, <em>AttachRange</em>, <em>Detach</em>, <em>DetachRange</em> methods performs manipulations with collection and does not <em>change</em> collection. It is important to note if collection, for example, has one <em>changed</em> item that would be detached, <em>modified</em> (<em>changed</em>) collection become <em>not modified</em> - so, methods <em>attach</em>/<em>detach</em> changes related to item together with item. Another example: items <em>added</em> to collection: collection would have one added item. Then item <em>detached</em>: collection would be <em>not modified</em> again. The same behavior would be achieved if <em>Remove</em> method would be used: <em>adding</em> and then <em>removing</em> item has no effect on collection. So <em>Attach</em>, <em>AttachRange</em>, <em>Detach</em>, <em>DetachRange</em> methods should be used for <em>internal</em> modification of data such as merge of two already saved collections into one.</li>
<li><em>ReplaceItem(T item, T newItem)</em> method performs <em>removing</em> of specified item and <em>adding</em> of new one as one atomic operation.</li>
<li><em>UpdateFromList(TrackingList<t> list)</t></em> method replaces its items with items from provided collection and applies all changes tracked by provided collection.</li>
<li><em>UpdateFromList(IList<t> list)</t></em> method replaces its items with items from provided collection and clean-up its change tracking information.</li>
<li><em>AccpetChanges</em> methods accept all the changes in trackable collection. In case of mutable collection items <em>AccpetChanges</em> method would be called for every item. After method call collection would have <em>IsChanged</em> property equal to false.</li>
<li><em>RejectChanges</em> method reject changes in collection. In case of mutable objects they have to implement <em>RejectChanges</em> interface otherwise method throw an exception.</li>
<li><em>Clone</em> methods clones the collection with all its changes into new collection. Items have to implement *IClonable&lt;T&gt; interface otherwise method throw an exception.</li>
</ul>
<p><em>SimpleTrackingList&lt;T&gt;</em> implements <em>MarkAllItemsAsNew</em> method to mark current collection items as new and removes any delete items track;</p>
<p><em>TrackingList&lt;T&gt;</em> implements <em>MarkAsNew</em> method to mark current collection items as new and removes any delete items track. Method accepts function to be execute against every <em>new</em> item in collection. To mark all items in a collection as new next code should be called:</p>
<pre class="sourceCode cs"><code class="sourceCode cs">    items.<span class="fu">MarkAsNew</span>(i =&gt; i.<span class="fu">MarkAsNew</span>());</code></pre>
<p><em>CollectionExtender</em> class implements <em>MarkAsNew</em> extension method to mark <em>TrackingList</em> of <em>ReferenceEntityBaseClass</em> as new items. Method does not accept any arguments.</p>
<h2 id="data-saving-with-tracking-collections"><a href="http://innojhb01.bbdnet.bbd.co.za/MarshallGuidelines/#TOC">Data saving with Tracking collections</a></h2>
<p><em>MarshallDatabase</em> class implements two methods to save data provided in tracking collections: <em>SaveTrackingList</em> and <em>SaveTrackingList2</em>. The only difference two methods have is the data type of record version row in destination table: if record version is <em>byte</em> first method should be used, if record version type is <em>timestamp</em>, class should implement <em>IVersionedEntity</em> interface and the method can be used. As an example <em>trade credit policy state logs</em> saving can be used:</p>
<pre class="sourceCode cs"><code class="sourceCode cs">    <span class="kw"><span class="keyword">private</span></span> <span class="dt"><span class="keyword">void</span></span> <span class="fu">SavePolicyStateLogs</span>(CreditPolicyExt policy, MarshallDatabase database, Collection&lt;BusinessError&gt; errors)
    {
        <span class="kw"><span class="keyword">if</span></span> (policy.<span class="fu">StateLogs</span>.<span class="fu">GetDeletedItems</span>().<span class="fu">Length</span> &gt; <span class="dv"><span class="number">0</span></span>)
        {
            <span class="kw"><span class="keyword">throw</span></span> <span class="kw"><span class="keyword">new</span></span> <span class="fu">InvalidOperationException</span>(<span class="st"><span class="string">"Policy States cannot be deleted."</span></span>);
        }

        <span class="kw"><span class="keyword">if</span></span> (policy.<span class="fu">StateLogs</span>.<span class="fu">IsChanged</span>)
        {
            database.<span class="fu">SaveTrackingList2</span>(
                database.<span class="fu">Crd_PolicyStateLogs</span>,
                policy.<span class="fu">StateLogs</span>,
                <span class="kw"><span class="keyword">false</span></span>,
                (item, databaseItem) =&gt;
                {
                    databaseItem.<span class="fu">DBC_KEYWORDS</span> = (policy.<span class="fu">PolicyName</span> + <span class="st"><span class="string">" "</span></span> + item.<span class="fu">StateReference</span>).<span class="fu">Truncate</span>(<span class="dv"><span class="number">255</span></span>, <span class="kw"><span class="keyword">null</span></span>);
                    databaseItem.<span class="fu">DBC_REFNUM</span> = item.<span class="fu">RefNumber</span>;
                    databaseItem.<span class="fu">PSL_ChangedBy</span> = item.<span class="fu">ChangedBy</span>;
                    databaseItem.<span class="fu">PSL_ChangedDate</span> = item.<span class="fu">ChangedDate</span>;
                    databaseItem.<span class="fu">PSL_PolicyRef</span> = policy.<span class="fu">RefNumber</span>;
                    databaseItem.<span class="fu">PSL_PrivateNote</span> = item.<span class="fu">PrivateNote</span>;
                    databaseItem.<span class="fu">PSL_PublicComment</span> = item.<span class="fu">PublicComment</span>;
                    databaseItem.<span class="fu">PSL_StateRef</span> = item.<span class="fu">StateReference</span>;
                    databaseItem.<span class="fu">PSL_EffectiveDate</span> = item.<span class="fu">EffectiveDate</span>;
                });

            <span class="dt"><span class="keyword">var</span></span> latestState = policy.<span class="fu">StateLogs</span>.<span class="fu">OrderByDescending</span>(s =&gt; s.<span class="fu">ChangedDate</span>).<span class="fu">ThenByDescending</span>(s =&gt; s.<span class="fu">UniqueNumber</span>).<span class="fu">First</span>();
            <span class="dt"><span class="keyword">var</span></span> dbPolicy = database.<span class="fu">Crd_POLICIES</span>.<span class="fu">First</span>(p =&gt; p.<span class="fu">DBC_REFNUM</span> == policy.<span class="fu">RefNumber</span>);

            dbPolicy.<span class="fu">CRL_State</span> = latestState.<span class="fu">RefNumber</span>;
        }
    }</code></pre>
<p>At the moment methods do not take into account data conflicts but it would be implemented for <em>SaveTrackingList2</em> using records version saved in timestamp column.</p>
<p>The methods work very well to save data that has no dependent objects. They do not work so well in more complex scenarios. But tracking list provides enough information to have saving logic simple and clear. As an example we can use saving of <em>trade credit policy insurance periods</em>.</p>
<p><em>Policy</em> data structure is as next:</p>
<ul>
<li>Policy has collection of Insurance Periods;</li>
<li>Insurance Periods has collection of Schedules. Schedules cannot be deleted;</li>
<li>Schedule has collection of Addendums and some other collections;</li>
</ul>
<pre class="sourceCode cs"><code class="sourceCode cs">    <span class="kw"><span class="keyword">private</span></span> <span class="dt"><span class="keyword">bool</span></span> <span class="fu">SaveCreditPolicyInsurancePeriods</span>(CreditPolicyExt policy, MarshallDatabase database, Collection&lt;BusinessError&gt; errors)
    {
        <span class="co"><span class="comment">// get Deleted Schedules and Schedules from Deleted Periods</span></span>
        <span class="dt"><span class="keyword">var</span></span> schedulesToDelete = policy.<span class="fu">InsurancePeriods</span>
            .<span class="fu">SelectMany</span>(p =&gt; p.<span class="fu">Schedules</span>.<span class="fu">GetDeletedItems</span>())
            .<span class="fu">Union</span>(policy.<span class="fu">InsurancePeriods</span>.<span class="fu">GetDeletedItems</span>().<span class="fu">SelectMany</span>(p =&gt; p.<span class="fu">Schedules</span>))
            .<span class="fu">Select</span>(s =&gt; s.<span class="fu">RefNumber</span>)
            .<span class="fu">ToArray</span>();

        <span class="kw"><span class="keyword">if</span></span> (schedulesToDelete.<span class="fu">Length</span> &gt; <span class="dv"><span class="number">0</span></span>)
        {
            <span class="kw"><span class="keyword">throw</span></span> <span class="kw"><span class="keyword">new</span></span> <span class="fu">InvalidOperationException</span>(<span class="st"><span class="string">"Schedules cannot be deleted"</span></span>);
        }

        <span class="co"><span class="comment">// create periods</span></span>
        <span class="dt"><span class="keyword">var</span></span> periodsToCreate = policy.<span class="fu">InsurancePeriods</span>.<span class="fu">GetAddedItems</span>();
        <span class="dt"><span class="keyword">var</span></span> databasePeriodsToCreate = periodsToCreate
            .<span class="fu">Where</span>(period =&gt; !period.<span class="fu">IsInputError</span>)
            .<span class="fu">Select</span>(period =&gt;
            {
                <span class="kw"><span class="keyword">if</span></span> (period.<span class="fu">GetIsPropertyChanged</span>(() =&gt; period.<span class="fu">ProfitShareData</span>.<span class="fu">ProfitSharePaymentApplicationReference</span>))
                {
                    <span class="kw"><span class="keyword">throw</span></span> <span class="kw"><span class="keyword">new</span></span> <span class="fu">InvalidOperationException</span>(<span class="st"><span class="string">"ProfitSharePaymentApplicationReference can be changed with finalizing Policy Performance Bonus Payment application"</span></span>);
                }

                <span class="dt"><span class="keyword">var</span></span> databasePeriod = <span class="kw"><span class="keyword">new</span></span> Crd_InsurancePeriod
                {
                    DBC_REFNUM = period.<span class="fu">RefNumber</span>,
                    DBC_KEYWORDS = (policy.<span class="fu">PolicyName</span> + period.<span class="fu">StartDate</span>.<span class="fu">ToShortDateString</span>() + <span class="st"><span class="string">" - "</span></span> + period.<span class="fu">EndDate</span>.<span class="fu">AddDays</span>(-<span class="dv"><span class="number">1</span></span>).<span class="fu">ToShortDateString</span>()).<span class="fu">Truncate</span>(<span class="dv"><span class="number">255</span></span>, <span class="st"><span class="string">"..."</span></span>),
                    INP_Closed = period.<span class="fu">IsClosed</span>,
                    INP_EndDate = period.<span class="fu">EndDate</span>,
                    INP_PolicyReference = policy.<span class="fu">RefNumber</span>,
                    INP_StartDate = period.<span class="fu">StartDate</span>,
                    INP_IsLocked = period.<span class="fu">IsLocked</span>,
                    INP_LockReason = period.<span class="fu">LockReason</span>,
                    INP_IsInputError = period.<span class="fu">IsInputError</span>
                };

                <span class="kw"><span class="keyword">return</span></span> databasePeriod;
            })
            .<span class="fu">ToArray</span>();

        <span class="kw"><span class="keyword">if</span></span> (databasePeriodsToCreate.<span class="fu">Length</span> &gt; <span class="dv"><span class="number">0</span></span>)
        {
            database.<span class="fu">Crd_InsurancePeriods</span>.<span class="fu">InsertAllOnSubmit</span>(databasePeriodsToCreate);
            database.<span class="fu">SubmitChanges</span>();

            databasePeriodsToCreate.<span class="fu">ForEach</span>(dp =&gt; policy.<span class="fu">InsurancePeriods</span>.<span class="fu">First</span>(p =&gt; p.<span class="fu">RefNumber</span> == dp.<span class="fu">DBC_REFNUM</span>).<span class="fu">UpdateUniqueNumber</span>(dp.<span class="fu">DBC_UNIQ_NUM</span>));
        }

        <span class="co"><span class="comment">// create/update Schedules</span></span>
        <span class="dt"><span class="keyword">var</span></span> schedulesToSave = policy.<span class="fu">InsurancePeriods</span>.<span class="fu">SelectMany</span>(p =&gt; p.<span class="fu">Schedules</span>.<span class="fu">GetChangedItems</span>()).<span class="fu">ToArray</span>();
        <span class="kw"><span class="keyword">if</span></span> (schedulesToSave.<span class="fu">Length</span> &gt; <span class="dv"><span class="number">0</span></span>)
        {
            CreditPolicyScheduleManager.<span class="fu">SaveCreditPolicySchedules</span>(schedulesToSave, database, errors);
            database.<span class="fu">SubmitChanges</span>();
        }

        <span class="dt"><span class="keyword">var</span></span> schedulesToRegeenerateDocuments = <span class="kw"><span class="keyword">new</span></span> List&lt;PolicySchedule&gt;();

        <span class="co"><span class="comment">// delete Deleted Periods</span></span>
        <span class="dt"><span class="keyword">var</span></span> periodsToDelete = policy.<span class="fu">InsurancePeriods</span>.<span class="fu">GetDeletedItems</span>().<span class="fu">Select</span>(p =&gt; p.<span class="fu">RefNumber</span>).<span class="fu">ToArray</span>();
        <span class="kw"><span class="keyword">if</span></span> (periodsToDelete.<span class="fu">Length</span> &gt; <span class="dv"><span class="number">0</span></span>)
        {
            database.<span class="fu">Crd_InsurancePeriods</span>.<span class="fu">DeleteAllOnSubmit</span>(database.<span class="fu">Crd_InsurancePeriods</span>.<span class="fu">Where</span>(p =&gt; periodsToDelete.<span class="fu">Contains</span>(p.<span class="fu">DBC_REFNUM</span>)));
        }

        <span class="co"><span class="comment">// update periods</span></span>
        <span class="dt"><span class="keyword">var</span></span> periodsToSave = policy.<span class="fu">InsurancePeriods</span>.<span class="fu">Where</span>(p =&gt; p.<span class="fu">HasNativeChanges</span>).<span class="fu">ToArray</span>();
        <span class="kw"><span class="keyword">if</span></span> (periodsToSave.<span class="fu">Length</span> &gt; <span class="dv"><span class="number">0</span></span>)
        {
            <span class="kw"><span class="keyword">foreach</span></span> (<span class="keyword">var</span> period <span class="kw"><span class="keyword">in</span></span> periodsToSave)
            {
                <span class="kw"><span class="keyword">if</span></span> (period.<span class="fu">GetIsPropertyChanged</span>(() =&gt; period.<span class="fu">ProfitShareData</span>.<span class="fu">ProfitSharePaymentApplicationReference</span>))
                {
                    <span class="kw"><span class="keyword">throw</span></span> <span class="kw"><span class="keyword">new</span></span> <span class="fu">InvalidOperationException</span>(<span class="st"><span class="string">"ProfitSharePaymentApplicationReference can be changed with finalizing Policy Performance Bonus Payment application"</span></span>);
                }

                <span class="dt"><span class="keyword">var</span></span> databasePeriod = database.<span class="fu">Crd_InsurancePeriods</span>.<span class="fu">FirstOrDefault</span>(p =&gt; p.<span class="fu">DBC_REFNUM</span> == period.<span class="fu">RefNumber</span>);
                <span class="kw"><span class="keyword">if</span></span> (databasePeriod == <span class="kw"><span class="keyword">null</span></span>)
                {
                    <span class="kw"><span class="keyword">throw</span></span> <span class="kw"><span class="keyword">new</span></span> <span class="fu">InvalidOperationException</span>(<span class="st"><span class="string">"Insurance Period "</span></span> + period.<span class="fu">RefNumber</span> + <span class="st"><span class="string">" does not exist"</span></span>);
                }

                databasePeriod.<span class="fu">DBC_KEYWORDS</span> = (policy.<span class="fu">PolicyName</span> + period.<span class="fu">StartDate</span>.<span class="fu">ToShortDateString</span>() + <span class="st"><span class="string">" - "</span></span> + period.<span class="fu">EndDate</span>.<span class="fu">AddDays</span>(-<span class="dv"><span class="number">1</span></span>).<span class="fu">ToShortDateString</span>()).<span class="fu">Truncate</span>(<span class="dv"><span class="number">255</span></span>, <span class="st"><span class="string">"..."</span></span>);

                <span class="kw"><span class="keyword">if</span></span> (period.<span class="fu">IsConvertedPeriod</span>
                    &amp;&amp; period.<span class="fu">GetIsPropertyChanged</span>(() =&gt; period.<span class="fu">IsProfitSharePaid</span>))
                {
                    databasePeriod.<span class="fu">INP_ProfitSharePaid</span> = period.<span class="fu">IsProfitSharePaid</span>;
                }

                databasePeriod.<span class="fu">INP_EndDate</span> = period.<span class="fu">EndDate</span>;
                databasePeriod.<span class="fu">INP_StartDate</span> = period.<span class="fu">StartDate</span>;
                databasePeriod.<span class="fu">INP_Closed</span> = period.<span class="fu">IsClosed</span>;

                <span class="kw"><span class="keyword">if</span></span> (period.<span class="fu">GetIsPropertyChanged</span>(() =&gt; period.<span class="fu">StartDate</span>)
                    || period.<span class="fu">GetIsPropertyChanged</span>(() =&gt; period.<span class="fu">EndDate</span>))
                {
                       ...
                }
            }
        }

        database.<span class="fu">SubmitChanges</span>();

        schedulesToRegeenerateDocuments.<span class="fu">ForEach</span>(s =&gt; database.<span class="fu">BeforeTransactionSubmitted</span>.<span class="fu">Enqueue</span>(() =&gt;
            {
                <span class="co"><span class="comment">// generate new schedule documents</span></span>
                CreditPolicyScheduleManager.<span class="fu">RegenerateScheduleDocument</span>(s.<span class="fu">RefNumber</span>);
            }));

        <span class="kw"><span class="keyword">return</span></span> <span class="kw"><span class="keyword">true</span></span>;
    }</code></pre>
<p>So, tracking collections gives opportunity to save only changes back to database opposite to current widely used approach when all required data is re-loaded from database, every property on every object (even not modified) is re-assigned with values from provided object, version increased by 1 and data is saved back to database (kind of dummy update for every object in the graph of objects).</p>