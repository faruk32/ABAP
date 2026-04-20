@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CTB Slots'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}

define view entity ZHIMS_I_OPD_CTB_SLOTS
  as select from zopd_ctb_slots // right outer join ZHIMS_I_OPD_DOC_SCH_ITEM on zopd_ctb_slots.bookdate = ZHIMS_I_OPD_DOC_SCH_ITEM.Selectday
  //  left outer join ZHIMS_I_OPD_DOC_SCH_ITEM as _docsch on ZHIMS_I_OPD_CTB_SLOTS.Bookdate = _docsch.Selectday
  association to parent ZHIMS_I_OPD_CTB as _parent on  $projection.Doctorid = _parent.Doctorid
                                                   and $projection.Bookdate = _parent.Zbookdate
                                                   and $projection.Location = _parent.Location

  //association [*] to ZHIMS_I_OPD_DOC_SCH_ITEM as _docsch on $projection.Bookdate = _docsch.Selectday

{
  key zopd_ctb_slots.doctorid      as Doctorid,
  key zopd_ctb_slots.slno          as Slno,
  key zopd_ctb_slots.bookdate      as Bookdate,
  key zopd_ctb_slots.slot          as Slot,
  key zopd_ctb_slots.location      as Location,
      //  ZHIMS_I_OPD_DOC_SCH_ITEM.Availability as Availability,
      zopd_ctb_slots.telebookingid as Telebookingid,
      zopd_ctb_slots.patient       as Patient,
      zopd_ctb_slots.patientid     as Patientid,
      zopd_ctb_slots.payername     as payername,
      zopd_ctb_slots.gender        as Gender,
      zopd_ctb_slots.mob           as Mob,
      _parent
      //      _docsch


}
