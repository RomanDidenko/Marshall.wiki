To be able to load data set in case of changes only, data record has to provide data record version. _IVersionedData_ should be implemented on data class that support versioning. Correspondent database table has to have _DBC_RECVER_ column of timestamp type. Every time when row data is changed (does not metter in what way) record version would be updated automatically. Maximum (or latest) value of record version and number of records in a table form information sufficient to detect changes in a table (and correspondent dataset). _bool IsLatestData<t>(EntitySetInfo clientSideInfo)</t>_ uses described logic and determines if there are any changes for data record of type _T_ compared to provided _EntitySetInfo_.

_EntitySetInfo_ class structure:

        public struct EntitySetInfo
        {
            public EntitySetInfo(long? version, int recordsNumber)
                : this()
            {
                this.Version = version;
                this.RecordsNumber = recordsNumber;
            }

            public long? Version { get; set; }

            public int RecordsNumber { get; set; }
            ...
        }

In case of complex entity class that can depend on data from few database tables, class can overrite _EntitySetInfo GetVersionInfo()_ method to provide version info stracture that should contain _Version_ that is the bigest version of entities in the graph of objects, _RecordsNumber_ should be total number of entities in the graph of objects. For example _RemoteUser_ class has next implementation:

            public override EntitySetInfo GetVersionInfo()
            {
                return base.GetVersionInfo() 
                    + this.PolicyRemoteUserAccessItems.GetVersionInfo() 
                    + this.FacilityRemoteUserAccessItems.GetVersionInfo();
            }

## [Implementation of Versioned Static Data on Service side](http://innojhb01.bbdnet.bbd.co.za/MarshallGuidelines/#TOC)

Client requests static data and provides information about cached data. Service has to check if newver data exist and send data back in the case of changes and _null_ in case of no changes.

There are two ways to implement described functionality dependent on whether data has to be sourced from database or from cached on server side data.

### [Data Cached on service side](http://innojhb01.bbdnet.bbd.co.za/MarshallGuidelines/#TOC)

Next example shows the case of complex scenario when dataset is dependent on two table data:

        public static Treaty[] GetTreaties(EntitySetInfo cachedTreatiesInfo, EntitySetInfo cachedTreatyLinesInfo)
        {
            if (cachedTreatiesInfo.IsEmpty
                || cachedTreatiesInfo.RecordsNumber != Treaties.Count
                || cachedTreatiesInfo.Version != Treaties.Max(t => (long?)t.RecordVersion)
                || cachedTreatyLinesInfo.IsEmpty
                || cachedTreatyLinesInfo.RecordsNumber != TreatyLines.Count
                || cachedTreatyLinesInfo.Version != TreatyLines.Max(t => (long?)t.RecordVersion))
            {
                return Treaties.ToArray();
            }
            else
            {
                return null;
            }
        }

In simple case it is enough to compare the version and number of records for single dataset:

        public PolicyStateType[] GetPolicyStateTypes(EntitySetInfo cachedEntitiesInfo)
        {
           return cachedEntitiesInfo.IsEmpty || cachedEntitiesInfo != PolicyStateTypes.GetVersionInfo()
                ? PolicyStateTypes.ToArray()
                : null;
        }

### [Data Sourced from database](http://innojhb01.bbdnet.bbd.co.za/MarshallGuidelines/#TOC)

        public static UserMessage[] GetUserMessages(EntitySetInfo cachedEntitiesInfo)
        {
            using (var database = new MarshallDatabase())
            {
                database.ObjectTrackingEnabled = false;

                if (cachedEntitiesInfo.IsEmpty || !database.IsLatestData<Usr_MESSAGE>(cachedEntitiesInfo))
                {
                    var messages = (from message in database.Usr_MESSAGES
                                    select new UserMessage(message.DBC_REFNUM, message.DBC_UNIQ_NUM, message.DBC_RECVER.GetLong())
                                    {
                                        MessageText = message.MSG_MESSAGE,
                                    })
                                    .ToArray();

                    return messages;
                }
                else
                {
                    return null;
                }
            }
        }