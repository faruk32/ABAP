@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'value help specialization_doctor'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
//@Search.searchable: true
define view entity zvh_specialization_doctor
  as select from    ZVH_EXT_HOS_DOC
    left outer join ZI_SPECIALIZATIONTEXT on ZVH_EXT_HOS_DOC.DoctorType = ZI_SPECIALIZATIONTEXT.Type
  //  association [1] to I_SupplierCompany as _deletation on $projection.DoctorId = _deletation.Supplier
{
      @UI.hidden: true
  key ZVH_EXT_HOS_DOC.DoctorId          as DoctorId,
      @UI.hidden: true

      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH

  key ZI_SPECIALIZATIONTEXT.Type        as Type,
  key ZVH_EXT_HOS_DOC.PurchasingOrganization,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      upper(ZVH_EXT_HOS_DOC.DoctorName) as DoctorName,
      @UI.hidden: true

      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      ZVH_EXT_HOS_DOC.DoctorGroup       as DoctorGroup,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      ZI_SPECIALIZATIONTEXT.Description as Description
      //      _deletation.DeletionIndicator     as DeletionIndicator,
      //      _deletation
      //    ZVH_HOSPITAL_DOC.DoctorType as DoctorType



}
//where
//  _deletation.DeletionIndicator != 'X'
