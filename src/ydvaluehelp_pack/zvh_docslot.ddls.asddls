@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'value help Doctor SLot'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Search.searchable: true
define view entity zvh_docslot
  as select from    ZHIMS_I_OPD_CTB_SLOTS
    left outer join ZHIMS_I_OPD_DOC_SCH_HD on ZHIMS_I_OPD_CTB_SLOTS.Doctorid = ZHIMS_I_OPD_DOC_SCH_HD.Docid
    left outer join ZI_SPECIALIZATIONTEXT  on ZHIMS_I_OPD_DOC_SCH_HD.Dept = ZI_SPECIALIZATIONTEXT.Type
  association [1] to I_SupplierCompany as _deletation on $projection.Docid = _deletation.Supplier

{


      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.6
      @Search.ranking: #LOW
  key ZHIMS_I_OPD_DOC_SCH_HD.Docid        as Docid,
      @Search.defaultSearchElement: true
      //      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #LOW
  key ZHIMS_I_OPD_DOC_SCH_HD.Dept         as Type,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 1
      @Search.ranking: #HIGH
  key ZHIMS_I_OPD_DOC_SCH_HD.Docname      as Docname,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #LOW
  key ZHIMS_I_OPD_CTB_SLOTS.Slot          as SLOT,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.9
      @Search.ranking: #HIGH
  key ZHIMS_I_OPD_CTB_SLOTS.Telebookingid as TeleBooking,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #LOW
  key ZHIMS_I_OPD_CTB_SLOTS.Bookdate      as Selectdays,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.5
      @Search.ranking: #LOW
      ZI_SPECIALIZATIONTEXT.Description   as Description,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 1
      @Search.ranking: #MEDIUM
      ZHIMS_I_OPD_CTB_SLOTS.Patient       as Patient,
      _deletation.DeletionIndicator       as DeletionIndicator,
      _deletation






}
where
      ZHIMS_I_OPD_CTB_SLOTS.Patient  is initial
  and ZHIMS_I_OPD_CTB_SLOTS.Bookdate >= $session.system_date
  and _deletation.DeletionIndicator  != 'X'
