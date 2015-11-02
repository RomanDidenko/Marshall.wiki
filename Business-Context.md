Marshall solution implements business context to access information about business entities as well as uselfull services (not WCF services). Class implements the following <strike>self-descriptive</strike> methods:

*   _T GetService<T>()_
*   _T Get<T>()_
*   _T TryGet<T>(string entityReference)_

The following methods are **Deprecated** and will be removed in the near future:
*   _T GetBusinessEntity<T>(string entityReference)_
*   _T TryGetBusinessEntity<T>(string entityReference)_
*   _IEnumerable<T> GetBusinessEntities<T>()_

See [Static Data topic] (https://github.com/Roman-Didenko/Marshall/wiki/Static-Data) how to 'register' business entities with Business Context.

To register a service(s) within *Business Context*:
* inherit a class that implement services from _IServiceProvider_ interface
* attribute the class with _[Export(typeof(IServiceProvider))]_:

```C#
        [Export(typeof(IServiceProvider))]
        public class ProductServices : IServiceProvider, IProductValidator
        {
            public bool ValidateProduct(Product product)
            {
               ...
            }

            public object GetService(Type serviceType)
            {
                if (serviceType == typeof(IProductValidator))
                {
                    return this;
                }

                return null;
            }
        }
```