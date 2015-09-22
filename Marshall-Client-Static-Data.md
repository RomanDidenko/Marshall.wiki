Marshall Client has _StaticDataProvider_ class that provides different type of data that not supposed to be changed often. On start-up _StaticDataProvider_ loads changed data set from local storage and re-loads data set from services side in case if data in dataset was changed. To detect changes in data set StaticDataProvider send information about cached data set: version of latest record and number of records in data set.

## [Implementation of Versioned Static Data on Client side](http://innojhb01.bbdnet.bbd.co.za/MarshallGuidelines/#TOC)

Add new data set to _VersionedStaticData_ class like

        public RiskService.BusinessEntities.Treaty[] Treaties { get; set; }

Extend _StaticDataProvider.SaveVersionedStaticData_ method to trigger saving of new data set has changes (_response_ here is response with loaded static data changes):

        if (response.Treaties != null)
        {
            versionedStaticData.Treaties = response.Treaties;
            anyChanges = true;
        }

Client side functionality has to provide information about cached data on static data load request. Add new data set version info to _StaticDataRequest_:

        [MessageHeader]
        public EntitySetInfo Treaties { get; private set; }

         public StaticDataRequest(
            ...
            EntitySetInfo treaties)
        {
            ...
            this.Treaties = treaties;
        }

Pass cached data set version info to request:

         var request = new StaticDataRequest(
            ...
            versionedStaticData.Treaties.GetVersionInfo());

        var response = Service<IInfrastructureService>.Use(service => service.LoadStaticData(request));

_Response_ would have modified data sets only. After static data would be loaded initialize _StaticDataProvider_ properties with data from response if any or from cached static data:

        private static void InitData(StaticDataResponse response, VersionedStaticData versionedStaticData)
        {
             Treaties = new DictionaryCollection<RiskService.BusinessEntities.Treaty>(response.Treaties ?? versionedStaticData.Treaties);
        }