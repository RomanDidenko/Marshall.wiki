Marshall services cache data in static fields. Service class that implements cache data has to implement:

*   public property to expose cached data (for example collection of avaliable users, transaction types etc);
*   public method that accept data 'version'. If currently cached data has the same data 'version' method should return _null_
*   public method to reset cached data. The method should be added to _InfrastructureImplementation.ResetCachedData_ method