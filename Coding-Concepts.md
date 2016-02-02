1. do not mix domain (business) logic, client side functionality and UI functionality. Every part should be able to leave without other part. 
Operations with watch list, for example, do not require any UI controls and should be implemented in Entities or BusinessLogic.Common projects. If access to other than just single entity is required then in BusinessLogic project.
Client side navigation should be implemented without use of any controls as mach as possible. You should be able to create plugin with views and work with them doing different actions in system without asking controls to perform any operations.
UI controls should bind theirself to views and be notified or propagate changes to the view.
2. Assembly references in projects should be to nuget packages or other projects