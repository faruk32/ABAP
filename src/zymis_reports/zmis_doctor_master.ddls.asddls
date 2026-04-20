@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Doctor Master'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
@Search.searchable: true
define view entity ZMIS_DOCTOR_MASTER
  as select from    ZVH_EXT_HOS_DOC       as _DOC
    left outer join ZI_SPECIALIZATIONTEXT as _DESC on _DOC.DoctorType = _DESC.Type
{

       @EndUserText.label: 'Doctor Id'
       @UI.lineItem: [{ position: 10 }]
       @Search.defaultSearchElement: true
       @Search.fuzzinessThreshold: 0.7
       @Search.ranking: #HIGH
  key  _DOC.DoctorId,
  key _DOC.PurchasingOrganization,
       @EndUserText.label: 'Doctor Name'
       @UI.lineItem: [{ position: 20 }]
       @Search.defaultSearchElement: true
       @Search.fuzzinessThreshold: 0.7
       @Search.ranking: #HIGH
       _DOC.DoctorName,
       _DOC.DoctorTypes,
       _DOC.CreationDate,
       _DOC.DeletionIndicator,
       //      @UI.hidden: true
       @UI.lineItem: [{ position: 30 }]
       @EndUserText.label: 'Doctor Group'
       @Search.defaultSearchElement: true
       @Search.fuzzinessThreshold: 0.7
       @Search.ranking: #HIGH
       @UI.hidden: true
       _DOC.DoctorGroup,
       /* Associations */
       @EndUserText.label: 'Department'
       @UI.lineItem: [{ position: 40 }]
       @Search.defaultSearchElement: true
       @Search.fuzzinessThreshold: 0.7
       @Search.ranking: #HIGH
       _DOC.DoctorType,
       _DESC.Description as department

}
where
  _DOC.DeletionIndicator = ''
