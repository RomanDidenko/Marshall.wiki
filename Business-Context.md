Marshall solution implements business context to access information about business entities as well as uselfull services (not WCF services). Class implements next self-descriptive methods:

*   _T GetService<T>()_
*   _T GetBusinessEntity<T>(string entityReference)_
*   _T TryGetBusinessEntity<T>(string entityReference)_
*   _IEnumerable<T> GetBusinessEntities<T>()_

_BunsinessContext_ is automatically composible. To add new service implement new method on a class, inherit class from _IServiceProvider_ interface, attribe class with _[Export(typeof(IServiceProvider))]_:

        [Export(typeof(IServiceProvider))]
        public class ProductManager : IServiceProvider
        {
            public object GetService(Type serviceType)
            {
                if (serviceType == typeof(DictionaryCollection<Product>))
                {
                    return Products;
                }

                return null;
            }
        }

It is advisable to provide _DictionaryCollection_ of business entities to have well performed _BusinessContext.GetBusinessEntity_ service.

_StaticDataProvider_ provides many different services. The same set of servies are provided by different Managers on service side.