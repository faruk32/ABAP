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
define view entity ZVH_TELEBOOKING as select from  ZHIMS_I_OPD_CTB_SLOTS
left outer join ZHIMS_I_OPD_DOC_SCH_HD on ZHIMS_I_OPD_CTB_SLOTS.Doctorid = ZHIMS_I_OPD_DOC_SCH_HD.Docid
left outer join ZI_SPECIALIZATIONTEXT on ZHIMS_I_OPD_DOC_SCH_HD.Dept = ZI_SPECIALIZATIONTEXT.Type
association [1] to zhims_i_clinicz_book on $projection.TeleBooking = zhims_i_clinicz_book.tele_book_id

{

     @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @UI.hidden: true
    key ZHIMS_I_OPD_CTB_SLOTS.Doctorid as Docid,
     @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @UI.hidden: true
    key ZHIMS_I_OPD_DOC_SCH_HD.Dept as Type,
     @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
    key ZHIMS_I_OPD_DOC_SCH_HD.Docname as Docname,
     @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
   key ZI_SPECIALIZATIONTEXT.Description as Description,
     @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @UI.hidden: true
    key ZHIMS_I_OPD_CTB_SLOTS.Slot as SLOT,
     @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
    key ZHIMS_I_OPD_CTB_SLOTS.Telebookingid as TeleBooking ,
     @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
   key ZHIMS_I_OPD_CTB_SLOTS.Patient as Patient,
     @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @UI.hidden: true
    key ZHIMS_I_OPD_CTB_SLOTS.Bookdate as Selectdays,
    @UI.hidden: true
   zhims_i_clinicz_book.tele_book_id as bTeleBooking 
    
   
    
}where ZHIMS_I_OPD_CTB_SLOTS.Patient is not initial
       and  zhims_i_clinicz_book.tele_book_id is null
       and  ZHIMS_I_OPD_CTB_SLOTS.Bookdate >= $session.system_date   
