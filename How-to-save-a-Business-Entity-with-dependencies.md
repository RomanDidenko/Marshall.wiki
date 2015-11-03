**This article is a work in progress. The article submitter may also have been rushed for time. You can help the wiki by editing the hell out of it.**

To implement entity loading and saving, the following example can be used:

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
                    var productCategories = db.Bnd_WordingTemplateProductCategories
                        .AsNotifyable(this.ResetCache)
                        .ToLookup(p => p.WDP_WordingTemplateRef, p => new { p.WDP_ProductCategoryRef, RecVersion = p.DBC_RECVER.GetLong() });

                    var beneficiaries = db.Bnd_WordingTemplateBeneficiaries
                        .AsNotifyable(this.ResetCache)
                        .ToLookup(p => p.WDB_WordingTemplateRef, p => new { p.WDB_BeneficiaryRef, RecVersion = p.DBC_RECVER.GetLong() });

                    return db.Bnd_WordingTemplates
                        .AsNotifyable(this.ResetCache)
                        .Select(t => new
                        {
                            Template = t,
                            ProductCategoris = productCategories[t.DBC_REFNUM].ToArray(),
                            Beneficiaries = beneficiaries[t.DBC_REFNUM].ToArray()
                        })
                        .Select(t => new WordingTemplate(
                            t.Template.DBC_REFNUM,
                            t.Template.DBC_UNIQ_NUM,
                            MathExt.Max(t.Template.DBC_RECVER.GetLong(), t.ProductCategoris.GetMax(p => p.RecVersion), t.Beneficiaries.GetMax(p => p.RecVersion)) + t.ProductCategoris.Length + t.Beneficiaries.Length,
                            t.Beneficiaries.Select(b => b.WDB_BeneficiaryRef),
                            t.ProductCategoris.Select(b => b.WDP_ProductCategoryRef))
                            {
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

                foreach (var wordingTemplate in entities.GetChangedItems())
                {
                    wordingTemplate.ModifiedBy = User.UserReference;
                    wordingTemplate.ModifiedOn = DateTime.Now;
                }

                database.DeleteTrackingList<WordingTemplate, Bnd_WordingTemplate>(
                    entities,
                    templates =>
                    {
                        database.DeleteAllDependencies<Bnd_WordingTemplateBeneficiary>(templates, t => t.WDB_WordingTemplateRef);
                        database.DeleteAllDependencies<Bnd_WordingTemplateProductCategory>(templates, t => t.WDP_WordingTemplateRef);
                    });

                database.UpdateAndInsertTrackingList(database.Bnd_WordingTemplates, entities, this.MapEntityToDataRecord);

                database.SaveSimpleDependencies<WordingTemplate, Bnd_WordingTemplateBeneficiary>(entities, EntityType.BondWordingTemplateBeneficiary, t => t.Beneficiaries, t => t.WDB_WordingTemplateRef, t => t.WDB_BeneficiaryRef);
                database.SaveSimpleDependencies<WordingTemplate, Bnd_WordingTemplateProductCategory>(entities, EntityType.BondWordingTemplateProductCategory, t => t.ProductCategories, t => t.WDP_WordingTemplateRef, t => t.WDP_ProductCategoryRef);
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
                var templates = entities.GetDeletedItems().ToDictionaryCollection();
                if (templates.Count > 0)
                {
                    var bondsData =
                        (from wording in database.Bnd_Wordings
                         join bond in database.Bnd_Bonds
                           on wording.WBO_BondRef equals bond.DBC_REFNUM
                         where templates.Select(e => e.RefNumber).Contains(wording.WBO_WordingTemplateRef)
                         select new { BondNumber = bond.BND_BondNumber, TemplateRef = wording.WBO_WordingTemplateRef })
                         .AsEnumerable()
                         .GroupBy(d => d.TemplateRef)
                         .Select(d => new CompositeValidationResult(templates[d.Key].PublicName, d.Select(dd => dd.BondNumber).Order().Select(dd => new ValidationResult(dd)).ToArray()))
                         .Cast<ValidationResult>()
                         .OrderBy(d => d.ErrorMessage)
                         .ToArray();

                    if (bondsData.Length > 0)
                    {
                        businessErrors.AddRange(bondsData.GetEffectiveValidationResult("Next Guarantee Wording Templates cannot be deleted as they used by some bonds").GetBusinessErrors());
                    }
                }

                return base.Validate(entities, database, businessErrors);
            }
        }
```