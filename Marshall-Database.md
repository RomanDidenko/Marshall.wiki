<p>Marshall database has few schemas that almost always corresponds to Marshall core servies. For example:</p>
<ul>
<li><em>acc</em> schema - <em>Finance Service</em></li>
<li><em>ent</em> schema - <em>Entity Servcice</em></li>
<li><em>crd</em> schema - <em>Credit Service</em></li>
<li>etc</li>
</ul>
<p>Functionality related to specific service should be implemented on correspondent database schema (tables, stored procedures, functions etc). It is importnant to stress that Marshall Database does not have triggers (at least part of database that <em>Innosys</em> is resposible for) and developers are not allowed to use them.</p>
<p>Every table in database has set of <em>standard</em> columns:</p>
<ul>
<li><em>DBC_UNIQ_NUM</em> - not null int identity</li>
<li><em>DBC_RECVER</em> - not null. in new tables this filed is of <em>timestemp</em> type. In some legacy tables is still of <em>tinyint</em> type.</li>
<li><em>DBC_REFNUM</em> - not null, char(29). Almost always this filed should be <em>Clustered Primary Key</em> of the table. Containes <em>Reference Numbers</em> of stored entities.</li>
<li><em>DBC_KEYWORDS</em> - has no strict requirements, usually not null nvarchar(255) field. May contain any entity descriptive information. Should not be used by any functionality because of no stict requirements. For internal historical use only.</li>
</ul>
<p>Tables also contain <em>non-standard</em> columns that stores business entities information. Every column should start with entity 3 leters that correspond to entity type and following underscore.</p>
<p>Example of Marshall table:</p>
<pre class="sourceCode sql"><code class="sourceCode sql"><span class="kw"><span class="operator"><span class="keyword">CREATE</span></span></span><span class="operator"> <span class="kw"><span class="keyword">TABLE</span></span> [crd].[PolicyStateLogs](
    [DBC_UNIQ_NUM] [<span class="dt"><span class="keyword">int</span></span>] <span class="keyword">IDENTITY</span>(<span class="dv"><span class="number">1</span></span>,<span class="dv"><span class="number">1</span></span>) <span class="kw"><span class="keyword">NOT</span></span> <span class="kw"><span class="keyword">NULL</span></span>,
    [DBC_RECVER] [<span class="dt"><span class="keyword">timestamp</span></span>] <span class="kw"><span class="keyword">NOT</span></span> <span class="kw"><span class="keyword">NULL</span></span>,
    [DBC_REFNUM] [<span class="dt"><span class="keyword">char</span></span>](<span class="dv"><span class="number">29</span></span>) <span class="kw"><span class="keyword">NOT</span></span> <span class="kw"><span class="keyword">NULL</span></span>,
    [DBC_KEYWORDS] [<span class="dt">nvarchar</span>](<span class="dv"><span class="number">255</span></span>) <span class="kw"><span class="keyword">NULL</span></span>,
    [PSL_StateRef] [<span class="dt"><span class="keyword">char</span></span>](<span class="dv"><span class="number">29</span></span>) <span class="kw"><span class="keyword">NOT</span></span> <span class="kw"><span class="keyword">NULL</span></span>,
    [PSL_PolicyRef] [<span class="dt"><span class="keyword">char</span></span>](<span class="dv"><span class="number">29</span></span>) <span class="kw"><span class="keyword">NOT</span></span> <span class="kw"><span class="keyword">NULL</span></span>,
    [PSL_PublicComment] [<span class="dt">nvarchar</span>](<span class="fu"><span class="aggregate">max</span></span>) <span class="kw"><span class="keyword">NOT</span></span> <span class="kw"><span class="keyword">NULL</span></span>,
    [PSL_PrivateNote] [<span class="dt">nvarchar</span>](<span class="fu"><span class="aggregate">max</span></span>) <span class="kw"><span class="keyword">NULL</span></span>,
    [PSL_ChangedDate] [datetime] <span class="kw"><span class="keyword">NOT</span></span> <span class="kw"><span class="keyword">NULL</span></span>,
    [PSL_ChangedBy] [<span class="dt"><span class="keyword">char</span></span>](<span class="dv"><span class="number">29</span></span>) <span class="kw"><span class="keyword">NOT</span></span> <span class="kw"><span class="keyword">NULL</span></span>,
    [PSL_EffectiveDate] [datetime] <span class="kw"><span class="keyword">NOT</span></span> <span class="kw"><span class="keyword">NULL</span></span>,
 <span class="kw"><span class="keyword">CONSTRAINT</span></span> [PK_PolicyStateLogs] <span class="kw"><span class="keyword">PRIMARY</span></span> <span class="kw"><span class="keyword">KEY</span></span> CLUSTERED 
(
    [DBC_REFNUM] <span class="kw"><span class="keyword">ASC</span></span>
)
) <span class="kw"><span class="keyword">ON</span></span> [<span class="kw"><span class="keyword">PRIMARY</span></span>] TEXTIMAGE_ON [<span class="kw"><span class="keyword">PRIMARY</span></span>]</span></code></pre>
<p>It is recommented to use Camel Casing to name SQL objects except of <em>standard columns</em> and <em>non-standard columns</em> first 3 entity type identity letters. Leggacy objects do not follow this recommendation.</p>
<p>To have "correct" reference number in <em>DBC_REFNUM</em> columns <em>Check Constraint</em> should be added:</p>
<pre class="sourceCode sql"><code class="sourceCode sql">
<span class="kw"><span class="operator"><span class="keyword">ALTER</span></span></span><span class="operator"> <span class="kw"><span class="keyword">TABLE</span></span> [fac].[Categories]  <span class="kw"><span class="keyword">WITH</span></span> <span class="kw"><span class="keyword">CHECK</span></span> <span class="kw"><span class="keyword">ADD</span></span>  <span class="kw"><span class="keyword">CONSTRAINT</span></span> [CK\_Categories\_ReferenceNumber] <span class="kw"><span class="keyword">CHECK</span></span>  (([DBC\_REFNUM] <span class="kw"><span class="keyword">like</span></span> <span class="st"><span class="string">'CTG%'</span></span>))
<span class="kw"><span class="keyword">ALTER</span></span> <span class="kw"><span class="keyword">TABLE</span></span> [fac].[Categories] <span class="kw"><span class="keyword">CHECK</span></span> <span class="kw"><span class="keyword">CONSTRAINT</span></span> [CK\_Categories\_ReferenceNumber]</span></code></pre>
<p>It is usual to have <em>Check Constraints</em> to not allow text fileds to have trailling/leading white speces:</p>
<pre class="sourceCode sql"><code class="sourceCode sql">
<span class="kw"><span class="operator"><span class="keyword">ALTER</span></span></span><span class="operator"> <span class="kw"><span class="keyword">TABLE</span></span> [fac].[Categories]  <span class="kw"><span class="keyword">WITH</span></span> <span class="kw"><span class="keyword">CHECK</span></span> <span class="kw"><span class="keyword">ADD</span></span>  <span class="kw"><span class="keyword">CONSTRAINT</span></span> [CK\_Categories\_<span class="keyword">NO</span>\_Spaces] <span class="kw"><span class="keyword">CHECK</span></span>  (([CTG\_CategoryDescription]=ltrim(<span class="fu">rtrim</span>([CTG\_CategoryDescription]))))
<span class="kw"><span class="keyword">ALTER</span></span> <span class="kw"><span class="keyword">TABLE</span></span> [fac].[Categories] <span class="kw"><span class="keyword">CHECK</span></span> <span class="kw"><span class="keyword">CONSTRAINT</span></span> [CK\_Categories\_<span class="keyword">NO</span>\_Spaces]</span></code></pre>
<p>Stored Procedures and Functions should have comments that indicate that <em>InnoSys</em> is creator of item. Usually it means other vendors are not allowed to introduce changes in this functionality without approval from <em>InnoSys</em>:</p>
<pre class="sourceCode sql"><code class="sourceCode sql"><span class="co"><span class="comment">-- =============================================</span></span>
<span class="co"><span class="comment">-- Author:      Innosys</span></span>
<span class="co"><span class="comment">-- Create date: 31 Jan 2012</span></span>
<span class="co"><span class="comment">-- =============================================</span></span>
<span class="kw"><span class="operator"><span class="keyword">ALTER</span></span></span><span class="operator"> <span class="kw"><span class="keyword">PROCEDURE</span></span> [bnd].[GCBeneficiaryAndExpiryDateReport]
<span class="kw"><span class="keyword">AS</span></span>
<span class="kw"><span class="keyword">BEGIN</span></span>
...
<span class="kw"><span class="keyword">END</span></span></span><span class="kw"></span></code></pre>
<p><em>InnoSys</em> is responsible to keep all existing database functionality consistent independent who is owner of the functionality. In cases when it is not possible (changes in database does not allow to do so), <em>InnoSys</em> has to notify owners broken changes.</p>
