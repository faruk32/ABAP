@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'value Help: Patients'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@ObjectModel.modelingPattern: #ANALYTICAL_DIMENSION
@ObjectModel.representativeKey: 'PatientId'

@VDM.viewType: #BASIC
//@ObjectModel.sapObjectNodeType.name: 'Customer'
define view entity ZVH_PATIENTS
  as select from I_Customer
{
      @ObjectModel.text.element: ['PatientName']
      @EndUserText.label: 'Patient Id'
  key Customer as PatientId,
      @EndUserText.label: 'Patient Name'
      CustomerName as PatientName,
      @EndUserText.label: 'Patient Group'
      CustomerAccountGroup,


      /* Associations */
      _CustomerAccountGroupText,
      _CustomerHierarchyNode

}
