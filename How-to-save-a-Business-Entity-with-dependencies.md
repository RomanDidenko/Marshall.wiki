Saving a collection of modified or new entities in Marshall is a relatively task, typically involving a manager class that inherits and extends the functionality provided by `TrackableEntityDictionaryBase`. However, sometimes more complex saving logic is required, such as when each entity has its own collection of child (or dependent) entities. This page will discuss how saving and loading should be implemented in such cases.

As with simple entities, the logic required to save entities with dependencies should be placed in the `SaveData(TrackingList<T>, MarshallDatabase)` method. When the dependencies are simple, such as when the child records only contain a single value, the recommended approach is to simply delete all dependencies, and create new ones for each entity that is saved.

As with simple entities, the logic required to load entities with dependencies should be implemented in the form a LINQ query. This query should either provided either by the `GetCompilableEntitiesQuery()` or `GetNotCompilableEntitiesQuery()` method overrides. Where possible, `GetCompilableEntitiesQuery()` should always be used, as it will provide better performance. However, if the LINQ query contains logic that cannot be compiled (such as the `Contains()` method), then `GetNotCompilableEntitiesQuery()` should be used instead. The typical structure of queries used to load entities with their dependencies is demonstrated in the complete example below. First, the table containing the child (dependent) records is queried and arranged into a Dictionary, with the foreign key as the dictionary key. Next, the parent entities are loaded, and combined with their dependent records into a temporary structure. From this structure, the final entity can be created, including its dependencies.

## Complete example

The following example shows a manager that implements loading and saving of entities, together with their dependencies. Note that this example uses 'simple' dependencies:

``` C#
[Export(typeof(WordingTemplateManager))]
public class WordingTemplateManager : TrackableEntityDictionaryBase<WordingTemplate, Bnd_WordingTemplate>
{
	[Import]
	public TreeStructureTypeManager TreeStructureTypeManager { get; private set; }

	protected override string EntityDisplayName
	{
		get { return "Guarantee Wording Template"; }
	}

	protected override System.Linq.Expressions.Expression<Func<string>> EntityTitleGetter
	{
		get { return () => new WordingTemplate().PublicName; }
	}

	protected override Func<MarshallDatabase, IEnumerable<WordingTemplate>> GetNotCompilableEntitiesQuery()
	{
		return db =>
		{
			// Retrieve all product categories and beneficiaries, arranged per wording template.
			var productCategories = db.Bnd_WordingTemplateProductCategories
				.AsNotifyable(this.ResetCache)
				.ToLookup(p => p.WDP_WordingTemplateRef, p => new { p.WDP_ProductCategoryRef, RecVersion = p.DBC_RECVER.GetLong() });

			var beneficiaries = db.Bnd_WordingTemplateBeneficiaries
				.AsNotifyable(this.ResetCache)
				.ToLookup(p => p.WDB_WordingTemplateRef, p => new { p.WDB_BeneficiaryRef, RecVersion = p.DBC_RECVER.GetLong() });

			return db.Bnd_WordingTemplates
				.AsNotifyable(this.ResetCache)
				// Combine each wording template with its product categories and beneficiaries.
				.Select(t => new
				{
					Template = t,
					ProductCategoris = productCategories[t.DBC_REFNUM].ToArray(),
					Beneficiaries = beneficiaries[t.DBC_REFNUM].ToArray()
				})
				// From the above structure, generate the actual WordingTemplate entity, with all its dependencies.
				.Select(t => new WordingTemplate(
					// Common fields
					t.Template.DBC_REFNUM,
					t.Template.DBC_UNIQ_NUM,
					MathExt.Max(t.Template.DBC_RECVER.GetLong(), t.ProductCategoris.GetMax(p => p.RecVersion), t.Beneficiaries.GetMax(p => p.RecVersion)) + t.ProductCategoris.Length + t.Beneficiaries.Length,
					// Dependencies
					t.Beneficiaries.Select(b => b.WDB_BeneficiaryRef),
					t.ProductCategoris.Select(b => b.WDP_ProductCategoryRef))
					{
						// WordingTemplate specific fields
						ActiveInternal = t.Template.WDT_ActiveInternal,
						ActivePublic = t.Template.WDT_ActivePublic,
						ModifiedBy = t.Template.WDT_ModifiedBy,
						ModifiedOn = t.Template.WDT_ModifiedOn,
						PrivateDescription = t.Template.WDT_PrivateDescription,
						PublicName = t.Template.WDT_PublicName,
						TemplateText = t.Template.WDT_TemplateText,
						ParentTreeNodeRef = t.Template.WDT_TreeNodeRef
					});
		};
	}

	protected override void SaveData(TrackingList<WordingTemplate> entities, MarshallDatabase database)
	{
		database.EnsureOpenedTransaction();

		// Update last modified fields
		foreach (var wordingTemplate in entities.GetChangedItems())
		{
			wordingTemplate.ModifiedBy = User.UserReference;
			wordingTemplate.ModifiedOn = DateTime.Now;
		}

		// Clear all beneficiaries and product categories.
		database.DeleteTrackingList<WordingTemplate, Bnd_WordingTemplate>(
			entities,
			templates =>
			{
				database.DeleteAllDependencies<Bnd_WordingTemplateBeneficiary>(
					templates, t => t.WDB_WordingTemplateRef);
				database.DeleteAllDependencies<Bnd_WordingTemplateProductCategory>(
					templates, t => t.WDP_WordingTemplateRef);
			});

		// Save Wording Templates (without dependencies)
		database.UpdateAndInsertTrackingList(database.Bnd_WordingTemplates, entities, this.MapEntityToDataRecord);

		// Save all beneficiaries and product categories.
		database.SaveSimpleDependencies<WordingTemplate, Bnd_WordingTemplateBeneficiary>(
			entities, EntityType.BondWordingTemplateBeneficiary, t => t.Beneficiaries, t => t.WDB_WordingTemplateRef, t => t.WDB_BeneficiaryRef);
		database.SaveSimpleDependencies<WordingTemplate, Bnd_WordingTemplateProductCategory>(
			entities, EntityType.BondWordingTemplateProductCategory, t => t.ProductCategories, t => t.WDP_WordingTemplateRef, t => t.WDP_ProductCategoryRef);
	}

	protected override void MapEntityToDataRecord(WordingTemplate entity, Bnd_WordingTemplate dataRecord)
	{
		dataRecord.DBC_KEYWORDS = entity.PublicName.TruncWithMaxLength(255, "...");
		dataRecord.WDT_ActiveInternal = entity.ActiveInternal;
		dataRecord.WDT_ActivePublic = entity.ActivePublic;
		dataRecord.WDT_ModifiedBy = entity.ModifiedBy;
		dataRecord.WDT_ModifiedOn = entity.ModifiedOn;
		dataRecord.WDT_PrivateDescription = entity.PrivateDescription;
		dataRecord.WDT_PublicName = entity.PublicName;
		dataRecord.WDT_TemplateText = entity.TemplateText;
		dataRecord.WDT_TreeNodeRef = entity.ParentTreeNodeRef;
	}

	protected override bool Validate(TrackingList<WordingTemplate> entities, MarshallDatabase database, Collection<BusinessError> businessErrors)
	{
        // Custom validation logic would go here.
		return base.Validate(entities, database, businessErrors);
	}
}
```